// Run with this checkout's Assets and a freshly built engine.
import {App, PlatformType, Cache, Content, Path, json, thread, wait, sleep} from "Dora";
import type {Texture2D} from "Dora";

const folder = Path(Content.writablePath, "cache-diagnostics-test");
Content.mkdir(folder);
const resultPath = Path(folder, "result.json");
const checks: string[] = [];
let finished = false;
Content.save(resultPath, '{"status":"running"}');

function saveResult(value: object): void {
	const [text, encodeError] = json.encode(value);
	assert(text !== undefined, encodeError);
	Content.save(resultPath, text!);
}

function check(value: boolean, message: string): void {
	if (!value) {
		finished = true;
		saveResult({status: "failed", message, checks});
		error(message);
	}
	checks.push(message);
}

function hasTextureCause(diagnostic: string | undefined, read: boolean): boolean {
	const prefix = "[TEXTURE_LOAD_FAILED/load] ";
	if (diagnostic === undefined || !diagnostic.startsWith(prefix)) return false;
	const cause = read ? " | caused by [RESOURCE_READ_FAILED/read] " : " | caused by [IMAGE_DECODE_FAILED/decode] ";
	const [start] = string.find(diagnostic, cause, prefix.length + 1, true);
	return start !== undefined && start > prefix.length + 1 && diagnostic.length >= start + cause.length;
}

const good = Path(folder, "good.png");
const bad = Path(folder, "bad.png");
const missing = Path(folder, "missing.png");
const empty = Path(folder, "empty.png");
const unsupported = Path(folder, 'unsupported."diagnostic');
const missingAudio = Path(folder, "missing.wav");
for (const file of [good, bad, missing, empty]) Cache.unload(file);
if (Content.exist(missing)) Content.remove(missing);
check(!("loadAsyncDetailed" in Cache) && !("loadBatchAsync" in Cache), "old detailed and batch methods are absent");
check(Content.save(good, Content.load("Image/logo.png")), "prepare valid image");
check(Content.save(bad, "This is not a PNG image"), "prepare corrupt image");
check(Content.save(empty, ""), "prepare empty image");

const diagnosticsByPath: {[path: string]: string | undefined} = {};
let completed = 0;
const files = [good, bad, missing, empty, unsupported, missingAudio];
for (const file of files) {
	thread(() => {
		let callbacks = 0;
		const success = Cache.loadAsync(file, (progress, resourcePath, diagnostic) => {
			callbacks++;
			check(progress === 1 && resourcePath === file, `single-request progress identity for ${file}`);
			check(file === good ? diagnostic === undefined : type(diagnostic) === "string",
				`single-request diagnostic for ${file}`);
			diagnosticsByPath[resourcePath] = diagnostic;
		});
		check(callbacks === 1 && success === (file === good), `one completion and a matching boolean result for ${file}`);
		completed++;
	});
}

thread(() => {
	wait(() => completed === files.length);
	check(diagnosticsByPath[good] === undefined, "success has no diagnostic");
	for (const file of [bad, missing, empty]) {
		check(hasTextureCause(diagnosticsByPath[file], file === missing), `texture diagnostic includes root and cause messages for ${file}`);
	}
	const unsupportedDiagnostic = diagnosticsByPath[unsupported];
	check(unsupportedDiagnostic?.startsWith("[UNSUPPORTED_RESOURCE_TYPE/dispatch] ") === true
		&& !unsupportedDiagnostic.includes(" | caused by "), "unsupported diagnostic identifies dispatch and omits absent cause");
	check(diagnosticsByPath[missingAudio]?.startsWith("[RESOURCE_LOAD_FAILED/load] ") === true, "other loaders retain generic failure");
	// Cached successes may finish immediately while disk reads are pending.
	const batchFiles = [good, missing, good, bad, good];
	const batchCounts: {[path: string]: number} = {};
	const batchDiagnostics: {[path: string]: string | undefined} = {};
	const progress: number[] = [];
	const batchSuccess: boolean = Cache.loadAsync(batchFiles, (value, resourcePath, diagnostic) => {
		check(batchFiles.includes(resourcePath), `batch callback retains input path ${resourcePath}`);
		batchCounts[resourcePath] = (batchCounts[resourcePath] ?? 0) + 1;
		batchDiagnostics[resourcePath] = diagnostic;
		progress.push(value);
		if (resourcePath === good) {
			check(diagnostic === undefined, "cached successful input has no diagnostic");
		} else {
			check(hasTextureCause(diagnostic, resourcePath === missing), `batch texture diagnostic retains the cause for ${resourcePath}`);
		}
	});
	check(batchSuccess === false, "batch returns aggregate failure");
	check(batchCounts[good] === 3 && batchCounts[missing] === 1 && batchCounts[bad] === 1,
		"batch reports every request, including duplicate successful paths");
	check(progress.length === 5 && progress.every((value, i) => value === (i + 1) / 5), "batch progress includes failures and reaches one");

	const emptyFrame = App.frame;
	let emptyProgress = 0;
	check(Cache.loadAsync([], () => { emptyProgress++; }) === true && emptyProgress === 0, "empty batch succeeds without progress");
	check(App.frame === emptyFrame, "empty batch with a callback returns without yielding a frame");
	check(Cache.loadAsync([]) === true, "empty batch without a callback succeeds");

	if (App.platform === PlatformType.Web) {
		const frames: number[] = [];
		const startFrame = App.frame;
		const cachedSuccess = Cache.loadAsync([good, good, good], (value, resourcePath, diagnostic) => {
			check(resourcePath === good && diagnostic === undefined && value === (frames.length + 1) / 3,
				"Web cached request reports its path and completion fraction");
			frames.push(App.frame);
		});
		check(cachedSuccess, "Web cached batch succeeds");
		check(frames.length === 3 && frames.every((frame, i) => frame > (i === 0 ? startFrame : frames[i - 1])), "Web yields a frame between cached imports");
	}

	let failed = 0;
	const failureBatchSuccess = Cache.loadAsync([missing, unsupported, bad], (_value, _resourcePath, diagnostic) => {
		if (diagnostic !== undefined) failed++;
	});
	check(!failureBatchSuccess && failed === 3, "all failures report diagnostics and aggregate failure");
	const mixedPaths: string[] = [];
	Cache.loadAsync([missing, unsupported, good], (_value, resourcePath, diagnostic) => {
		mixedPaths.push(resourcePath);
		if (resourcePath === unsupported) check(diagnostic === unsupportedDiagnostic, "batch dispatch diagnostic matches the single request");
	});
	check(mixedPaths.length === 3 && mixedPaths.includes(missing) && mixedPaths.includes(unsupported) && mixedPaths.includes(good),
		"immediate callbacks preserve path identity alongside pending reads");
	if (App.platform === PlatformType.Web) {
		check(mixedPaths[0] === missing && mixedPaths[1] === unsupported && mixedPaths[2] === good, "Web completes requests in input order");
	}

	let duplicateFailures = 0;
	const duplicateFailureSuccess = Cache.loadAsync([bad, bad], (_value, resourcePath, diagnostic) => {
		check(resourcePath === bad && hasTextureCause(diagnostic, false), "duplicate failure retains its path and decode diagnostic");
		duplicateFailures++;
	});
	check(!duplicateFailureSuccess && duplicateFailures === 2, "duplicate failing paths each report completion");

	const mutableFiles = [good, missing, good];
	const snapshotCounts: {[path: string]: number} = {};
	const snapshotSuccess = Cache.loadAsync(mutableFiles, (value, resourcePath, diagnostic) => {
		snapshotCounts[resourcePath] = (snapshotCounts[resourcePath] ?? 0) + 1;
		check(resourcePath === missing ? hasTextureCause(diagnostic, true) : resourcePath === good && diagnostic === undefined,
			"mutating the input preserves the original path and diagnostic");
		if (value === 1 / 3) mutableFiles.splice(1, 1);
	});
	check(!snapshotSuccess && snapshotCounts[good] === 2 && snapshotCounts[missing] === 1,
		"loading keeps the original inputs when progress mutates the caller's array");

	const legacyProgress: number[] = [];
	const legacyResult: boolean = Cache.loadAsync([good, missing], value => legacyProgress.push(value));
	check(legacyResult === false && legacyProgress.length === 2 && legacyProgress[0] === 0.5 && legacyProgress[1] === 1,
		"one-argument progress callback retains boolean result and completion progress");

	const savedSingleDiagnostic = diagnosticsByPath[bad];
	const savedBatchDiagnostic = batchDiagnostics[bad];
	check(Content.save(bad, Content.load("Image/logo.png")), "replace corrupt image for retry");
	let retryCallbacks = 0;
	const retrySuccess = Cache.loadAsync(bad, (value, resourcePath, diagnostic) => {
		check(value === 1 && resourcePath === bad && diagnostic === undefined, "successful retry has no diagnostic");
		retryCallbacks++;
	});
	check(retrySuccess && retryCallbacks === 1, "retry returns success and reports one completion");
	check(diagnosticsByPath[bad] === savedSingleDiagnostic && hasTextureCause(savedSingleDiagnostic, false)
		&& batchDiagnostics[bad] === savedBatchDiagnostic && hasTextureCause(savedBatchDiagnostic, false),
		"single and batch diagnostic text survives a later retry");

	let cachedCallbacks = 0;
	const cachedStart = App.frame;
	const cachedSuccess = Cache.loadAsync(bad, (value, resourcePath, diagnostic) => {
		check(value === 1 && resourcePath === bad && diagnostic === undefined, "cache hit reports successful completion without a diagnostic");
		check(App.platform === PlatformType.Web ? App.frame > cachedStart : App.frame === cachedStart,
			"cache hit yields on Web and may complete immediately on native");
		cachedCallbacks++;
	});
	check(cachedSuccess && cachedCallbacks === 1, "cache hit returns success and reports one completion");
	check(Cache.loadAsync(good), "single request succeeds without a progress callback");
	check(!Cache.loadAsync(missing), "single request fails without a progress callback");
	check(Cache.loadAsync([good, good]), "successful batch returns true without a progress callback");
	check(!Cache.loadAsync([good, missing]), "mixed batch returns false without a progress callback");
	// Lua callers can place a null texture in the cache through Cache.update.
	Cache.update(good, undefined as unknown as Texture2D.Type);
	let nullTextureDiagnostic: string | undefined;
	const nullTextureLoaded = Cache.loadAsync(good, (_progress, _path, diagnostic) => {
		nullTextureDiagnostic = diagnostic;
	});
	check(nullTextureLoaded === false && nullTextureDiagnostic?.startsWith("[RESOURCE_LOAD_FAILED/load] ") === true,
		"a failed cached texture without a specific diagnostic reports a generic failure");
	for (const file of [good, bad]) Cache.unload(file);
	saveResult({status: "passed", platform: App.platform, checks, diagnosticsByPath});
	finished = true;
});

thread(() => {
	sleep(15);
	if (!finished) check(false, "timed out waiting for load completions");
});
