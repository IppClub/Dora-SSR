// @preview-file off clear
import { App, Content, Director, Object as DoraObject, Path, sleep } from 'Dora';
import * as Config from 'Agent/Config/Defaults';
import { acquireEntryLease, recordEntryLeaseRun, ownsEntryLease, releaseEntryLease, type DevEntryModule } from 'Agent/Tool/EntryLease';
import { createOperationId } from 'Agent/Tool/Operation';
import { isValidWorkspacePath, ensureDirPath } from 'Agent/Tool/Workspace';
import { PREVIEW_GAME_STARTUP_TIMEOUT_SECONDS, PREVIEW_GAME_TIMEOUT_SECONDS } from 'Agent/Tool/ToolBudgets';
import { safeJsonDecode, safeJsonEncode } from 'Agent/Utils';
import type { VisionBudgetState } from 'Agent/Tool/VisionBudget';
import { findGodotProject } from 'Agent/Tool/GodotBuild';
import { readBinaryResourceMetadata } from 'Agent/Tool/BinaryMetadata';

export interface CommandPreviewFrame {
	path: string;
	width: number;
	height: number;
	bufferWidth?: number;
	bufferHeight?: number;
	elapsedSeconds: number;
}

export interface CommandPreviewGameResult {
	success: boolean;
	files?: string[];
	frames?: CommandPreviewFrame[];
	message?: string;
	visionBudget?: VisionBudgetState;
}

export const COMMAND_VISION_DIR = ".agent/vision";

const PREVIEW_ENTRY_EXTENSIONS = ["", "lua", "ts", "tsx", "yue", "tl", "xml"];

// The dedicated Studio host installs this only for the original Agent session.
// Native Agent preview continues to use its Dora Director/Entry path below.
declare const _studio_agent_tool_begin: ((operation:string,file:string,content:string,projectRoot:string)=>string)|undefined;
declare const _studio_agent_tool_poll: ((requestId:string)=>{success:boolean;resultJSON?:string;message?:string}|undefined)|undefined;
declare const _studio_agent_tool_cancel: ((requestId:string)=>void)|undefined;

/** Captures kept per project; oldest files roll out first. */
export const COMMAND_VISION_MAX_FILES = 60;

/**
 * Keep only the newest COMMAND_VISION_MAX_FILES capture files. Only files
 * named like <timestamp>-<random>.png (this feature's own output) are ever
 * removed; user-placed images in the same directory are untouched. Delete
 * failures are ignored: pruning must never break a capture.
 */
export function pruneVisionCaptures(dir: string, keep = COMMAND_VISION_MAX_FILES): void {
	if (!Content.exist(dir)) return;
	const names: string[] = [];
	for (const file of Content.getFiles(dir)) {
		if (string.match(file, "^%d+%-%d+%.png$")[0] !== undefined) names.push(file);
	}
	if (names.length <= keep) return;
	// Capture IDs start with os.time(), so name order is creation order.
	names.sort((a, b) => a < b ? 1 : a > b ? -1 : 0);
	for (let i = keep; i < names.length; i++) {
		Content.remove(Path(dir, names[i]));
	}
}

/**
 * The previewGame function injected into execute_command's Lua sandbox.
 * It owns the game exclusively, captures 1-3 frames at the requested
 * seconds after runtime readiness, saves them under .agent/vision in the project
 * and returns the project-relative paths. Runs synchronously on the
 * command coroutine; frame callbacks are awaited with sleep() polling.
 */
export function createPreviewGameInjection(req: {
	workDir: string;
	operationId: string;
	isCancelled?: (this: void) => boolean;
	print: (this: void, line: string) => void;
	reserveCapture?: (this: void, frameCount: number) => {success: boolean; message?: string; budget: VisionBudgetState};
	onResult?: (this: void, result: CommandPreviewGameResult) => void;
	registerCleanup?: (this: void, cleanup: (() => void) | undefined) => void;
}, entry: DevEntryModule): (this: void, opts?: unknown) => CommandPreviewGameResult {
	return (opts) => {
		const o = type(opts) === "table" ? opts as Record<string, unknown> : {};
		const file = typeof o.entry === "string" && o.entry.trim() !== "" ? o.entry.trim() : "init.lua";
		const complete = (result: CommandPreviewGameResult): CommandPreviewGameResult => {
			const [encoded] = safeJsonEncode(result);
			if (encoded) req.print(encoded);
			req.onResult?.(result);
			return result;
		};
		const requestedTimes = o.captureAtSeconds;
		if (requestedTimes !== undefined && !Array.isArray(requestedTimes)) {
			return complete({success: false, message: "captureAtSeconds needs 1-3 increasing times between 0 and 10"});
		}
		const rawTimes = requestedTimes as unknown[] | undefined ?? [0.5];
		const times: number[] = [];
		for (const value of rawTimes) {
			if (typeof value !== "number" || !Number.isFinite(value)) {
				return complete({success: false, message: "captureAtSeconds needs 1-3 increasing times between 0 and 10"});
			}
			times.push(value);
		}
		const sourceExt = Path.getExt(file).toLowerCase();
		if (!isValidWorkspacePath(file) || PREVIEW_ENTRY_EXTENSIONS.indexOf(sourceExt) < 0) {
			return complete({success: false, message: "previewGame entry must be a built project-relative Lua, TypeScript, YueScript, Teal, or XML entry"});
		}
		if (times.length < 1 || times.length > 3 || times.some((t, i) => t < 0 || t > 10 || (i > 0 && t <= times[i - 1]))) {
			return complete({success: false, message: "captureAtSeconds needs 1-3 increasing times between 0 and 10"});
		}
		const full = Path.replaceExt(Path(req.workDir, file), "lua");
		if (!Content.exist(full)) {
			return complete({success: false, message: `Build the entry before previewGame; generated Lua was not found at ${full}`});
		}
		if (typeof _studio_agent_tool_begin === "function") {
			const reserveCapture = req.reserveCapture;
			const reservation = reserveCapture ? reserveCapture(times.length) : undefined;
			if (reservation && !reservation.success) return complete({success:false,message:reservation.message ?? "Vision capture budget exhausted",visionBudget:reservation.budget});
			let requestId:string|undefined,active=false;
			const cancel = () => { if(active && requestId){active=false;_studio_agent_tool_cancel?.(requestId);} };
			req.registerCleanup?.(cancel);
			let result:CommandPreviewGameResult={success:false,message:"Studio Agent Player preview did not complete",visionBudget:reservation?.budget};
			try {
				const [options] = safeJsonEncode({entry:file,captureAtSeconds:times});
				if (!options) error("failed to encode Studio Agent preview options");
				requestId = _studio_agent_tool_begin("preview-game",full,options,req.workDir);
				active = true;
				const deadline=App.runningTime+PREVIEW_GAME_TIMEOUT_SECONDS;
				let answer:{success:boolean;resultJSON?:string;message?:string}|undefined;
				while (!answer) {
					if(req.isCancelled?.()===true) error("previewGame cancelled");
					if(App.runningTime>=deadline) error("previewGame timed out");
					answer=_studio_agent_tool_poll?.(requestId);
					if(!answer)sleep();
				}
				active=false;
				if(!answer.success) error(answer.message??"Studio Agent Player preview failed");
				const [decoded] = safeJsonDecode(answer.resultJSON??"");
				const value=decoded as CommandPreviewGameResult|undefined;
				if(!value || value.success!==true || !Array.isArray(value.files) || !Array.isArray(value.frames)
					|| value.files.length!==times.length || value.frames.length!==times.length
					|| value.files.some(path=>typeof path!=="string" || !path.startsWith(`${COMMAND_VISION_DIR}/`)))error("Invalid Studio Agent Player preview result");
				result={success:true,files:value.files,frames:value.frames,visionBudget:reservation?.budget};
				pruneVisionCaptures(Path(req.workDir,".agent","vision"));
			} catch(error) {cancel();result={success:false,message:tostring(error),visionBudget:reservation?.budget};}
			finally {req.registerCleanup?.(undefined);}
			return complete(result);
		}
		if (Director.beginGameCapture === undefined || Director.captureGameAsync === undefined || Director.endGameCapture === undefined) {
			return complete({success: false, message: "This engine build does not support game capture; update Dora SSR"});
		}
		const visionDir = Path(req.workDir, ".agent", "vision");
		if (!ensureDirPath(visionDir)) {
			return complete({success: false, message: "failed to create the .agent/vision directory"});
		}
		// Read the callback first so TypeScript-to-Lua does not emit a method call
		// that passes req as an unexpected first argument.
		const reserveCapture = req.reserveCapture;
		const cancelled = () => req.isCancelled?.() === true;
		let start = 0;
		let scope = false;
		let leased = false;
		let reservation: ReturnType<NonNullable<typeof reserveCapture>> | undefined;
		req.registerCleanup?.(() => {
			if (scope) { scope = false; Director.endGameCapture(); }
			if (leased) {
				leased = false;
				const message = releaseEntryLease(req.operationId, entry);
				if (message !== undefined) error(message);
			}
		});
		const files: string[] = [];
		const frames: CommandPreviewFrame[] = [];
		let monitor: ((this: void) => LuaMultiReturn<[boolean, string | undefined]>) | undefined;
		let result: CommandPreviewGameResult = {success: false, message: "previewGame did not complete"};
		const check = () => {
			if (cancelled()) error("previewGame cancelled");
			if (!ownsEntryLease(req.operationId, entry)) error("The preview entry was stopped or replaced before capture completed");
			if (App.runningTime - start > PREVIEW_GAME_TIMEOUT_SECONDS) error("previewGame timed out");
			if (monitor !== undefined) {
				const [ok, message] = monitor();
				if (!ok) error(message ?? "Game failed during preview");
			}
		};
		try {
			acquireEntryLease(req.operationId, entry, cancelled);
			leased = true;
			reservation = reserveCapture?.(times.length);
			if (reservation && !reservation.success) error(reservation.message ?? "Vision capture budget exhausted");
			start = App.runningTime;
			entry.allClear();
			scope = Director.beginGameCapture();
			if (!scope) error("Game capture is unavailable or busy");
			const objects = DoraObject.count;
			const refs = DoraObject.luaRefCount;
			recordEntryLeaseRun(req.operationId, entry);
			const [previousHook, previousMask, previousCount] = debug.gethook();
			try {
				debug.sethook(() => {
					if (cancelled()) error("previewGame cancelled during startup");
					if (App.elapsedTime >= Config.AGENT_LIMITS.executeCommandFrameTimeoutSeconds) error("previewGame startup exceeded the game frame time budget");
					if (App.runningTime - start > PREVIEW_GAME_STARTUP_TIMEOUT_SECONDS) error("previewGame startup exceeded the startup time budget");
					if (DoraObject.count - objects > Config.AGENT_LIMITS.executeCommandMaxObjectGrowth || DoraObject.luaRefCount - refs > Config.AGENT_LIMITS.executeCommandMaxLuaRefGrowth) error("previewGame startup exceeded the game object budget");
				}, "", Config.AGENT_LIMITS.executeCommandHookInstructionCount);
				const [ok, message] = entry.enterEntryAsync({
					entryName: Path.getName(full),
					fileName: Path.replaceExt(full, ""),
					workDir: req.workDir,
					projectRoot: req.workDir,
					runKind: "agent_test",
				});
				if (!ok) error(message ?? "Game entry failed");
			} finally {
				if (previousHook !== undefined && previousMask !== undefined && previousCount !== undefined) {
					debug.sethook(previousHook as (event: "call" | "tail call" | "return" | "line" | "count", line?: number) => unknown, previousMask, previousCount);
				} else {
					debug.sethook();
				}
			}
			const transition = require("Script.Dev.RunTransition") as {
				waitForFrameAsync(this: void, entry: DevEntryModule, runId: number, expectGodot: boolean, checkPreview: (this: void) => void):
					LuaMultiReturn<[boolean, string | undefined, ((this: void) => LuaMultiReturn<[boolean, string | undefined]>) | undefined]>;
			};
			const runId = entry.getCurrentEntryStatus().runId;
			if (runId === undefined) error("previewGame entry has no run identity");
			const [ready, startupError, checkRun] = transition.waitForFrameAsync(entry, runId,
				findGodotProject(req.workDir, full) !== undefined, () => {
					check();
					if (App.runningTime - start > PREVIEW_GAME_STARTUP_TIMEOUT_SECONDS) error("previewGame startup exceeded the startup time budget");
				});
			if (!ready) error(startupError ?? "Game did not produce its first frame");
			monitor = checkRun;
			const started = App.runningTime;
			for (const time of times) {
				while (App.runningTime - started < time) {
					check();
					sleep();
				}
				check();
				const assetId = createOperationId();
				const absPath = Path(visionDir, `${assetId}.png`);
				let done = false;
				let saved = false;
				let capturedAt = 0;
				let bufferWidth = 0;
				let bufferHeight = 0;
				if (!Director.captureGameAsync(absPath, (success, frameTime, sourceSize) => {
					saved = success;
					capturedAt = frameTime;
					bufferWidth = sourceSize.width;
					bufferHeight = sourceSize.height;
					done = true;
				})) error("Capture request was rejected");
				while (!done) {
					check();
					sleep();
				}
				check();
				if (!saved) error("Game capture could not be saved");
				const [size] = Content.getAttr(absPath);
				const metadata = size === undefined ? undefined : readBinaryResourceMetadata(absPath, size).metadata;
				if (metadata?.format !== "png" || metadata.width === undefined || metadata.height === undefined) {
					error("Game capture PNG dimensions could not be read");
				}
				const relative = `${COMMAND_VISION_DIR}/${assetId}.png`;
				files.push(relative);
				frames.push({path: relative, width: metadata.width, height: metadata.height, bufferWidth, bufferHeight, elapsedSeconds: capturedAt - started});
			}
			pruneVisionCaptures(visionDir);
			const cleanupError = releaseEntryLease(req.operationId, entry);
			leased = false;
			if (cleanupError) error(cleanupError);
			result = {success: true, files, frames, visionBudget: reservation?.budget};
		} catch (e) {
			result = {success: false, files, frames, message: tostring(e), visionBudget: reservation?.budget};
		} finally {
			if (scope) Director.endGameCapture();
			if (leased) {
				const cleanupError = releaseEntryLease(req.operationId, entry);
				if (cleanupError !== undefined) {
					result = {...result, success: false, files, frames, message: result.success
						? cleanupError : `${result.message ?? "previewGame failed"}; ${cleanupError}`};
				}
			}
		}
		req.registerCleanup?.(undefined);
		return complete(result);
	};
}
