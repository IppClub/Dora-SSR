// @preview-file off
import {App, Content, Path, thread} from "Dora";
import {preparePinnedUpdatePackage, type PreparedUpdate, type UpdatePackageFailure, type UpdateProgress, type UpdateSource} from "Script/Tools/SelfUpdater/UpdateSync";

type Template = "android" | "windows-x64";
type Result = {folder?: string; message?: string};
type Progress = (this: void, state: UpdateProgress) => void;
type Download = {source?: UpdateSource; task: Promise<Result>; progress?: UpdateProgress; listeners: Progress[]};
const pending: Partial<Record<Template, Download>> = {};

function usable(folder: string, target: Template, apk: string) {
	const file = Path(folder, target === "android" ? apk : "Dora.exe");
	if (!Content.exist(file) || Content.isdir(file)) return false;
	return target === "android"
		? Content.read(file, 0, 4) === string.char(0x50, 0x4b, 3, 4)
		: Content.read(file, 0, 2) === "MZ" && Content.isdir(Path(folder, "Script", "Lib"));
}

const failureMessages: Record<UpdatePackageFailure, [string, string]> = {
	metadataDownload: ["无法下载此修订版的签名记录。", "Could not download the signed record for this revision."],
	transfer: ["下载未完成，请检查网络连接和可用磁盘空间。", "Download did not finish. Check your connection and available disk space."],
	timeout: ["连续 60 秒未收到新数据，下载已超时。", "The download timed out after 60 seconds without new data."],
	signature: ["发布签名校验失败。", "Release signature verification failed."],
	revision: ["发布记录与引擎版本或目标平台不匹配。", "The release record does not match the engine build or target platform."],
	integrity: ["下载文件未通过大小或 SHA-256 校验。", "The downloaded file failed size or SHA-256 verification."],
	storage: ["无法创建下载目录，请检查可用磁盘空间和写入权限。", "Could not create the download folder. Check free disk space and write permissions."],
};

// Run in a Dora coroutine so extraction can yield. Publish only a fully extracted template.
function installTemplate(prepared: PreparedUpdate, target: Template, folder: string, apk: string, report: Progress): Result {
	const zh = App.locale.startsWith("zh");
	const stage = `${folder}.stage-${os.time()}-${App.rand}`;
	const cacheError = zh ? "无法写入导出模板缓存，请检查可用磁盘空间和写入权限。" : "Could not write the export template cache. Check free disk space and write permissions.";
	try {
		const parent = Path.getPath(folder);
		if (!Content.mkdir(parent) && !Content.isdir(parent)) return {message: cacheError};
		report({progress: 0.95, message: "Extracting export template", source: prepared.source});
		if (!Content.unzipAsync(prepared.file, stage, undefined, 2 * 1024 * 1024 * 1024, 30000)) {
			return {message: zh ? "无法解压导出模板，请检查可用磁盘空间。" : "Could not extract the export template. Check available disk space."};
		}
		if (!usable(stage, target, apk)) {
			return {message: zh ? "解压后的模板缺少有效的运行文件。" : "The extracted template is missing required runtime files."};
		}
		if (usable(folder, target, apk)) return {folder};
		if (Content.exist(folder) && !Content.remove(folder)) return {message: cacheError};
		if (!Content.move(stage, folder)) {
			// Content.move can fall back to copying before reporting failure.
			if (Content.exist(folder)) Content.remove(folder);
			return {message: cacheError};
		}
		return {folder};
	} finally {
		if (Content.exist(stage)) Content.remove(stage);
		Content.remove(prepared.cleanupPath);
	}
}

async function download(target: Template, version: string, revision: number, folder: string, apk: string, source: UpdateSource | undefined, report: Progress): Promise<Result> {
	const zh = App.locale.startsWith("zh");
	let failure: string | undefined;
	const prepared = await preparePinnedUpdatePackage(version, revision, target, {
		onProgress: state => report(state),
		onFailure: (provider, reason) => { failure = `${provider} · ${failureMessages[reason][zh ? 0 : 1]}`; },
	}, source);
	if (!prepared) return {message: failure ?? (zh
		? `无法下载与 Dora ${App.version} 匹配的 ${target} 模板`
		: `Could not download the ${target} template matching Dora ${App.version}`)};
	return new Promise<Result>((resolve, reject) => thread(() => {
		try {
			resolve(installTemplate(prepared, target, folder, apk, report));
		} catch (err) {
			reject(err);
		}
	}));
}

export function cachedExportTemplate(target: Template) {
	const folder = Path(Content.appPath, ".cache", "export-templates", App.version, target);
	const [version] = string.match(App.version, "^(%d+%.%d+%.%d+)%.%d+$");
	return version !== undefined && usable(folder, target, `dora-ssr-v${version}-android.apk`) ? folder : undefined;
}

export function resolveExportTemplate(target: Template, done: (this: void, result: Result) => void, source?: UpdateSource, onProgress?: Progress) {
	const [version, revision] = string.match(App.version, "^(%d+%.%d+%.%d+)%.(%d+)$");
	if (version === undefined || revision === undefined) {
		done({message: "Could not determine the Dora engine version"});
		return;
	}
	const folder = Path(Content.appPath, ".cache", "export-templates", App.version, target);
	const tag = `v${version}`;
	const apk = `dora-ssr-${tag}-android.apk`;
	if (usable(folder, target, apk)) {
		done({folder});
		return;
	}
	let operation = pending[target];
	if (operation && source !== undefined && operation.source !== source) {
		done({message: App.locale.startsWith("zh") ? "该模板正在通过其他下载源获取，请稍后重试" : "This template is downloading from another source. Try again shortly."});
		return;
	}
	if (!operation) {
		const state: Download = {source, listeners: [], task: undefined!};
		if (onProgress) state.listeners.push(onProgress);
		state.task = download(target, tag, tonumber(revision)!, folder, apk, source, progress => {
			state.progress = progress;
			for (let i = state.listeners.length - 1; i >= 0; i--) {
				const [ok] = pcall(state.listeners[i], progress);
				if (!ok) state.listeners.splice(i, 1);
			}
		});
		operation = pending[target] = state;
	} else if (onProgress) {
		operation.listeners.push(onProgress);
		if (operation.progress) pcall(onProgress, operation.progress);
	}
	operation.task.then(result => {
		if (pending[target] === operation) pending[target] = undefined;
		done(result);
	}, error => {
		if (pending[target] === operation) pending[target] = undefined;
		done({message: tostring(error)});
	});
}
