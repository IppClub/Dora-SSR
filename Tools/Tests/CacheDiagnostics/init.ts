// Run with this checkout's Assets and a freshly built engine.
import {App, PlatformType, Cache, Content, Path, json, thread, wait, sleep} from "Dora";
import type {CacheLoadResult} from "Dora";

interface Diagnostic {
	code: string;
	stage: string;
	resourcePath: string;
	message: string;
	cause?: Diagnostic;
}
interface Report {
	version: number;
	resourcePath: string;
	state: string;
	diagnostics: Diagnostic[];
}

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

const good = Path(folder, "good.png");
const bad = Path(folder, "bad.png");
const missing = Path(folder, "missing.png");
const empty = Path(folder, "empty.png");
const unsupported = Path(folder, 'unsupported."diagnostic');
const missingAudio = Path(folder, "missing.wav");
for (const file of [good, bad, missing, empty]) Cache.unload(file);
if (Content.exist(missing)) Content.remove(missing);
check(Content.save(good, Content.load("Image/logo.png")), "prepare valid image");
check(Content.save(bad, "This is not a PNG image"), "prepare corrupt image");
check(Content.save(empty, ""), "prepare empty image");

const reports: {[path: string]: Report} = {};
const snapshots: {[path: string]: string} = {};
const counts: {[path: string]: number} = {};
let completed = 0;
const files = [good, bad, missing, empty, unsupported, missingAudio];
for (const file of files) {
	Cache.loadAsyncDetailed(file, (success, text) => {
		const [decoded, decodeError] = json.decode(text);
		check(decoded !== undefined && decodeError === undefined, `valid JSON for ${file}`);
		const report = decoded as Report;
		check(report.version === 1 && report.resourcePath === file, `request identity for ${file}`);
		check(success === (file === good) && report.state === (success ? "ready" : "failed"), `result for ${file}`);
		reports[file] = report;
		snapshots[file] = text;
		counts[file] = (counts[file] === undefined ? 0 : counts[file]) + 1;
		completed++;
	});
}

thread(() => {
	wait(() => completed === files.length);
	for (const file of files) check(counts[file] === 1, `one completion for ${file}`);
	check(reports[good].diagnostics.length === 0, "success has no diagnostics");
	for (const file of [bad, missing, empty]) {
		const diagnostic = reports[file].diagnostics[0];
		check(diagnostic.code === "TEXTURE_LOAD_FAILED" && diagnostic.resourcePath === file, `texture context for ${file}`);
		const cause = diagnostic.cause!;
		const read = file === missing;
		check(cause.code === (read ? "RESOURCE_READ_FAILED" : "IMAGE_DECODE_FAILED"), `root cause for ${file}`);
		check(cause.stage === (read ? "read" : "decode") && cause.resourcePath === file && cause.message.length > 0, `root context for ${file}`);
	}
	check(reports[unsupported].diagnostics[0].code === "UNSUPPORTED_RESOURCE_TYPE"
		&& reports[unsupported].diagnostics[0].stage === "dispatch", "unsupported type identifies dispatch");
	check(reports[missingAudio].diagnostics[0].code === "RESOURCE_LOAD_FAILED", "other loaders retain generic failure");
	// A cached success and unsupported type may finish immediately while disk reads are pending.
	const batchFiles = [good, missing, good, bad, good];
	const progress: number[] = [];
	const batch: CacheLoadResult[] = [];
	const batchSuccess: boolean = Cache.loadAsync(batchFiles, (value, item) => {
		check(item.index >= 1 && item.index <= batchFiles.length && batch[item.index - 1] === undefined,
			`unique original index ${item.index} for ${item.resourcePath}`);
		batch[item.index - 1] = item;
		progress.push(value);
	}, true);
	check(batchSuccess === false && batch.length === 5, "batch reports one result per input and returns aggregate failure");
	check(progress.length === 5 && progress.every((value, i) => value === (i + 1) / 5), "batch progress includes failures and reaches one");
	let failed = 0;
	for (let i = 0; i < batch.length; i++) {
		const item = batch[i];
		const [decoded, decodeError] = json.decode(item.report);
		check(decoded !== undefined && decodeError === undefined, `batch report JSON at ${i}`);
		const report = decoded as Report;
		check(item.resourcePath === batchFiles[i] && report.resourcePath === batchFiles[i], `batch preserves input order at ${i}`);
		check(item.success === (batchFiles[i] === good) && report.state === (item.success ? "ready" : "failed"), `batch success at ${i}`);
		if (!item.success) {
			failed++;
			check(report.diagnostics[0].cause!.code === (batchFiles[i] === missing ? "RESOURCE_READ_FAILED" : "IMAGE_DECODE_FAILED"), `batch cause at ${i}`);
		}
	}
	check(failed === 2, "five inputs have exactly two failures");
	check(batch[0] !== batch[2] && batch[2] !== batch[4], "duplicate requests have separate result entries");
	const emptyFrame = App.frame;
	let emptyProgress = 0;
	check(Cache.loadAsync([], () => { emptyProgress++; }, true) === true && emptyProgress === 0, "empty batch succeeds without progress");
	check(App.frame === emptyFrame, "empty batch returns without yielding a frame");
	const single: CacheLoadResult[] = [];
	const singleSuccess = Cache.loadAsync(good, (value, item) => {
		check(value === 1 && item.index === 1, "single path reports full progress and index one");
		single.push(item);
	}, true);
	check(singleSuccess && single.length === 1 && single[0].resourcePath === good && single[0].success, "detailed single path reports one result");
	if (App.platform === PlatformType.Web) {
		const frames: number[] = [];
		const startFrame = App.frame;
		const cachedSuccess = Cache.loadAsync([good, good, good], (_value, item) => {
			check(item.success && item.index === frames.length + 1, "Web reports cached requests in input order");
			frames.push(App.frame);
		}, true);
		check(cachedSuccess, "Web cached batch succeeds");
		check(frames.length === 3 && frames.every((frame, i) => frame > (i === 0 ? startFrame : frames[i - 1])), "Web yields a frame between cached imports");
	}
	check(Cache.loadAsync([good, good], undefined, true) === true && Cache.loadAsync([missing], undefined, true) === false,
		"detailed flag without a callback still returns a boolean");
	const failures: CacheLoadResult[] = [];
	const failureBatchSuccess = Cache.loadAsync([missing, unsupported, bad], (_value, item) => failures.push(item), true);
	check(!failureBatchSuccess && failures.length === 3 && failures.every(item => !item.success), "all failures still report every completion");
	const mixed: CacheLoadResult[] = [];
	Cache.loadAsync([missing, unsupported, good], (_value, item) => {
		mixed[item.index - 1] = item;
	}, true);
	check(mixed.length === 3 && mixed[0].resourcePath === missing && mixed[1].resourcePath === unsupported && mixed[2].success,
		"immediate callbacks retain original indices with pending reads");
	const mutableFiles = [good, missing, good];
	const snapshot: CacheLoadResult[] = [];
	Cache.loadAsync(mutableFiles, (value, item) => {
		snapshot[item.index - 1] = item;
		if (value === 1 / 3) mutableFiles.splice(1, 1);
	}, true);
	check(snapshot.length === 3 && snapshot[1].resourcePath === missing && !snapshot[1].success && snapshot[2].resourcePath === good,
		"detailed loading keeps the original inputs when progress mutates the caller's array");
	const legacyProgress: number[] = [];
	const legacyResult: boolean = Cache.loadAsync([good, missing], value => legacyProgress.push(value));
	check(legacyResult === false && legacyProgress.length === 2 && legacyProgress[0] === 0.5 && legacyProgress[1] === 1,
		"legacy batch returns a boolean and reports completion progress");
	const detailed: boolean = App.platform === PlatformType.Web;
	const optionalReport = Cache.loadAsync(good, (_value, item) => {
		check(detailed ? item?.success === true : item === undefined, "dynamic detailed flag controls the progress item");
	}, detailed);
	check(optionalReport, "dynamic detailed flag retains the boolean result");
	const savedFailure = snapshots[bad];
	check(Content.save(bad, Content.load("Image/logo.png")), "replace corrupt image for retry");
	let retried = false;
	Cache.loadAsyncDetailed(bad, (success, text) => {
		const [report] = json.decode(text);
		check(success && (report as Report).diagnostics.length === 0, "retry succeeds without stale diagnostics");
		retried = true;
	});
	wait(() => retried);
	const [oldReport] = json.decode(savedFailure);
	check((oldReport as Report).state === "failed", "old snapshot survives retry");
	const [oldBatchReport] = json.decode(batch[3].report);
	check(!batch[3].success && (oldBatchReport as Report).state === "failed", "batch snapshot survives a later retry");
	let cached = false;
	Cache.loadAsyncDetailed(good, (success, text) => {
		const [report] = json.decode(text);
		check(success && (report as Report).diagnostics.length === 0, "cache hit succeeds");
		cached = true;
	});
	check(cached, "cache hit callback can complete immediately");
	check(Cache.loadAsync(good), "legacy success contract");
	check(!Cache.loadAsync(missing), "legacy failure contract");
	check(!Cache.loadAsync([good, missing]), "legacy batch failure contract");
	for (const file of [good, bad]) Cache.unload(file);
	saveResult({status: "passed", platform: App.platform, checks, reports});
	finished = true;
});

thread(() => {
	sleep(15);
	if (!finished) check(false, "timed out waiting for load completions");
});
