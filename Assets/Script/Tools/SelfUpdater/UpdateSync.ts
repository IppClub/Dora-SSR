// @preview-file off
import { App, Content, HttpClient, json, Path, sleep, thread, wait } from "Dora";
import { gitHeadFromStatus, quoteGitArgument, runGit, type GitOperationStatus } from "Script/Tools/ResourceDownloader/Git";
import {
	loadUpdateManifest,
	updatePlatformsForVersion,
	updatePackageFilename,
	type UpdateManifest,
	type UpdatePackage,
	type UpdatePlatform,
} from "Script/Tools/SelfUpdater/Manifest";

const ATOMGIT_RELEASES_REMOTE = "https://gitcode.com/ippclub/Dora-Releases.git";

export type UpdateSource = "AtomGit" | "GitHub";

interface UpdateState {
	schemaVersion: 1;
	commit: string;
	source: string;
	signer: string;
	verifiedAt: string;
	checkedAt: number;
}

export interface AtomGitUpdateSnapshot {
	source: "AtomGit";
	manifest: UpdateManifest;
	commit: string;
	remote: string;
	signer: string;
	verifiedAt: string;
}

export interface GitHubUpdatePackage {
	file: string;
	size: number;
	sha256: string;
	github: string;
}

export interface GitHubUpdateSnapshot {
	source: "GitHub";
	version: string;
	publishedAt: string;
	packages: Partial<Record<UpdatePlatform, GitHubUpdatePackage>>;
}

export type UpdateSnapshot = AtomGitUpdateSnapshot | GitHubUpdateSnapshot;

export interface UpdateProgress {
	progress: number;
	message: string;
	source?: UpdateSource;
}

export interface UpdateSyncResult {
	success: boolean;
	snapshot?: UpdateSnapshot;
	message?: string;
	usedCache?: boolean;
}

export type UpdatePackageFailure = "metadataDownload" | "transfer" | "timeout" | "signature" | "revision" | "integrity" | "storage";

export interface UpdateOperationOptions {
	onFailure?: (source: UpdateSource, reason: UpdatePackageFailure) => void;
	onProgress?: (status: UpdateProgress) => void;
	isCanceled?: () => boolean;
}

export interface PreparedUpdate {
	source: UpdateSource;
	file: string;
	cleanupPath: string;
}

const cacheRoot = () => Path(Content.appPath, ".cache", "self-updater");
const repoPath = () => Path(cacheRoot(), "repo");
const statePath = () => Path(cacheRoot(), "state.json");

const emit = (
	options: UpdateOperationOptions,
	progress: number,
	message: string,
	source?: UpdateSource,
) => {
	if (options.onProgress) options.onProgress({ progress, message, source });
};

const localeIsChinese = (locale: string) => string.match(locale, "^zh")[0] !== undefined;

export const updateSourcesForLocale = (locale: string): UpdateSource[] => localeIsChinese(locale)
	? ["AtomGit", "GitHub"]
	: ["GitHub", "AtomGit"];

const readState = (): UpdateState | undefined => {
	if (!Content.exist(statePath())) return undefined;
	const [decoded, err] = json.decode(Content.load(statePath()));
	if (err !== undefined || typeof decoded !== "object" || decoded === undefined) return undefined;
	const state = decoded as Partial<UpdateState>;
	if (state.schemaVersion !== 1
		|| typeof state.commit !== "string"
		|| typeof state.source !== "string"
		|| typeof state.signer !== "string"
		|| typeof state.verifiedAt !== "string"
		|| typeof state.checkedAt !== "number") {
		return undefined;
	}
	return state as UpdateState;
};

const writeState = (state: UpdateState) => {
	const [text] = json.encode(state);
	return text !== undefined && Content.save(statePath(), text);
};

const snapshotFrom = (path: string, state: UpdateState): UpdateSyncResult => {
	const result = loadUpdateManifest(path);
	if (!result.manifest) return { success: false, message: result.message ?? "invalid update manifest" };
	return {
		success: true,
		snapshot: {
			source: "AtomGit",
			manifest: result.manifest,
			commit: state.commit,
			remote: state.source,
			signer: state.signer,
			verifiedAt: state.verifiedAt,
		},
	};
};

export const loadCachedUpdateManifest = (): UpdateSyncResult => {
	const state = readState();
	if (!state || !Content.isdir(repoPath())) {
		return { success: false, message: "no verified update metadata cache is available" };
	}
	const result = snapshotFrom(repoPath(), state);
	if (result.success) result.usedCache = true;
	return result;
};

export const syncUpdateManifest = async (
	options: UpdateOperationOptions = {},
): Promise<UpdateSyncResult> => {
	const existingState = readState();
	const cached = loadCachedUpdateManifest();
	const root = cacheRoot();
	if (!Content.mkdir(root) && !Content.isdir(root)) {
		return cached.success ? cached : { success: false, message: "failed to create update metadata cache" };
	}
	const candidateName = "candidate";
	const candidatePath = Path(root, candidateName);
	let lastMessage = "AtomGit update metadata is unavailable";
	for (const remote of [{ source: "AtomGit" as UpdateSource, url: ATOMGIT_RELEASES_REMOTE }]) {
		if (options.isCanceled && options.isCanceled()) {
			return { success: false, message: "update check canceled" };
		}
		if (Content.exist(candidatePath)) Content.remove(candidatePath);
		emit(options, 0.02, "Connecting to update metadata", remote.source);
		const clone = await runGit(
			root,
			`clone ${quoteGitArgument(remote.url)} ${quoteGitArgument(candidateName)} --branch main`,
			{
				timeout: 180,
				isCanceled: options.isCanceled,
				onStatus: (status: GitOperationStatus) => emit(
					options,
					math.max(0.03, math.min(0.65, status.progress * 0.65)),
					status.message ?? "Receiving update metadata",
					remote.source,
				),
			},
		);
		if (!clone.success) {
			Content.remove(candidatePath);
			lastMessage = clone.message ?? "failed to clone update metadata";
			continue;
		}
		const commit = gitHeadFromStatus(clone.status);
		if (!commit) {
			Content.remove(candidatePath);
			lastMessage = "update metadata clone did not return a commit";
			continue;
		}
		emit(options, 0.7, "Verifying update signature and history", remote.source);
		let command = `verify-update ${quoteGitArgument(commit)}`;
		if (existingState) command += ` ${quoteGitArgument(existingState.commit)}`;
		const verified = await runGit(candidatePath, command, {
			timeout: 60,
			isCanceled: options.isCanceled,
		});
		if (!verified.success) {
			Content.remove(candidatePath);
			lastMessage = verified.message ?? "update metadata signature verification failed";
			continue;
		}
		const signer = verified.status?.data?.signer;
		if (typeof signer !== "string" || signer === "") {
			Content.remove(candidatePath);
			lastMessage = "update metadata verification did not return a signer";
			continue;
		}
		emit(options, 0.8, "Validating update manifest", remote.source);
		const state: UpdateState = {
			schemaVersion: 1,
			commit,
			source: remote.url,
			signer,
			verifiedAt: os.date("!%Y-%m-%dT%H:%M:%SZ"),
			checkedAt: os.time(),
		};
		const candidate = snapshotFrom(candidatePath, state);
		if (!candidate.success) {
			Content.remove(candidatePath);
			lastMessage = candidate.message ?? "update manifest validation failed";
			continue;
		}
		const backupPath = Path(root, "repo-backup");
		if (Content.exist(backupPath)) Content.remove(backupPath);
		if (Content.exist(repoPath()) && !Content.move(repoPath(), backupPath)) {
			Content.remove(candidatePath);
			lastMessage = "failed to prepare update metadata replacement";
			continue;
		}
		if (!Content.move(candidatePath, repoPath())) {
			if (Content.exist(backupPath)) Content.move(backupPath, repoPath());
			lastMessage = "failed to activate verified update metadata";
			continue;
		}
		if (!writeState(state)) {
			Content.remove(repoPath());
			if (Content.exist(backupPath)) Content.move(backupPath, repoPath());
			lastMessage = "failed to save update metadata state";
			continue;
		}
		if (Content.exist(backupPath)) Content.remove(backupPath);
		emit(options, 1, "Update metadata is ready", remote.source);
		return snapshotFrom(repoPath(), state);
	}
	if (cached.success) {
		cached.usedCache = true;
		cached.message = lastMessage;
		return cached;
	}
	return { success: false, message: lastMessage };
};

interface GitHubReleaseAsset {
	name: string;
	size: number;
	digest: string;
	browser_download_url: string;
}

interface GitHubReleaseInfo {
	tag_name: string;
	published_at: string;
	assets: GitHubReleaseAsset[];
}

export const checkGitHubRelease = (
	options: UpdateOperationOptions = {},
): Promise<UpdateSyncResult> => new Promise(resolve => {
	thread(() => {
		if (options.isCanceled && options.isCanceled()) {
			resolve({ success: false, message: "update check canceled" });
			return;
		}
		emit(options, 0.05, "Checking GitHub Releases", "GitHub");
		const response = HttpClient.getAsync("https://api.github.com/repos/IppClub/Dora-SSR/releases/latest");
		if (!response) {
			resolve({ success: false, message: "GitHub Release API is unavailable" });
			return;
		}
		const [decoded, err] = json.decode(response);
		if (err !== undefined || typeof decoded !== "object" || decoded === undefined) {
			resolve({ success: false, message: "GitHub returned invalid release metadata" });
			return;
		}
		const release = decoded as Partial<GitHubReleaseInfo>;
		if (typeof release.tag_name !== "string"
			|| string.match(release.tag_name, "^v%d+%.%d+%.%d+$")[0] === undefined
			|| typeof release.published_at !== "string"
			|| !Array.isArray(release.assets)) {
			resolve({ success: false, message: "GitHub latest release metadata is incomplete" });
			return;
		}
		const packages: Partial<Record<UpdatePlatform, GitHubUpdatePackage>> = {};
		for (const platform of releasePlatforms(release.tag_name, release.assets)) {
			const file = updatePackageFilename(release.tag_name, platform);
			let matched: GitHubReleaseAsset | undefined;
			for (const value of release.assets) {
				if (value.name === file) {
					matched = value;
					break;
				}
			}
			const github = `https://github.com/IppClub/Dora-SSR/releases/download/${release.tag_name}/${file}`;
			if (!matched
				|| typeof matched.size !== "number"
				|| matched.size < 1
				|| typeof matched.digest !== "string"
				|| matched.digest.length !== 71
				|| string.find(matched.digest, "sha256:", 1, true)[0] !== 1
				|| string.match(string.sub(matched.digest, 8), "^[0-9a-f]+$")[0] === undefined
				|| matched.browser_download_url !== github) {
				resolve({ success: false, message: `GitHub asset metadata is invalid: ${file}` });
				return;
			}
			packages[platform] = {
				file,
				size: matched.size,
				sha256: string.sub(matched.digest, 8),
				github,
			};
		}
		emit(options, 1, "GitHub release metadata is ready", "GitHub");
		resolve({
			success: true,
			snapshot: {
				source: "GitHub",
				version: release.tag_name,
				publishedAt: release.published_at,
				packages,
			},
		});
	});
});

const verifyPackage = async (
	root: string,
	item: Pick<GitHubUpdatePackage, "file" | "size" | "sha256">,
	options: UpdateOperationOptions,
) => runGit(
	root,
	`verify-update-package ${quoteGitArgument(item.file)} ${quoteGitArgument(item.sha256)} ${item.size}`,
	{ timeout: 300, isCanceled: options.isCanceled },
);

const downloadRequestTimeout = 300;
const downloadIdleTimeout = 60;

function discardDownload(path: string) {
	if (!Content.exist(path) || Content.remove(path)) return;
	// Windows can keep the partial file open while a canceled worker unwinds.
	// Let the export finish immediately; retry this operation's directory only.
	thread(() => {
		const deadline = App.runningTime + downloadRequestTimeout + 1;
		let delay = 1;
		do {
			sleep(delay);
			if (!Content.exist(path) || Content.remove(path)) return;
			delay = math.min(delay * 2, 10);
		} while (App.runningTime < deadline);
	});
}

const packageFailure = (options: UpdateOperationOptions, source: UpdateSource, reason: UpdatePackageFailure): undefined => {
	options.onFailure?.(source, reason);
	return undefined;
};

// Only these clone stages wait for the network. Queueing, local LFS hydration
// and the separate signature and checksum jobs have no byte-idle deadline.
function gitTransferStage(status: GitOperationStatus): string | undefined {
	if (status.state !== "running") return undefined;
	const message = (status.message ?? "").toLowerCase();
	if (message === "running git clone" || message === "starting clone") return "connecting";
	if (message === "downloading lfs objects") return "lfs-batch";
	if (message.startsWith("downloading lfs objects ")) return "lfs-download";
	const [sideband] = string.gsub(message, "^remote:%s*", "");
	const [stage] = string.match(sideband, "^(%a+) objects");
	if (stage === "enumerating" || stage === "counting" || stage === "compressing" || stage === "receiving") return stage;
	if (sideband.startsWith("total ")) return "pack";
	return undefined;
}

const prepareFromAtomGit = async (
	ref: string,
	resolvePackage: (path: string, commit: string) => Pick<UpdatePackage, "file" | "size" | "sha256"> | undefined,
	options: UpdateOperationOptions,
	githubVersion?: string,
): Promise<PreparedUpdate | undefined> => {
	const root = Path(Content.writablePath, ".download");
	const candidateName = `dora-update-${os.time()}-${App.rand}-atomgit`;
	const candidatePath = Path(root, candidateName);
	let keepPackage = false;
	try {
		emit(options, 0.02, githubVersion ? "Checking signed template metadata" : "Connecting to AtomGit LFS", githubVersion ? "GitHub" : "AtomGit");
		let stage: string | undefined;
		let lastProgress = 0;
		let lastBytes = 0;
		let lastActivity = App.runningTime;
		let timedOut = false;
		const clone = await runGit(
			root,
			`clone ${quoteGitArgument(ATOMGIT_RELEASES_REMOTE)} ${quoteGitArgument(candidateName)} --branch ${quoteGitArgument(ref)} --depth 1${githubVersion ? " --no-lfs" : ""}`,
			{
				timeout: 1800,
				isCanceled: () => {
					if (options.isCanceled?.()) return true;
					if (stage !== undefined) {
						const idleLimit = stage === "connecting" ? 90 : 120;
						timedOut = App.runningTime - lastActivity >= idleLimit;
					}
					return timedOut;
				},
				onStatus: (status: GitOperationStatus) => {
					const nextStage = gitTransferStage(status);
					const bytes = status.transferredBytes ?? 0;
					const message = status.message ?? "";
					const [percent] = string.match(message, "(%d+)%%");
					const [lfsCount] = string.match(message, "^downloading LFS objects (%d+)/");
					const progress = tonumber(percent ?? lfsCount) ?? 0;
					if (nextStage !== stage || bytes > lastBytes || progress > lastProgress) lastActivity = App.runningTime;
					lastBytes = nextStage === stage ? math.max(bytes, lastBytes) : bytes;
					lastProgress = nextStage === stage ? math.max(progress, lastProgress) : progress;
					stage = nextStage;
					if (!githubVersion) emit(options, math.max(0.03, math.min(0.85, status.progress * 0.85)),
						status.message ?? "Downloading update from AtomGit LFS", "AtomGit");
				},
			},
		);
		if (timedOut) return packageFailure(options, "AtomGit", "timeout");
		if (!clone.success) {
			if (clone.message?.includes("failed integrity check")) return packageFailure(options, "AtomGit", "integrity");
			return packageFailure(options, "AtomGit", githubVersion ? "metadataDownload" : "transfer");
		}
		const commit = gitHeadFromStatus(clone.status);
		if (!commit) return packageFailure(options, "AtomGit", "revision");
		const signature = await runGit(candidatePath, `verify-update ${quoteGitArgument(commit)}`, {
			timeout: 60,
			isCanceled: options.isCanceled,
		});
		if (!signature.success) return packageFailure(options, "AtomGit", "signature");
		const item = resolvePackage(candidatePath, commit);
		if (!item) return packageFailure(options, "AtomGit", "revision");
		if (githubVersion) {
			return prepareFromGitHub({
				...item,
				github: `https://github.com/IppClub/Dora-SSR/releases/download/${githubVersion}/${item.file}`,
			}, options);
		}
		emit(options, 0.9, "Verifying update package", "AtomGit");
		const verified = await verifyPackage(candidatePath, item, options);
		if (!verified.success) return packageFailure(options, "AtomGit", "integrity");
		keepPackage = true;
		return {source: "AtomGit", file: Path(candidatePath, item.file), cleanupPath: candidatePath};
	} finally {
		if (!keepPackage) discardDownload(candidatePath);
	}
};

// The transport queues callbacks on the logic thread. Read their final state on a
// later frame so late progress cannot undo an interruption or race file closure.
const downloadReleaseFile = (url: string, target: string, options: UpdateOperationOptions): UpdatePackageFailure | undefined => {
	let interrupted = false;
	let receivedAll = false;
	let bytes = 0;
	let total = 0;
	let lastByteAt = App.runningTime;
	const handle = HttpClient.download(url, target, downloadRequestTimeout, (failed, current, expected) => {
		if (failed) interrupted = true;
		if (interrupted) return true;
		if (current > bytes) {
			bytes = current;
			lastByteAt = App.runningTime;
		}
		total = expected;
		if (current === expected && current > 0) receivedAll = true;
		return false;
	});
	if (handle === 0) return "transfer";
	let inactive = false;
	let reportedBytes = 0;
	let failure: UpdatePackageFailure | undefined;
	wait(() => {
		if (interrupted) return true;
		const canceled = options.isCanceled?.();
		if (canceled || App.runningTime - lastByteAt >= downloadIdleTimeout) {
			failure = canceled ? "transfer" : "timeout";
			interrupted = true;
			HttpClient.cancel(handle);
			return true;
		}
		if (bytes > reportedBytes) {
			reportedBytes = bytes;
			emit(options, total > 0 ? math.max(0.03, math.min(0.85, bytes / total * 0.85)) : 0.03,
				"Downloading update from GitHub Releases", "GitHub");
		}
		if (HttpClient.isRequestActive(handle)) return false;
		if (inactive) return true;
		inactive = true; // Allow the already queued terminal callback to reach the logic thread.
		return false;
	});
	return interrupted || !receivedAll ? failure ?? "transfer" : undefined;
};

const prepareFromGitHub = async (
	item: GitHubUpdatePackage,
	options: UpdateOperationOptions,
): Promise<PreparedUpdate | undefined> => {
	const candidatePath = Path(Content.writablePath, ".download", `dora-update-${os.time()}-${App.rand}-github`);
	if (!Content.mkdir(candidatePath)) return packageFailure(options, "GitHub", "storage");
	let keepPackage = false;
	try {
		const target = Path(candidatePath, item.file);
		emit(options, 0.02, "Connecting to GitHub Releases", "GitHub");
		const failure = await new Promise<UpdatePackageFailure | undefined>((resolve, reject) => thread(() => {
			try {
				resolve(downloadReleaseFile(item.github, target, options));
			} catch (err) {
				reject(err);
			}
		}));
		if (failure) return packageFailure(options, "GitHub", failure);
		emit(options, 0.9, "Verifying update package", "GitHub");
		const verified = await verifyPackage(candidatePath, item, options);
		if (!verified.success) return packageFailure(options, "GitHub", "integrity");
		keepPackage = true;
		return {source: "GitHub", file: target, cleanupPath: candidatePath};
	} finally {
		if (!keepPackage) discardDownload(candidatePath);
	}
};

export const prepareUpdatePackage = async (
	snapshot: UpdateSnapshot,
	platform: UpdatePlatform,
	options: UpdateOperationOptions = {},
): Promise<PreparedUpdate | undefined> => {
	Content.mkdir(Path(Content.writablePath, ".download"));
	if (options.isCanceled && options.isCanceled()) return undefined;
	if (snapshot.source === "AtomGit") {
		const item = snapshot.manifest.packages[platform];
		if (!item) return undefined;
		return prepareFromAtomGit(item.ref, (_path, commit) => commit === item.commit ? item : undefined, options);
	}
	const item = snapshot.packages[platform];
	if (!item) return undefined;
	return prepareFromGitHub(item, options);
};

/** Resolve an exact build even when the stable channel has already advanced. */
export const preparePinnedUpdatePackage = async (
	version: string,
	revision: number,
	platform: UpdatePlatform,
	options: UpdateOperationOptions = {},
	source?: UpdateSource,
): Promise<PreparedUpdate | undefined> => {
	const root = Path(Content.writablePath, ".download");
	if (!Content.mkdir(root) && !Content.isdir(root)) return packageFailure(options, source ?? "AtomGit", "storage");
	const file = updatePackageFilename(version, platform);
	const cached = loadCachedUpdateManifest().snapshot;
	const item = cached?.source === "AtomGit" && cached.manifest.version === version && cached.manifest.revision === revision
		? cached.manifest.packages[platform] : undefined;
	const preferGitHub = item !== undefined && (source === "GitHub" || (source === undefined && !localeIsChinese(App.locale)));
	if (item && preferGitHub) {
		const prepared = await prepareFromGitHub(item, options);
		if (prepared || source === "GitHub") return prepared;
	}
	const ref = `refs/tags/${version}-${revision}-${platform}`;
	const prepared = await prepareFromAtomGit(ref, (path, commit) => {
		if (item && item.commit !== commit) return undefined;
		const metadata = Path(path, "package.json");
		const text = Content.exist(metadata) ? Content.read(metadata, 0, 4097) : undefined;
		if (!text || text.length > 4096) return undefined;
		const [data, error] = json.decode(text);
		if (error !== undefined || typeof data !== "object" || data === undefined) return undefined;
		const pkg = data as Partial<GitHubUpdatePackage> & {schemaVersion?: number; platform?: string; version?: string; revision?: number};
		if (pkg.schemaVersion !== 1 || pkg.platform !== platform || pkg.version !== version || pkg.revision !== revision
			|| pkg.file !== file || typeof pkg.size !== "number" || pkg.size < 1 || pkg.size > 2 * 1024 * 1024 * 1024
			|| math.floor(pkg.size) !== pkg.size || typeof pkg.sha256 !== "string" || pkg.sha256.length !== 64
			|| string.match(pkg.sha256, "^[0-9a-f]+$")[0] === undefined) return undefined;
		if (item && (item.sha256 !== pkg.sha256 || item.size !== pkg.size)) return undefined;
		return {file, size: pkg.size, sha256: pkg.sha256};
	}, options, source === "GitHub" ? version : undefined);
	return prepared ?? (source === undefined && item && !preferGitHub ? await prepareFromGitHub(item, options) : undefined);
};

// Revisions of the same version may ship different macOS architectures.
function releasePlatforms(version: string, assets: GitHubReleaseAsset[]) {
	const intelFile = updatePackageFilename(version, "macos-x86_64");
	return updatePlatformsForVersion(version, assets.some(asset => asset.name === intelFile));
}
