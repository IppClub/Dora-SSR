// Run with this checkout's Assets and a freshly built engine.
import {App, PlatformType, Cache, Content, Path, json, thread, wait, sleep} from "Dora";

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
	const batch = Cache.loadBatchAsync(batchFiles, value => progress.push(value));
	check(batch.length === 5, "batch returns one result per input including duplicates");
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
	check(Cache.loadBatchAsync([], () => { emptyProgress++; }).length === 0 && emptyProgress === 0, "empty batch returns no results or progress");
	check(App.frame === emptyFrame, "empty batch returns without yielding a frame");
	if (App.platform === PlatformType.Web) {
		const frames: number[] = [];
		const startFrame = App.frame;
		const cachedBatch = Cache.loadBatchAsync([good, good, good], () => frames.push(App.frame));
		check(cachedBatch.length === 3 && cachedBatch.every(item => item.success), "Web cached batch completes every request");
		check(frames.length === 3 && frames.every((frame, i) => frame > (i === 0 ? startFrame : frames[i - 1])), "Web yields a frame between cached imports");
	}
	const successes = Cache.loadBatchAsync([good, good]);
	check(successes.length === 2 && successes.every(item => item.success), "all cached successes without a progress handler");
	const failures = Cache.loadBatchAsync([missing, unsupported, bad]);
	check(failures.length === 3 && failures.every(item => !item.success), "all failures still return every result");
	const mixed = Cache.loadBatchAsync([missing, unsupported, good]);
	check(mixed.length === 3 && mixed[0].resourcePath === missing && mixed[1].resourcePath === unsupported && mixed[2].success, "immediate callbacks preserve order with pending reads");
	check(!Cache.loadAsync([good, missing]), "legacy batch boolean remains compatible");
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
