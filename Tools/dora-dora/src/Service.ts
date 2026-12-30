/* Copyright (c) 2017-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

import type { TreeDataType } from "./FileTree";
import { ProfilerInfo } from "./ProfilerInfo";
import { TypedEmitter } from "./utils/typedEmitter";
import { LogBuffer } from "./LogBuffer";
import { isNativeIDE, runWithNativeIDE } from "./NativeIDERun";
import { canonicalizeAuthPath, createAuthHeaders, signAuthPayload, authNonce } from "./AuthSignature";
import type { CachedSnapshot, SnapshotPayload, TranspileTSVirtualFile } from "./CompilerSnapshot";
export type { TypeScriptSnapshot, TranspileTSVirtualFile } from "./CompilerSnapshot";

let authRequired = false;
export const setAuthRequired = (required: boolean) => {
	authRequired = required;
};

let webSocket: WebSocket;
export const getWebSocket = () => webSocket ? webSocket : null;

export interface OpenFileMessage {
	file: string;
	title?: string;
	folder?: boolean;
	position?: {
		lineNumber: number;
		column: number;
	};
	readOnly?: boolean;
};

export interface ImportIDEOpenMessage {target: string; requestId: string; root: string; entry?: string;}

type ServiceEvents = {
	ImportIDEOpen: [ImportIDEOpenMessage];
	WorkspaceResult: [WorkspaceResponse & { requestId: string }];
	[WsEvent.Log]: [string];
	[WsEvent.Profiler]: [ProfilerInfo];
	[WsEvent.UpdateFile]: [string, boolean, string];
	[WsEvent.RefreshTree]: [];
	[WsEvent.OpenFile]: [OpenFileMessage];
	[WsEvent.Download]: [string, WsDownloadStatus, number];
	[WsEvent.CommunityProgress]: [CommunityProgress];
	[WsOpenEvent]: [];
	[WsCloseEvent]: [];
	SearchFilesResult: [SearchFilesResultMessage];
	SearchFilesDone: [SearchFilesDoneMessage];
	AgentSessionPatch: [AgentSessionPatch];
};

const eventEmitter = new TypedEmitter<ServiceEvents>();

function wsUrl() {
	let url: string;
	if (!process.env.NODE_ENV || process.env.NODE_ENV === 'development') {
		url = `${window.location.protocol === "https:" ? "wss:" : "ws:"}//${window.location.host}/__dora/ws`;
	} else {
		url = `${window.location.protocol === "https:" ? "wss:" : "ws:"}//${window.location.hostname}:8868`;
	}
	return url;
}

type AuthSession = {
	sessionId: string;
	sessionSecret: string;
};

const parseSession = (raw: string | null): AuthSession | null => {
	if (!raw) return null;
	try {
		const parsed = JSON.parse(raw) as AuthSession;
		if (parsed && parsed.sessionId && parsed.sessionSecret) {
			return parsed;
		}
	} catch (err) {
		void err;
	}
	return null;
};

const hmacHex = async (secret: string, payload: string) => signAuthPayload(secret, payload);

const buildWebSocketUrl = async (baseUrl: string, session: AuthSession) => {
	const url = new URL(baseUrl, window.location.href);
	const timestamp = Math.floor(Date.now() / 1000).toString();
	const nonce = authNonce();
	const params = new URLSearchParams(url.searchParams);
	params.set('session', session.sessionId);
	params.set('ts', timestamp);
	params.set('nonce', nonce);
	// Sign the engine's target, before Vite's development-only path prefix.
	const targetPath = (!process.env.NODE_ENV || process.env.NODE_ENV === 'development') ? '/' : url.pathname;
	const path = canonicalizeAuthPath(new URL(`${url.origin}${targetPath}?${params.toString()}`));
	const payload = [session.sessionId, 'GET', path, timestamp, nonce, ''].join('\n');
	const signature = await hmacHex(session.sessionSecret, payload);
	params.set('sig', signature);
	url.search = params.toString();
	return url.toString();
};

const WsOpenEvent = "Open";
const WsCloseEvent = "Close";

const enum WsEvent {
	Log = "Log",
	Profiler = "Profiler",
	TranspileTS = "TranspileTS",
	TranspileTSForClient = "TranspileTSForClient",
	TranspileTSProbe = "TranspileTSProbe",
	UpdateFile = "UpdateFile",
	RefreshTree = "RefreshTree",
	OpenFile = "OpenFile",
	Download = "Download",
	CommunityProgress = "CommunityProgress",
};

const logBuffer = new LogBuffer();

export const addLog = (text: string) => {
	logBuffer.append(text);
	eventEmitter.emit(WsEvent.Log, text);
};

export const clearLog = () => {
	logBuffer.clear();
	eventEmitter.emit(WsEvent.Log, "");
};

export const getLog = () => {
	return logBuffer.getText();
};

export const isLogTruncated = () => {
	return logBuffer.isTruncated();
};

export const addLogListener = (listener: (newItem: string) => void) => {
	eventEmitter.on(WsEvent.Log, listener);
};

export const removeLogListener = (listener: (newItem: string) => void) => {
	eventEmitter.off(WsEvent.Log, listener);
};

export const addProfilerListener = (listener: (info: ProfilerInfo) => void) => {
	eventEmitter.on(WsEvent.Profiler, listener);
};

export const removeProfilerListener = (listener: (info: ProfilerInfo) => void) => {
	eventEmitter.off(WsEvent.Profiler, listener);
};

export const addUpdateFileListener = (listener: (file: string, exists: boolean, content: string) => void) => {
	eventEmitter.on(WsEvent.UpdateFile, listener);
};

export const removeUpdateFileListener = (listener: (file: string, exists: boolean, content: string) => void) => {
	eventEmitter.off(WsEvent.UpdateFile, listener);
};

export const emitUpdateFile = (file: string, exists: boolean, content = "") => {
	eventEmitter.emit(WsEvent.UpdateFile, file, exists, content);
};

export const addRefreshTreeListener = (listener: () => void) => {
	eventEmitter.on(WsEvent.RefreshTree, listener);
};

export const removeRefreshTreeListener = (listener: () => void) => {
	eventEmitter.off(WsEvent.RefreshTree, listener);
};

export const addOpenFileListener = (listener: (message: OpenFileMessage) => void) => {
	eventEmitter.on(WsEvent.OpenFile, listener);
};

export const removeOpenFileListener = (listener: (message: OpenFileMessage) => void) => {
	eventEmitter.off(WsEvent.OpenFile, listener);
};

type WsDownloadStatus = "downloading" | "completed" | "failed";

export const addDownloadListener = (listener: (url: string, status: WsDownloadStatus, progress: number) => void) => {
	eventEmitter.on(WsEvent.Download, listener);
};

export const removeDownloadListener = (listener: (url: string, status: WsDownloadStatus, progress: number) => void) => {
	eventEmitter.off(WsEvent.Download, listener);
};

export const addWSOpenListener = (listener: () => void) => {
	eventEmitter.on(WsOpenEvent, listener);
};

export const addWSCloseListener = (listener: () => void) => {
	eventEmitter.on(WsCloseEvent, listener);
};

export const importIDEClientId = crypto.randomUUID?.() ?? `${Date.now()}-${Math.random().toString(36).slice(2)}`;
export const addImportIDEOpenListener = (listener: (message: ImportIDEOpenMessage) => void) => eventEmitter.on("ImportIDEOpen", listener);
export const removeImportIDEOpenListener = (listener: (message: ImportIDEOpenMessage) => void) => eventEmitter.off("ImportIDEOpen", listener);
export const acknowledgeImportIDEOpen = (requestId: string, success: boolean) => sendWebSocketMessage({name: "ImportIDEOpened", id: importIDEClientId, requestId, success});
const announceImportIDE = (active = false) => sendWebSocketMessage({name: "ImportIDEClient", id: importIDEClientId, embedded: isNativeIDE(), active});
let lastImportIDEActivity = 0;
const announceImportIDEActivity = () => {
	if (Date.now() - lastImportIDEActivity < 1000) return;
	lastImportIDEActivity = Date.now(); announceImportIDE(true);
};
window.addEventListener("focus", announceImportIDEActivity);
window.addEventListener("pointerdown", announceImportIDEActivity, {passive: true});
window.addEventListener("keydown", announceImportIDEActivity);
window.addEventListener("pagehide", () => sendWebSocketMessage({name: "ImportIDEClosed", id: importIDEClientId}));
window.setInterval(() => announceImportIDE(), 15000);

type WebSocketPayload = Record<string, unknown>;
// The authentication wrapper preserves readyState but not constructor constants.
const WEB_SOCKET_OPEN = 1;

const sendWebSocketMessage = (payload: WebSocketPayload) => {
	if (webSocket?.readyState !== WEB_SOCKET_OPEN) {
		return false;
	}
	webSocket.send(new Blob([JSON.stringify(payload)]));
	return true;
};

type TranspileTSQueueItem = {
	file: string;
	content: string;
	projectRoot?: string;
	projectScriptRoot?: string;
	assetPath?: string;
	defaultLibFileName?: string;
	files?: TranspileTSVirtualFile[];
	id?: unknown;
};

const sendTranspileTSResponse = (item: TranspileTSQueueItem, response: WebSocketPayload) => {
	if (item.id !== undefined) {
		response.id = item.id;
	}
	sendWebSocketMessage(response);
};

type HttpTranspileRequest = { id: string; snapshotViaHttp: true; snapshotId?: string; file?: string };
type CompilerJob = SnapshotPayload & { success: true; file: string; content: string };
let compilerSnapshot: CachedSnapshot | undefined;

const handleTranspileTS = async (request: TranspileTSQueueItem | HttpTranspileRequest) => {
	const socket = webSocket;
	let item: TranspileTSQueueItem | undefined;
	try {
		const { transpileTypescript, getDiagnosticMessage, unpackSnapshot } = await import('./TranspileTS');
		if (socket !== webSocket) return;
		if ("snapshotViaHttp" in request) {
			const cached = compilerSnapshot;
			const source = cached && cached.id === request.snapshotId
				? cached.snapshot.files.find(entry => entry.file === request.file) : undefined;
			if (cached && source) {
				item = { ...cached.snapshot, file: source.file, content: source.content, id: request.id };
			} else {
				const response = await fetch(addr("/ts/compiler-job"), {
					method: "POST",
					headers: { "Content-Type": "application/json" },
					body: JSON.stringify({ id: request.id, packed: true, previous: cached?.id }),
					signal: AbortSignal.timeout(85000),
				});
				if (!response.ok) throw new Error(`TypeScript snapshot download failed (HTTP ${response.status})`);
				const job = await response.json() as CompilerJob | { success: false; message?: string };
				if (!job.success) throw new Error(job.message || "TypeScript compiler job is unavailable");
				if (socket !== webSocket) return;
				const snapshot = unpackSnapshot(job, cached);
				if (request.snapshotId && socket?.readyState === WEB_SOCKET_OPEN) {
					compilerSnapshot = { id: request.snapshotId, snapshot };
				}
				item = { ...snapshot, file: job.file, content: job.content, id: request.id };
			}
			sendWebSocketMessage({ name: "TranspileTSStarted", id: request.id });
		} else {
			item = request;
		}
		const { success, luaCode, diagnostics } = await transpileTypescript(
			item.file,
			item.content,
			item.projectRoot,
			item.files,
			item.projectScriptRoot,
			item.assetPath,
			item.defaultLibFileName,
		);
		// Request IDs can start over when the engine restarts.
		if (socket !== webSocket) return;
		if (success) {
			sendTranspileTSResponse(item, { name: WsEvent.TranspileTS, success, file: item.file, luaCode, message: "" });
		} else {
			const message = await getDiagnosticMessage(item.file, diagnostics);
			if (socket !== webSocket) return;
			sendTranspileTSResponse(item, { name: WsEvent.TranspileTS, success, file: item.file, luaCode: "", message });
		}
	} catch (err) {
		if (socket !== webSocket) return;
		const message = err instanceof Error ? err.message : String(err);
		sendWebSocketMessage({ name: WsEvent.TranspileTS, id: request.id, success: false, failureKind: "tool", file: item?.file, message });
	}
};

const nativeIDEClosed = () => (window as Window & {__doraIDEClosed?: boolean}).__doraIDEClosed === true;
let stopWebSocket: (() => void) | undefined;
export const closeWebSocket = () => stopWebSocket?.();
window.addEventListener('dora-ide-close', closeWebSocket);
window.addEventListener('pagehide', closeWebSocket);
window.addEventListener('pageshow', event => { if (event.persisted) openWebSocket(); });

export function openWebSocket() {
	closeWebSocket();
	if (nativeIDEClosed()) return;
	let disposed = false;
	let retry: ReturnType<typeof setTimeout> | undefined;
	let socket: WebSocket | undefined;
	let connected = false;
	stopWebSocket = () => {
		compilerSnapshot = undefined;
		disposed = true;
		clearTimeout(retry);
		if (socket) {
			socket.onopen = socket.onmessage = socket.onerror = socket.onclose = null;
			socket.close(1000, 'IDE closed');
		}
	};
	const reconnect = () => { if (!disposed) retry = setTimeout(connect, 1000); };
	const connect = () => {
		if (disposed || nativeIDEClosed()) return;
		connected = false;
		let session: AuthSession | null = null;
		if (authRequired) {
			const storageKey = 'doraWebAuthSession';
			session = parseSession(localStorage.getItem(storageKey));
			if (!session) {
				reconnect();
				return;
			}
		}
		void (async () => {
			try {
				// Warm transpiler chunks before publishing the connection so a
				// compiler probe can report actual readiness immediately.
				try {
					const { warmupTypescriptTranspiler } = await import('./TranspileTS');
					await warmupTypescriptTranspiler();
				} catch (error) {
					console.error("Failed to warm the TypeScript transpiler:", error);
				}
				if (disposed || nativeIDEClosed()) return;
				const url = session ? await buildWebSocketUrl(wsUrl(), session) : wsUrl();
				if (disposed || nativeIDEClosed()) return;
				socket = new WebSocket(url);
				webSocket = socket;
				socket.onmessage = async function (evt: MessageEvent) {
					let dataStr: string;
					if (evt.data instanceof ArrayBuffer) {
						const decoder = new TextDecoder("utf-8");
						dataStr = decoder.decode(evt.data);
					} else if (typeof evt.data === "string") {
						dataStr = evt.data;
					} else if (evt.data instanceof Blob) {
						dataStr = await evt.data.text();
					} else {
						return;
					}
					// A Blob can finish decoding after a reconnect.
					if (disposed || this !== webSocket) return;
					let result: any;
					try {
						result = JSON.parse(dataStr);
					} catch (e) {
						console.error("Failed to parse WebSocket message:", e, dataStr);
						return;
					}
					if (result && typeof result === "object" && "name" in result) {
						switch (result.name) {
							case WsEvent.Log: {
								const text = result.text as string;
								logBuffer.append(text);
								eventEmitter.emit(result.name, text);
								break;
							}
							case WsEvent.Profiler: {
								eventEmitter.emit(result.name, result.info);
								break;
							}
							case WsEvent.UpdateFile: {
								eventEmitter.emit(result.name, result.file, result.exists !== false, result.content ?? "");
								break;
							}
							case WsEvent.RefreshTree: {
								eventEmitter.emit(result.name);
								break;
							}
							case WsEvent.OpenFile: {
								if (typeof result.file === "string") {
									eventEmitter.emit(result.name, {
										file: result.file,
										title: typeof result.title === "string" ? result.title : undefined,
										folder: result.folder === true,
										position: result.position,
										readOnly: result.readOnly === true,
									});
								}
								break;
							}
							case "WorkbenchProject":
								if (isNativeIDE()) window.dispatchEvent(new Event("dora-workbench-project"));
								break;
							case "ImportIDEProbe": {
								announceImportIDE();
								break;
							}
							case "ImportIDEOpen": {
								if (result.target === importIDEClientId && typeof result.root === "string" && typeof result.requestId === "string") {
									eventEmitter.emit("ImportIDEOpen", result as unknown as ImportIDEOpenMessage);
								}
								break;
							}
							case WsEvent.CommunityProgress:
								eventEmitter.emit(WsEvent.CommunityProgress, result);
								break;
							case WsEvent.Download: {
								eventEmitter.emit(result.name, result.url, result.status, result.progress);
								break;
							}
							case WsEvent.TranspileTSProbe: {
								try {
									const { warmupTypescriptTranspiler } = await import('./TranspileTS');
									await warmupTypescriptTranspiler();
									if (disposed || this !== webSocket) return;
									// Reuse the page ID used for project imports. Only one IDE
									// needs to download and compile a broadcast batch.
									const selection = result.selectClient === true
										? { compilerClient: importIDEClientId, snapshotId: compilerSnapshot?.id } : {};
									sendWebSocketMessage({ name: WsEvent.TranspileTSProbe, id: result.id, success: true, httpSnapshot: true, ...selection });
								} catch (error) {
									if (disposed || this !== webSocket) return;
									sendWebSocketMessage({ name: WsEvent.TranspileTSProbe, id: result.id, success: false,
										message: error instanceof Error ? error.message : String(error) });
								}
								break;
							}
							case WsEvent.TranspileTSForClient:
							case WsEvent.TranspileTS: {
								if (result.legacyOnly === true) break;
								if (result.name === WsEvent.TranspileTSForClient && result.target !== importIDEClientId) break;
								if (result.snapshotViaHttp === true && typeof result.id === "string") {
									void handleTranspileTS({
										id: result.id, snapshotViaHttp: true,
										snapshotId: typeof result.snapshotId === "string" ? result.snapshotId : undefined,
										file: typeof result.file === "string" ? result.file : undefined,
									});
									break;
								}
								const { file, content, projectRoot, projectScriptRoot, assetPath, defaultLibFileName, files } = result;
								if (typeof file === 'string' && typeof content === 'string') {
									void handleTranspileTS({
										file,
										content,
										projectRoot: typeof projectRoot === "string" ? projectRoot : undefined,
										projectScriptRoot: typeof projectScriptRoot === "string" ? projectScriptRoot : undefined,
										assetPath: typeof assetPath === "string" ? assetPath : undefined,
										defaultLibFileName: typeof defaultLibFileName === "string" ? defaultLibFileName : undefined,
										files: Array.isArray(files) ? files.filter((entry): entry is TranspileTSVirtualFile => {
											if (entry === null || typeof entry !== "object") return false;
											const candidate = entry as Record<string, unknown>;
											return typeof candidate.file === "string" && typeof candidate.content === "string"
												&& (candidate.moduleName === undefined || typeof candidate.moduleName === "string")
												&& (candidate.sourcePath === undefined || typeof candidate.sourcePath === "string");
										}) : undefined,
										id: result.id
									});
								}
								break;
							}
							default: {
								eventEmitter.emit(result.name, result);
								break;
							}
						}
					}
				};
				socket.onopen = () => {
					compilerSnapshot = undefined;
					connected = true;
					announceImportIDE(document.hasFocus());
					eventEmitter.emit(WsOpenEvent);
				};
				socket.onclose = () => {
					compilerSnapshot = undefined;
					if (connected) {
						connected = false;
						eventEmitter.emit(WsCloseEvent);
					}
					reconnect();
				};
				socket.onerror = () => {
					socket?.close();
				};
			} catch (err) {
				void err;
				reconnect();
			}
		})();
	};
	connect();
};

// Search Files

export interface SearchFilesRequest {
	id: number;
	path: string;
	exts: string[];
	extensionLevels?: Record<string, number>;
	globs?: string[];
	pattern: string;
	useRegex: boolean;
	caseSensitive: boolean;
	includeContent: boolean;
	contentWindow: number;
};

export interface SearchFilesResult {
	file: string;
	pos: number;
	line: number;
	column: number;
	content: string;
};

export interface SearchFilesResultMessage {
	name: "SearchFilesResult";
	id: number;
	result: SearchFilesResult;
};

export interface SearchFilesDoneMessage {
	name: "SearchFilesDone";
	id: number;
	stopped?: boolean;
};

export const searchFiles = (req: SearchFilesRequest) => {
	return sendWebSocketMessage({ name: "SearchFiles", ...req });
};

export const stopSearchFiles = (id: number) => {
	return sendWebSocketMessage({ name: "SearchFilesStop", id });
};

export const addSearchFilesResultListener = (listener: (message: SearchFilesResultMessage) => void) => {
	eventEmitter.on("SearchFilesResult", listener);
};

export const removeSearchFilesResultListener = (listener: (message: SearchFilesResultMessage) => void) => {
	eventEmitter.off("SearchFilesResult", listener);
};

export const addSearchFilesDoneListener = (listener: (message: SearchFilesDoneMessage) => void) => {
	eventEmitter.on("SearchFilesDone", listener);
};

export const removeSearchFilesDoneListener = (listener: (message: SearchFilesDoneMessage) => void) => {
	eventEmitter.off("SearchFilesDone", listener);
};

type CommunityText = { en: string; 'zh-Hans': string };
export interface CommunityItem {
	runnable: boolean;
	entrypoints: {name: string; path: string}[];
	id: string;
	title: CommunityText;
	description: CommunityText;
	banner?: string;
	installedPath?: string;
	categories: string[];
	tags: string[];
	status: string;
	versions: {name: string; sources: {url: string}[]}[];
}

export type CommunityProgress = {id: string; progress: number; message: string};
export function onCommunityProgress(listener: (status: CommunityProgress) => void) {
	eventEmitter.on(WsEvent.CommunityProgress, listener);
	return () => { eventEmitter.off(WsEvent.CommunityProgress, listener); };
}

export function community(action: 'list' | 'refresh' | 'install', id?: string, version?: string) {
	return post<{success: boolean; items?: CommunityItem[]; targetPath?: string; message?: string}>('/community', {action, id, version});
}

export function browserAccess(reveal = false) {
	return post<{ success: boolean; url: string; code?: string }>('/browser-access', { reveal });
}

export function addr(url: string) {
	if (!process.env.NODE_ENV || process.env.NODE_ENV === 'development') {
		return "/__dora/api" + url;
	}
	return url;
};

async function post<T>(url: string, data: any = {}, signal?: AbortSignal) {
	const response = await fetch(addr(url), {
		method: 'POST',
		headers: {
			'Content-Type': 'application/json',
		},
		body: JSON.stringify(data),
		signal,
	});
	const json: T = await response.json();
	return json;
};

function postSync<T>(url: string, data: object): T | null {
	const xhr = new XMLHttpRequest();
	const target = addr(url);
	const body = JSON.stringify(data);
	// WebKit may omit Origin and Fetch Metadata on synchronous same-origin GET.
	// POST provides Origin without relaxing the server's local-access policy.
	xhr.open('POST', target, false);
	xhr.setRequestHeader('Content-Type', 'application/json');
	if (authRequired) {
		const session = parseSession(localStorage.getItem('doraWebAuthSession'));
		if (!session) throw new Error('Authentication is required before synchronous file reads');
		const headers = createAuthHeaders(session, 'POST', new URL(target, window.location.href), new TextEncoder().encode(body),
			!process.env.NODE_ENV || process.env.NODE_ENV === 'development');
		for (const [name, value] of Object.entries(headers)) xhr.setRequestHeader(name, value);
	}
	xhr.send(body);
	if (xhr.status === 200) {
		try {
			const json = JSON.parse(xhr.responseText);
			return json;
		} catch (error) {
			console.error(error);
			return null;
		}
	} else {
		throw new Error('failed to read: ' + xhr.status);
	}
}

// Infer

export interface InferRequest {
	lang: "tl" | "lua" | "yue";
	file: string;
	line: string;
	row: number;
	content: string;
};
export interface InferResponse {
	success: boolean;
	infered?: {
		desc: string,
		doc?: string,
		file: string,
		row: number,
		col: number,
		key?: string,
	};
};
export const infer = (req: InferRequest) => {
	return post<InferResponse>("/infer", req);
};

// signature

export interface SignatureRequest {
	lang: "tl" | "lua" | "yue";
	file: string;
	line: string;
	row: number;
	content: string;
};
export interface SignatureResponse {
	success: boolean;
	signatures?: [{
		desc: string,
		params?: [{
			name: string,
			desc: string
		}]
		doc: string,
	}];
};
export const signature = (req: SignatureRequest) => {
	return post<SignatureResponse>("/signature", req);
};

// Complete

export interface CompleteRequest {
	lang: "tl" | "lua" | "yue" | "xml";
	file: string;
	line: string;
	row: number;
	content: string;
};
type CompleteItemType = "function" | "variable" | "field" | "method" | "keyword";
export interface CompleteResponse {
	success: boolean;
	suggestions?: [string, string, CompleteItemType][];
};
export const complete = (req: CompleteRequest) => {
	return post<CompleteResponse>("/complete", req);
};

// Check

export interface CheckRequest {
	file: string;
	content: string;
};
type CheckError = "parsing" | "syntax" | "type" | "warning" | "crash" | "tool";
export interface CheckResponse {
	success: boolean;
	skipped?: boolean;
	info?: [CheckError, string, number, number, string][];
};
export const check = (req: CheckRequest) => {
	return post<CheckResponse>("/check", req);
};

// Body

export interface ParseBodyFileRequest {
	file: string;
	content: string;
};
export type ParseBodyFileResponse = {
	success: true;
	json: string;
} | {
	success: false;
	phase?: "request" | "parse" | "execute" | "validate" | "encode";
	message?: string;
};
export const parseBodyFile = (req: ParseBodyFileRequest) => {
	return post<ParseBodyFileResponse>("/body/parse", req);
};

// Assets

export const assets = () => {
	return post<TreeDataType>('/assets');
};

export type AssetChildrenResponse = {
	success: true;
	children: TreeDataType[];
} | {
	success: false;
};
export const assetChildren = (path: string) => {
	return post<AssetChildrenResponse>('/assets/children', { path });
};

export type AssetFilesResponse = {
	success: true;
	files: string[];
} | {
	success: false;
};
export const assetFiles = (path: string) => {
	return post<AssetFilesResponse>('/assets/files', { path });
};

export const buildTypeScript = (path: string, projectRoot?: string, files?: string[]) => {
	return post<{
		success: boolean;
		message?: string;
		messages?: { file: string; success: boolean; message?: string }[];
	}>('/ts/build', { path, projectRoot, files });
};

export const directoryBuildPlan = (path: string, singleProject = false) => {
	return post<{
		success: boolean;
		units?: { projectRoot?: string; godot?: string; files: string[] }[];
	}>('/build/plan', { path, mode: 'editor', singleProject });
};

export type AssetBatchOperation = "delete" | "copy" | "move";
export interface AssetBatchChange {
	old: string;
	new?: string;
};
export type AssetBatchResponse = {
	success: true;
	changes: AssetBatchChange[];
	affectedDirectories: string[];
} | {
	success: false;
	message?: string;
	changes?: AssetBatchChange[];
	affectedDirectories?: string[];
};
export const assetBatch = (operation: AssetBatchOperation, sources: string[], target?: string) => {
	return post<AssetBatchResponse>('/assets/batch', { operation, sources, target });
};

// Entries

export interface EntryLaunchInfo {
	banner?: string;
	name: string;
	file: string;
	projectRoot?: string;
	kind: "game" | "tool";
	asProj: boolean;
	projectKind?: string;
	builtin?: boolean;
};
export interface EntryListResponse {
	success: boolean;
	games: EntryLaunchInfo[];
	tools: EntryLaunchInfo[];
};
export const entryList = (refresh = false) => {
	return post<EntryListResponse>("/entry/list", { refresh });
};

// Info

export type WebIDELeftTab = "projects" | "explorer";

export interface RecentProjectRecord {
	projectRoot: string;
	lastOpenedAt: number;
}

export interface InfoRequest {
	webIDETourCompleted?: boolean;
	webIDELeftTab?: WebIDELeftTab;
	webIDERecentProjects?: RecentProjectRecord[];
};
export interface InfoResponse {
	platform: "Windows" | "macOS" | "iOS" | "Android" | "Linux" | "Web" | "Unknown";
	locale: string;
	version: string;
	engineDev: boolean;
	debugging?: boolean;
	webProfiler: boolean;
	drawerWidth: number;
	localAccess: boolean;
	webIDETourCompleted: boolean;
	workbenchStartup?: boolean;
	webIDELeftTab?: WebIDELeftTab;
	webIDERecentProjects?: RecentProjectRecord[];
};
export const info = (req?: InfoRequest) => {
	return post<InfoResponse>("/info", { ...req, embedded: isNativeIDE() });
};

export type WindowsRenderer = "auto" | "d3d12" | "opengl";
export type GodotRenderingMethod = "auto" | "forward_plus" | "mobile" | "gl_compatibility";
export interface EngineWindowSettings {
	godotRenderingMethod?: GodotRenderingMethod;
	renderer?: WindowsRenderer;
	activeRenderer?: string;
	activeGodotRenderingMethod?: Exclude<GodotRenderingMethod, "auto">;
	width: number;
	height: number;
	alwaysOnTop: boolean;
	fullScreen: boolean;
}

export type EngineSettings = {
	success: true;
	locale: string;
	window?: EngineWindowSettings;
} | {success: false};

type EngineSettingChange =
	| {action: "locale"; value: "en" | "zh-Hans"}
	| {action: "alwaysOnTop" | "fullScreen"; value: boolean}
	| {action: "renderer"; value: WindowsRenderer}
	| {action: "godotRenderingMethod"; value: GodotRenderingMethod}
	| {action: "windowSize"; width: number; height: number}
	| {action: "openWorkspace"};

export const readEngineSettings = () =>
	post<EngineSettings>("/engine-settings", {action: "read", embedded: isNativeIDE()});

export const changeEngineSetting = (change: EngineSettingChange) =>
	post<{success: boolean}>("/engine-settings", {...change, embedded: isNativeIDE()});

export const engineLicenses = () =>
	post<{success: true; licenses: string} | {success: false}>("/engine-settings/licenses");

export const tsSnapshot = async (file: string) => {
	const socket = webSocket;
	const cached = compilerSnapshot;
	const result = await post<({ success: true } & SnapshotPayload) | { success: false; message?: string }>(
		"/ts/snapshot", { file, packed: true, previous: cached?.id },
	);
	if (!result.success) return result;
	const { unpackSnapshot } = await import('./TranspileTS');
	const snapshot = unpackSnapshot(result, cached);
	if (result.snapshotId && socket === webSocket && socket?.readyState === WEB_SOCKET_OPEN) {
		compilerSnapshot = { id: result.snapshotId, snapshot };
	}
	return { success: true as const, ...snapshot };
};

// Workspace

export interface WorkspaceResponse {
	success: boolean;
	cancelled?: boolean;
	code?: string;
};
export const workspace = async (action: "choose" | "default"): Promise<WorkspaceResponse> => {
	const embedded = isNativeIDE();
	if (webSocket?.readyState !== WEB_SOCKET_OPEN) return { success: false };
	const requestId = `${importIDEClientId}-${Date.now()}-${Math.random().toString(36).slice(2)}`;
	let resolveResult!: (result: WorkspaceResponse) => void;
	const result = new Promise<WorkspaceResponse>(resolve => { resolveResult = resolve; });
	const onResult = (value: WorkspaceResponse & { requestId: string }) => {
		if (value.requestId === requestId) resolveResult(value);
	};
	const onClose = () => resolveResult({ success: false });
	eventEmitter.on("WorkspaceResult", onResult);
	eventEmitter.on(WsCloseEvent, onClose);
	try {
		const accepted = await post<WorkspaceResponse>("/workspace", { action, requestId, embedded });
		return accepted.success ? await result : accepted;
	} finally {
		eventEmitter.off("WorkspaceResult", onResult);
		eventEmitter.off(WsCloseEvent, onClose);
	}
};

// LLM Config

export interface LLMConfigItem {
	id: number;
	name: string;
	url: string;
	model: string;
	key: string;
	contextWindow: number;
	temperature: number;
	maxTokens: number;
	reasoningEffort?: string;
	customOptions?: string;
};

export interface LLMConfigListResponse {
	success: boolean;
	items?: LLMConfigItem[];
	message?: string;
};

export interface LLMConfigWriteResponse {
	success: boolean;
	code?: string;
	message?: string;
};

export async function listAgentChoices() {
	const [llm, local] = await Promise.all([listLLMConfigs(), listLocalAgentConfigs()]);
	return [
		...(llm.success ? llm.items ?? [] : []).filter(item => item.key.trim() && item.url.trim() && item.model.trim()).map(item => ({id: `llm:${item.id}`, name: `${item.name} · ${item.model}`})),
		...(local.success && local.supported ? local.items ?? [] : []).filter(item => item.verifiedAt).map(item => ({id: `local:${item.id}`, name: `${item.name} · Local`})),
	];
}

export const listLLMConfigs = () => {
	return post<LLMConfigListResponse>("/llm/list");
};

export async function transcribeDeepSeekVoice(key: string, wav: Blob, signal: AbortSignal): Promise<string> {
	const body = new FormData();
	body.append("file", wav, "speech.wav");
	const response = await fetch("https://api.deepseek.com/v1/tools/asr", {
		method: "POST",
		headers: {Authorization: `Bearer ${key}`},
		body,
		signal,
		credentials: "omit",
		redirect: "error",
	});
	if (!response.ok) throw new Error("DeepSeek voice transcription failed");
	const result = await response.json();
	if (typeof result?.text !== "string") throw new Error("Invalid DeepSeek transcription response");
	return result.text;
}

export const createLLMConfig = (item: Omit<LLMConfigItem, "id">) => {
	return post<LLMConfigWriteResponse>("/llm/create", item);
};

export const updateLLMConfig = (item: LLMConfigItem) => {
	return post<LLMConfigWriteResponse>("/llm/update", item);
};

export const deleteLLMConfig = (id: number) => {
	return post<LLMConfigWriteResponse>("/llm/delete", { id });
};

export type LocalAgentProvider = "opencode" | "codex" | "zcode" | "claude-code";
export interface LocalAgentConfigItem {
	id: number;
	name: string;
	provider: LocalAgentProvider;
	executable: string;
	extraArgs: string[];
	verifiedAt?: number;
	verifiedVersion?: string;
	verifiedFingerprint?: string;
}

export const listLocalAgentConfigs = () => post<{success: boolean; supported: boolean; items?: LocalAgentConfigItem[]; message?: string}>("/local-agent/list");
export const saveLocalAgentConfig = (item: Omit<LocalAgentConfigItem, "verifiedAt" | "verifiedVersion" | "verifiedFingerprint">) => post<{success: boolean; id?: number; message?: string}>("/local-agent/save", item);
export const deleteLocalAgentConfig = (id: number) => post<{success: boolean; message?: string}>("/local-agent/delete", {id});
export const verifyLocalAgentConfig = (id: number, projectRoot?: string) => post<{success: boolean; version?: string; verifiedAt?: number; code?: string; message?: string}>("/local-agent/verify", {id, projectRoot});

// Read

export interface ReadRequest {
	path: string;
	projFile?: string;
	projectRoot?: string;
};
export type ReadResponse = {
	success: true;
	content: string;
	fullPath: string;
} | {
	success: false;
};
export const read = (req: ReadRequest) => {
	return post<ReadResponse>("/read", req);
};

// ReadSync

export interface ReadSyncRequest {
	path: string;
	exts?: string[];
	projFile?: string;
	projectRoot?: string;
};
export type ReadSyncResponse = {
	success: false;
} | {
	success: true;
	content: string;
	fullPath: string;
};
export const readSync = (req: ReadSyncRequest) => {
	const { path } = req;
	const exts = req.exts ? req.exts.join("|") : "";
	const projFile = req.projFile ? req.projFile : "";
	const projectRoot = req.projectRoot ? req.projectRoot : "";
	const data: Record<string, string> = { path };
	if (exts !== "") data.exts = exts;
	if (projFile !== "") data.projFile = projFile;
	if (projectRoot !== "") data.projectRoot = projectRoot;
	return postSync<ReadSyncResponse>("/read-sync", data);
};

// Write

export interface WriteRequest {
	path: string;
	content: string;
};
export interface WriteResponse {
	success: boolean;
	resultCodes?: string;
};
export const write = (req: WriteRequest) => {
	return post<WriteResponse>("/write", req);
};

// Build

export interface BuildRequest {
	path: string;
	projectRoot?: string;
};
export type BuildResponse = {
	success: true;
	resultCodes: string;
} | {
	success: false;
	message?: string;
};
export const build = (req: BuildRequest) => {
	return post<BuildResponse>("/build", req);
};

export interface GodotProjectResponse {
	success: boolean;
	found?: boolean;
	projectRoot?: string;
	message?: string;
	messages?: { success: boolean; file: string; message?: string }[];
}

export const godotProject = (req: { path: string; build?: boolean }) => {
	return post<GodotProjectResponse>("/godot/project", req);
};

// Rename

export interface RenameRequest {
	old: string;
	new: string;
};
export interface RenameResponse {
	success: boolean;
};
export const rename = (req: RenameRequest) => {
	return post<RenameResponse>("/rename", req);
};

// Delete

export interface DeleteRequest {
	path: string;
};
export interface DeleteResponse {
	success: boolean;
};
export const deleteFile = (req: DeleteRequest) => {
	return post<DeleteResponse>("/delete", req);
};

// New

export interface NewRequest {
	path: string;
	content: string;
	folder: boolean;
};
export interface NewResponse {
	success: boolean;
	message: 'Failed' | 'TargetExisted' | 'SourceExisted';
};
export const newFile = (req: NewRequest) => {
	return post<NewResponse>("/new", req);
};

// List

export interface ListRequest {
	path: string;
};
export type ListResponse = {
	success: true;
	files: string[];
} | {
	success: false;
};
export const list = (req: ListRequest) => {
	return post<ListResponse>("/list", req);
};

// Stat

export interface StatRequest {
	path: string;
};
export type StatResponse = {
	success: true;
	size: number;
	isBinary: boolean;
} | {
	success: false;
	message: string;
};
export const stat = (req: StatRequest) => {
	return post<StatResponse>("/stat", req);
};

// Run

export interface RunRequest {
	file: string;
	asProj: boolean;
	returnToEditor?: boolean;
};
export interface RunResponse {
	success: boolean;
	target?: string;
	err?: string;
};
export const run = (req: RunRequest) => {
	if (req.returnToEditor) return post<RunResponse>("/run", req);
	return runWithNativeIDE(() => post<RunResponse>("/run", { ...req, waitForFrame: isNativeIDE() }));
};

export type RunStatusResponse = {
	success: true;
	running: false;
} | {
	success: true;
	running: true;
	runId: number;
	returnToEditor?: boolean;
	kind: "project" | "file";
	entryName?: string;
	fileName?: string;
	workDir?: string;
	projectRoot?: string;
} | {
	success: false;
	message?: string;
};

export const runStatus = () => {
	return post<RunStatusResponse>("/run/status");
};

// Stop

export interface StopResponse {
	success: boolean;
};
export const showGame = (runId: number) => post<{success: boolean}>("/run/show", {runId});
export const takeWorkbenchProject = () => post<{
	success: boolean;
	root?: string;
	intent?: "run" | "communityRun" | "communityOpen";
	create?: {name: string; projectType: string; prompt?: string};
}>("/ide", {action: "takeProject"});
export const returnToWorkbench = (page: "projects" | "agent" = "projects") => post<{success: boolean}>("/ide", {action: "workbench", page});

export const stop = (runId?: number) => {
	return post<StopResponse>("/stop", runId === undefined ? undefined : {runId});
};

// Zip

export interface ZipRequest {
	previewLimits?: {files: number; single: number; total: number};
	path: string;
	zipFile: string;
	obfuscated: boolean;
};
export interface ZipResponse {
	limitExceeded?: boolean;
	success: boolean;
	message?: string;
};
export const zip = (req: ZipRequest) => {
	return post<ZipResponse>("/zip", req);
};

// Unzip

export interface UnzipRequest {
	zipFile: string;
	path: string;
};
export interface UnzipResponse {
	success: boolean;
};
export const unzip = (req: UnzipRequest) => {
	return post<UnzipResponse>("/unzip", req);
};

// EditingInfo

export interface EditingInfo {
	index: number;
	files: {
		key: string,
		title: string,
		folder: boolean,
		agentSessionId?: number,
		workspaceView?: "agent" | "upload" | "git",
		repositoryRoot?: string,
		mdEditing?: boolean,
		yarnTextEditing?: boolean,
		bodyTextEditing?: boolean,
		particleTextEditing?: boolean,
		position?: {
			lineNumber: number,
			column: number
		}
		readOnly?: boolean,
	}[];
};
export interface EditingInfoRequest {
	editingInfo: string;
};
export interface EditingInfoResponse {
	success: boolean;
	editingInfo?: string;
};
export const editingInfo = (req?: EditingInfoRequest) => {
	return post<EditingInfoResponse>("/editing-info", req ?? {});
};

// Command

export interface CommandRequest {
	code: string;
	log: boolean;
};
export interface CommandResponse {
	success: boolean;
};
export const command = (req: CommandRequest) => {
	return post<CommandResponse>("/command", req);
};

// exist

export interface FileExistRequest {
	file: string;
	projFile?: string;
	projectRoot?: string;
};
export interface FileExistResponse {
	success: boolean;
};
export const exist = (req: FileExistRequest, signal?: AbortSignal) => {
	return post<FileExistResponse>("/exist", req, signal);
};

// Git

export type GitJobState = "queued" | "running" | "done" | "error" | "canceled";
export type GitKind = "init" | "clone" | "ls-remote" | "status" | "diff" | "add" | "rm" | "commit" | "pull" | "fetch" | "push" | "log" | "checkout" | "reset" | "restore" | "clean" | "branch" | "tag" | "remote" | "mv" | "verify-resource";

export interface GitFileStatus {
	path: string;
	staging: string;
	worktree: string;
};

export interface GitRemoteInfo {
	name: string;
	urls: string[];
};

export interface GitBranchInfo {
	name: string;
	hash?: string;
	current: boolean;
	unborn?: boolean;
	remote?: string;
};

export interface GitTagInfo {
	name: string;
	hash: string;
	ref?: string;
};

export interface GitCommitFile {
	path: string;
	status: string;
};

export interface GitLogCommit {
	hash: string;
	message: string;
	author: string;
	email: string;
	when: string;
	files?: GitCommitFile[];
};

export interface GitStatus {
	id: number;
	state: GitJobState;
	kind: GitKind;
	repoPath: string;
	startedAt?: string;
	endedAt?: string;
	progress?: number;
	message?: string;
	error?: string;
	data?: any;
};

export interface GitRunRequest {
	repoPath: string;
	command: string;
	authId?: number;
	optionsJSON?: string;
};

export type GitRunResponse = {
	success: true;
	jobId: number;
} | {
	success: false;
	message?: string;
	needsCredentialSelection?: boolean;
	host?: string;
	credentials?: GitCredentialMeta[];
};

export const gitRun = (req: GitRunRequest) => {
	return post<GitRunResponse>("/git/run", req);
};

export type GitJobStatusResponse = {
	success: true;
	status: GitStatus;
	command: string;
} | {
	success: false;
	message?: string;
};

export const gitStatus = (req: { jobId: number }) => {
	return post<GitJobStatusResponse>("/git/status", req);
};

export const gitCancel = (req: { jobId: number }) => {
	return post<{ success: boolean; message?: string; }>("/git/cancel", req);
};

export type GitSummaryResponse = {
	success: true;
	isRepo: boolean;
	message?: string;
	clean?: boolean;
	currentBranch?: string;
	defaultRemote?: GitRemoteInfo;
	remotes?: GitRemoteInfo[];
	branches?: GitBranchInfo[];
	lastCommit?: GitLogCommit;
	status?: GitStatus;
		branchStatus?: GitStatus;
		remoteStatus?: GitStatus;
		historyStatus?: GitStatus;
		tagStatus?: GitStatus;
	} | {
	success: false;
	message?: string;
	status?: GitStatus;
};

export const gitSummary = (req: { repoPath: string }) => {
	return post<GitSummaryResponse>("/git/summary", req);
};

export type GitSyncResponse = {
	success: boolean;
	message?: string;
	jobId?: number;
	status?: GitStatus;
};

export const gitStatusFiles = (req: { repoPath: string }) => {
	return post<GitSyncResponse>("/git/status-files", req);
};

export const gitDiscardUntracked = (req: { repoPath: string; paths: string[] }) => {
	return post<{ success: boolean; message?: string; removed?: string[]; }>("/git/discard-untracked", req);
};

export interface GitFileDiffResponse {
	success: boolean;
	message?: string;
	status?: GitStatus;
	data?: {
		path?: string;
		staged?: boolean;
		mode?: "diff" | "empty" | "binary" | "large";
		oldText?: string;
		newText?: string;
		binary?: boolean;
		oldSize?: number;
		newSize?: number;
		message?: string;
	};
};

export const gitFileDiff = (req: { repoPath: string; path: string; staged?: boolean }) => {
	return post<GitFileDiffResponse>("/git/file-diff", req);
};

export const gitCommitFileDiff = (req: { repoPath: string; commit: string; path: string }) => {
	return post<GitFileDiffResponse>("/git/commit-file-diff", req);
};

export interface GitCommitFilesResponse {
	success: boolean;
	message?: string;
	status?: GitStatus;
	data?: {
		hash?: string;
		files?: GitCommitFile[];
	};
}

export const gitCommitFiles = (req: { repoPath: string; commit: string }) => {
	return post<GitCommitFilesResponse>("/git/commit-files", req);
};

export const gitHistory = (req: { repoPath: string; limit?: number }) => {
	return post<GitSyncResponse>("/git/history", req);
};

export const gitRemotes = (req: { repoPath: string; command?: string }) => {
	return post<GitSyncResponse>("/git/remotes", req);
};

export const gitBranches = (req: { repoPath: string; command?: string }) => {
	return post<GitSyncResponse>("/git/branches", req);
};

export const gitTags = (req: { repoPath: string; command?: string }) => {
	return post<GitSyncResponse>("/git/tags", req);
};

export interface GitProfile {
	name: string;
	email: string;
};

export const gitProfileGet = () => {
	return post<{ success: boolean; profile?: GitProfile; message?: string; }>("/git/profile/get", {});
};

export const gitProfileSave = (req: GitProfile) => {
	return post<{ success: boolean; message?: string; }>("/git/profile/save", req);
};

export interface GitCredentialMeta {
	id: number;
	host: string;
	label: string;
	type: "basic" | "token";
	username?: string;
	createdAt?: number;
	updatedAt?: number;
	lastUsedAt?: number;
};

export const gitAuthList = (req: { host?: string } = {}) => {
	return post<{ success: boolean; items?: GitCredentialMeta[]; message?: string; }>("/git/auth/list", req);
};

export const gitAuthMatch = (req: { repoPath?: string; command?: string; url?: string }) => {
	return post<{ success: boolean; host?: string; items?: GitCredentialMeta[]; needsSelection?: boolean; authId?: number; message?: string; }>("/git/auth/match", req);
};

export const gitAuthSave = (req: {
	id?: number;
	host: string;
	label: string;
	type: "basic" | "token";
	username?: string;
	password?: string;
	token?: string;
}) => {
	return post<{ success: boolean; id?: number; message?: string; }>("/git/auth/save", req);
};

export const gitAuthDelete = (req: { id: number }) => {
	return post<{ success: boolean; message?: string; }>("/git/auth/delete", req);
};

export const gitAuthTest = (req: { repoPath: string; url: string; authId?: number }) => {
	return post<GitSyncResponse>("/git/auth/test", req);
};

// saveLog

export type SaveLogResponse = {
	success: true;
	path: string;
} | {
	success: false;
};
export const saveLog = () => {
	return post<SaveLogResponse>("/log/save", {});
};

// checkYarn

export interface CheckYarnRequest {
	code: string;
};
export type CheckYarnResponse = {
	success: true;
	syntaxError: string;
} | {
	success: false;
};
export const checkYarn = (req: CheckYarnRequest) => {
	return post<CheckYarnResponse>("/yarn/check", req);
};


// checkYarnFile

export interface CheckYarnFileRequest {
	code: string;
};
export type CheckYarnFileResponse = {
	success: false;
	message: string;
	line: number;
	column: number;
	node: string;
} | {
	success: true;
};
export const checkYarnFile = (req: CheckYarnFileRequest) => {
	return post<CheckYarnFileResponse>("/yarn/check-file", req);
};

// buildWa

export interface BuildWaRequest {
	path: string;
};
export type BuildWaResponse = {
	success: true;
} | {
	success: false;
	message: string;
};
export const buildWa = (req: BuildWaRequest) => {
	return post<BuildWaResponse>("/wa/build", req);
};

// formatWa

export interface FormatWaRequest {
	file: string;
};
export type FormatWaResponse = {
	success: true;
	code: string;
} | {
	success: false;
};
export const formatWa = (req: FormatWaRequest) => {
	return post<FormatWaResponse>("/wa/format", req);
};


// createWa

export interface CreateWaRequest {
	path: string;
};
export type CreateWaResponse = {
	success: true;
} | {
	success: false;
	message: string;
};
export const createWa = (req: CreateWaRequest) => {
	return post<CreateWaResponse>("/wa/create", req);
};

// updateDora

export interface UpdateDoraRequest {
	path: string;
};
export type UpdateDoraResponse = {
	success: true;
} | {
	success: false;
	message: string;
};
export const updateDora = (req: UpdateDoraRequest) => {
	return post<UpdateDoraResponse>("/wa/update_dora", req);
};

// download

export interface DownloadRequest {
	url: string;
	target: string;
};
export type DownloadResponse = {
	success: boolean;
};
export const download = (req: DownloadRequest) => {
	return post<DownloadResponse>("/download", req);
};

// agent

export interface AgentProjectRootResponse {
	success: boolean;
	found?: boolean;
	projectRoot?: string;
	title?: string;
	message?: string;
	nativeExport?: NativeGameFormat;
	nativeExports?: NativeGameFormat[];
	androidExportOnDevice?: boolean;
};

export type NativeGameFormat = 'windows' | 'android';
export type GamePackageFormat = NativeGameFormat | 'html' | 'http';
export interface AndroidGameInfo {
	packageName: string;
	title: string;
	versionName: string;
	versionCode: number;
}
export type ExportTemplateSource = 'AtomGit' | 'GitHub';
interface NativeExportResult {
	success: boolean;
	archive?: string;
	signingKey?: string;
	message?: string;
	canceled?: boolean;
	pending?: boolean;
}
export interface ExportTemplateState {
	success: boolean;
	target?: 'android' | 'windows-x64';
	source?: ExportTemplateSource;
	progress?: number;
	canceled?: boolean;
	result?: NativeExportResult;
	retained?: boolean;
	attempt?: number;
	message?: string;
}
const gameExportRoute = (signing: boolean) => signing ? '/native-game/sign' : '/native-game/export';
export const exportTemplateState = (id: string, signing: boolean, action: 'status' | ExportTemplateSource | 'cancel' | 'finish', attempt?: number) =>
	post<ExportTemplateState>(gameExportRoute(signing), {templateJob: id, templateAction: action, templateAttempt: attempt, retainResult: action === 'status'}, AbortSignal.timeout(10000));
export const exportGame = (path: string, format: GamePackageFormat, android?: {
	game: AndroidGameInfo;
	password: string;
	key?: string;
}, templateJob?: string) => post<NativeExportResult>(gameExportRoute(android !== undefined), {path, format, android, templateJob}, templateJob ? AbortSignal.timeout(10000) : undefined);

export interface AgentPendingInput {id:number;content:string;delivery:"queue"|"steer";held:boolean;status:string}
export interface AgentInputSubmission {delivery?:"queue"|"steer";requestId?:string;action?:"cancel"|"edit"|"steer"|"resume"|"hold"|"release";inputId?:number}
export interface AgentSession {
 pendingInputs?:AgentPendingInput[];
	id: number;
	projectRoot: string;
	title: string;
	kind: "main" | "sub";
	rootSessionId: number;
	parentSessionId?: number;
	memoryScope: string;
	workMode: "code" | "plan";
	status: "IDLE" | "RUNNING" | "WAITING_USER" | "DONE" | "FAILED" | "STOPPED";
	currentTaskId?: number;
	currentTaskStatus?: "IDLE" | "RUNNING" | "WAITING_USER" | "DONE" | "FAILED" | "STOPPED";
	currentTaskFinalizing?: boolean;
	createdAt: number;
	updatedAt: number;
	metrics?: AgentMetrics;
};

export interface AgentQuestionOption {
	id: string;
	label: string;
	description?: string;
	recommended?: boolean;
}

export interface AgentQuestion {
	id: string;
	prompt: string;
	description?: string;
	type: "single_choice" | "multiple_choice" | "text";
	required: boolean;
	options?: AgentQuestionOption[];
	allowOther: boolean;
	placeholder?: string;
}

export interface AgentQuestionnaire {
	id: number;
	sessionId: number;
	taskId: number;
	step: number;
	status: "PENDING";
	schema: {
		title: string;
		description?: string;
		questions: AgentQuestion[];
	};
	createdAt: number;
}

export interface AgentQuestionnaireAnswer {
	questionId: string;
	status: "answered" | "skipped";
	selectedOptionIds?: string[];
	otherText?: string;
	text?: string;
}

export interface AgentContextMetric {
	usedTokens: number;
	maxTokens: number;
	ratio: number;
	messagesTokens?: number;
	optionsTokens?: number;
	toolDefinitionsTokens?: number;
	reservedOutputTokens?: number;
	structuralOverhead?: number;
	contextWindow?: number;
	source?: string;
	phase?: string;
	step?: number;
	updatedAt?: number;
};

export interface AgentMetrics {
	context?: AgentContextMetric;
	usage?: AgentTokenUsageMetric;
}

export interface AgentTokenUsageMetric {
	inputTokens: number;
	outputTokens: number;
	totalTokens?: number;
	cachedInputTokens?: number;
	cacheMissInputTokens?: number;
	reasoningOutputTokens?: number;
	requestCount: number;
	cacheReportedRequestCount?: number;
	model?: string;
	phase?: string;
	step?: number;
	updatedAt?: number;
};

export interface AgentSessionMessage {
 inputKind?:"steer";
 afterStep?:number;
	id: number;
	sessionId: number;
	taskId?: number;
	role: "user" | "assistant";
	content: string;
	displayContent?: string;
	createdAt: number;
	updatedAt: number;
};

export interface AgentSessionStep {
	id: number;
	sessionId: number;
	taskId: number;
	step: number;
	tool: string;
	status: "PENDING" | "RUNNING" | "DONE" | "FAILED" | "STOPPED";
	reason: string;
	reasoningContent: string;
	params?: Record<string, unknown>;
	result?: Record<string, unknown>;
	checkpointId?: number;
	checkpointSeq?: number;
	files?: { path: string; op: string }[];
	createdAt: number;
	updatedAt: number;
};

export interface AgentVisionImageResult {
	success: boolean;
	path?: string;
	format?: string;
	width?: number;
	height?: number;
	dataUrl?: string;
	message?: string;
}

export function getAgentVisionImageByPath(sessionId: number, path: string) {
	return post<AgentVisionImageResult>("/agent/vision/asset", {sessionId, path});
}

export interface AgentChangeSetFileItem {
	path: string;
	op: "write" | "create" | "delete";
	checkpointCount: number;
	checkpointIds: number[];
};

export interface AgentChangeSetSummary {
	success: true;
	taskId: number;
	checkpointCount: number;
	filesChanged: number;
	files: AgentChangeSetFileItem[];
	latestCheckpointId?: number;
	latestCheckpointSeq?: number;
};

export interface AgentSubAgentMemoryEntry {
	sourceSessionId: number;
	sourceTaskId: number;
	content: string;
	evidence: string[];
	createdAt: string;
};

export interface AgentCheckpointItem {
	id: number;
	taskId: number;
	seq: number;
	status: string;
	summary: string;
	toolName: string;
	createdAt: number;
};

export interface AgentCheckpointDiffFile {
	path: string;
	op: "write" | "create" | "delete";
	beforeExists: boolean;
	afterExists: boolean;
	beforeContent: string;
	afterContent: string;
};

export interface AgentSessionSpawnInfo {
	prompt: string;
	goal: string;
	expectedOutput?: string;
	filesHint?: string[];
	status?: "RUNNING" | "DONE" | "FAILED" | "STOPPED";
	success?: boolean;
	cleared?: boolean;
	sourceTaskId?: number;
	changeSet?: AgentChangeSetSummary;
	memoryEntry?: AgentSubAgentMemoryEntry;
	memoryEntryError?: string;
	createdAt?: string;
};

export interface AgentPendingMergeJob {
	jobId: string;
	sourceAgentId: string;
	sourceTitle: string;
	createdAt: string;
	attempts?: number;
	lastError?: string;
};

export interface AgentSessionPatch {
	name: "AgentSessionPatch";
	sessionId: number;
	session?: AgentSession;
	metrics?: AgentMetrics;
	sessionDeleted?: boolean;
	message?: AgentSessionMessage;
	step?: AgentSessionStep;
	checkpoint?: AgentCheckpointItem;
	checkpoints?: AgentCheckpointItem[];
	removedStepIds?: number[];
	relatedSessions?: AgentSession[];
	pendingMergeCount?: number;
	pendingMergeJobs?: AgentPendingMergeJob[];
	spawnInfo?: AgentSessionSpawnInfo;
	pendingQuestionnaire?: AgentQuestionnaire | false;
	hasActivePlan?: boolean;
};

if (
	typeof window !== "undefined"
	&& new URLSearchParams(window.location.search).get("doraPerf") === "1"
) {
	const diagnosticsWindow = window as typeof window & {
		__doraPerfEmitAgentSessionPatch?: (patch: AgentSessionPatch) => boolean;
	};
	diagnosticsWindow.__doraPerfEmitAgentSessionPatch = (patch) => {
		eventEmitter.emit("AgentSessionPatch", patch);
		return true;
	};
}

export type AgentSessionDetailResponse = {
	success: true;
	session: AgentSession;
	relatedSessions: AgentSession[];
	pendingMergeCount?: number;
	pendingMergeJobs?: AgentPendingMergeJob[];
	spawnInfo?: AgentSessionSpawnInfo;
	messages: AgentSessionMessage[];
	/** Older messages omitted from the requested view, not deleted. */
	hasEarlierMessages?: boolean;
	steps: AgentSessionStep[];
	checkpoints?: AgentCheckpointItem[];
	pendingQuestionnaire?: AgentQuestionnaire;
	hasActivePlan: boolean;
} | {
	success: false;
	message: string;
};

export type AgentRunningSessionsResponse = {
	success: true;
	sessions?: AgentSession[];
} | {
	success: false;
	message: string;
};

export type AgentTaskStatusResponse = {
	success: true;
	session: AgentSession;
	relatedSessions?: AgentSession[];
	pendingMergeCount?: number;
	pendingMergeJobs?: AgentPendingMergeJob[];
	spawnInfo?: AgentSessionSpawnInfo;
	messages: AgentSessionMessage[];
	steps: AgentSessionStep[];
	checkpoints: AgentCheckpointItem[];
	pendingQuestionnaire?: AgentQuestionnaire;
	hasActivePlan: boolean;
} | {
	success: false;
	message: string;
};

export const projectRoot = (req: { path: string; isDir: boolean; }) => {
	return post<AgentProjectRootResponse>("/agent/project-root", req);
};

export const agentProjectRoot = projectRoot;

export interface AgentStorageUsage {
	database: {allocatedBytes: number; freeBytes: number; usedBytes: number; pageSize: number; pageCount: number; freePageCount: number};
	records: {sessions: number; messages: number; tasks: number; steps: number; checkpoints: number; entries: number; references: number};
	payload: {messageBytes: number; taskPromptBytes: number; stepBytes: number; checkpointRawBytes: number; checkpointStoredBytes: number};
	orphanHeavyData: {success: boolean; taskCount: number; checkpointCount: number; entryCount: number; stepCount: number; referenceCount: number; rawBytes: number; candidateTaskIds: number[]};
}

/** agent.db allocation and logical payload sizes; excludes project .agent files. */
export const cleanupAgentStorage = () =>
	post<{success: boolean; cleaned?: number; failed?: number; code?: string}>("/agent/storage/cleanup");

export const agentStorageUsage = () => post<{success: true; usage: AgentStorageUsage} | {success: false; message: string}>("/agent/storage/usage");

export const agentSessionCreate = (req: { projectRoot: string; title?: string; }) => {
	return post<{
		success: true;
		session: AgentSession;
	} | {
		success: false;
		message: string;
	}>("/agent/session/create", req);
};

export const agentSessionCreateSub = (req: { parentSessionId: number; title?: string; }) => {
	return post<{
		success: true;
		session: AgentSession;
	} | {
		success: false;
		message: string;
	}>("/agent/session/create-sub", req);
};

export const agentSessionGet = (req: { sessionId: number; }) => {
	return post<AgentSessionDetailResponse>("/agent/session/get", req);
};

export const agentSessionSetMode = (req: { sessionId: number; workMode: "code" | "plan"; }) => {
	return post<{
		success: true;
		session: AgentSession;
	} | {
		success: false;
		message: string;
	}>("/agent/session/mode", req);
};

export const agentSessionSend = (req: { sessionId: number; prompt: string; llmConfigId: number; disabledAgentTools?: string[]; workMode?: "code" | "plan"; submission?:AgentInputSubmission }) => {
	return post<{
		success: true;
		sessionId: number;
		taskId: number;
	} | {
		success: false;
		message: string;
	}>("/agent/session/send", req);
};

export const agentSessionSendLocal = (req: {sessionId: number; prompt: string; localAgentConfigId: number;submission?:AgentInputSubmission}) => {
	return post<{success: true; sessionId: number; taskId: number} | {success: false; message: string}>("/agent/session/send-local", req);
};

export const agentSessionNewLocal = (sessionId: number) => post<{success: boolean; message?: string}>("/agent/session/local/new", {sessionId});
export const agentSessionLocalInfo = (sessionId: number) => post<{success: boolean; info?: {configId: number; provider: LocalAgentProvider; resumeId?: string; generation: number}; message?: string}>("/agent/session/local/info", {sessionId});

export const agentSessionContinue = (req: { sessionId: number; llmConfigId: number; disabledAgentTools?: string[] }) => {
	return post<{
		success: true;
		sessionId: number;
		taskId: number;
	} | {
		success: false;
		message: string;
	}>("/agent/session/continue", req);
};

export const agentSessionFinishHandoff = (req: { sessionId: number; llmConfigId: number }) => {
	return post<{
		success: true;
		sessionId: number;
		taskId: number;
	} | {
		success: false;
		message: string;
	}>("/agent/session/finish-handoff", req);
};

export const agentSessionResend = (req: { sessionId: number; messageId: number; prompt: string; llmConfigId: number; disabledAgentTools?: string[]; workMode?: "code" | "plan"; submission?:AgentInputSubmission }) => {
	return post<{
		success: true;
		sessionId: number;
		taskId: number;
	} | {
		success: false;
		message: string;
	}>("/agent/session/resend", req);
};

export const agentQuestionnaireRespond = (req: {
	sessionId: number;
	questionnaireId: number;
	answers: AgentQuestionnaireAnswer[];
	llmConfigId: number;
}) => {
	return post<{
		success: true;
		sessionId: number;
		taskId: number;
	} | {
		success: false;
		message: string;
	}>("/agent/session/questionnaire/respond", req);
};

export const agentQuestionnaireCancel = (req: {
	sessionId: number;
	questionnaireId: number;
	llmConfigId: number;
}) => {
	return post<{
		success: true;
		sessionId: number;
		taskId: number;
	} | {
		success: false;
		message: string;
	}>("/agent/session/questionnaire/cancel", req);
};

export const agentTaskStatus = (req: { sessionId: number; }) => {
	return post<AgentTaskStatusResponse>("/agent/task/status", req);
};

export const agentRunningTasks = () => {
	return post<AgentRunningSessionsResponse>("/agent/task/running", {});
};

export const agentTaskStop = (req: { sessionId: number; }) => {
	return post<{ success: boolean; message?: string; }>("/agent/task/stop", req);
};

export const agentCheckpointList = (req: { sessionId: number; taskId?: number; }) => {
	return post<{
		success: true;
		taskId: number;
		checkpoints: AgentCheckpointItem[];
	} | {
		success: false;
		message: string;
	}>("/agent/checkpoint/list", req);
};

export const agentCheckpointDiff = (req: { sessionId: number; checkpointId: number; }) => {
	return post<{
		success: true;
		files: AgentCheckpointDiffFile[];
	} | {
		success: false;
		message: string;
	}>("/agent/checkpoint/diff", req);
};

export const agentTaskDiff = (req: { sessionId: number; taskId: number; }) => {
	return post<{
		success: true;
		files: AgentCheckpointDiffFile[];
	} | {
		success: false;
		message: string;
	}>("/agent/task/diff", req);
};

export const agentCheckpointRollback = (req: { sessionId: number; checkpointId: number; }) => {
	return post<{
		success: true;
		checkpointId: number;
	} | {
		success: false;
		message: string;
	}>("/agent/checkpoint/rollback", req);
};

export const agentTaskRollback = (req: { sessionId: number; taskId: number; }) => {
	return post<{
		success: true;
		taskId: number;
		checkpointId: number;
		checkpointCount?: number;
	} | {
		success: false;
		message: string;
	}>("/agent/task/rollback", req);
};

export const addAgentSessionPatchListener = (listener: (patch: AgentSessionPatch) => void) => {
	eventEmitter.on("AgentSessionPatch", listener);
};

export const removeAgentSessionPatchListener = (listener: (patch: AgentSessionPatch) => void) => {
	eventEmitter.off("AgentSessionPatch", listener);
};

// Engine-owned updater. No paths or download URLs are accepted from the browser.
export interface EngineUpdateState {
 serial: number;
 phase: 'idle' | 'checking' | 'available' | 'current' | 'error' | 'downloading' | 'canceling' | 'ready' | 'installing';
 source: 'AtomGit' | 'GitHub';
 currentVersion: string;
 targetVersion?: string;
 publishedAt?: string;
 releaseUrl?: string;
 available: boolean;
 ignored: boolean;
 canIgnore: boolean;
 ignoredVersion?: string;
 comparison?: number;
 platform: string;
 packagePlatform?: string;
 packageSize?: number;
 installSupported: boolean;
 canDownload: boolean;
 windows: boolean;
 prepared: boolean;
 checkedAt: number;
 usedCache: boolean;
 message: string;
 progress?: {progress: number; message: string; source?: string};
}
export const engineUpdateState = () => post<EngineUpdateState>('/engine-update/state');
export const engineUpdateAction = (action: 'check' | 'download' | 'cancel' | 'discard' | 'ignore' | 'install', data: {source?: EngineUpdateState['source']; platform?: string; confirmed?: boolean} = {}) => post<{success: boolean}>(`/engine-update/${action}`, data);
