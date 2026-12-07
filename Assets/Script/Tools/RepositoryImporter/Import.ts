// @preview-file off
import { App, Content, Path } from "Dora";
import { runGit, quoteGitArgument, GitOperationStatus } from "Tools/ResourceDownloader/Git";

export function normalizeRepository(input: string): string | undefined {
	let [url] = string.gsub(input, "^%s*(.-)%s*$", "%1");
	[url] = string.gsub(url, "/$", "");
	const [host, owner, repo] = string.match(url, "^https://([%w%.%-]+)/([%w_.%-]+)/([%w_.%-]+)$");
	if (host === undefined || owner === undefined || repo === undefined || owner === "." || owner === ".." || repo === "." || repo === "..") return;
	if (host !== "github.com" && host !== "atomgit.com" && host !== "gitee.com" && host !== "gitcode.com") return;
	[url] = string.gsub(url, "%.git$", "");
	if (url.endsWith("/")) return;
	return url;
}

export function findEntry(root: string): string | undefined {
	const priority: Record<string, number> = {ts: 1, tsx: 2, yue: 3, tl: 4, lua: 5, xml: 6, wasm: 7};
	let best: string | undefined, bestDepth = math.huge, bestPriority = math.huge;
	for (const item of Content.getAllFiles(root)) {
		const [file] = string.gsub(item, "\\", "/");
		if (file.startsWith(".") || string.find(file, "/%.")[0] !== undefined || string.find(`/${file.toLowerCase()}`, "/node_modules/", 1, true)[0] !== undefined) continue;
		const [ext] = string.match(file.toLowerCase(), "init%.(%w+)$");
		if (ext === undefined || Path.getName(file).toLowerCase() !== "init" || priority[ext] === undefined) continue;
		const [, depth] = string.gsub(file, "/", "");
		if (depth < bestDepth || (depth === bestDepth && (priority[ext] < bestPriority || (priority[ext] === bestPriority && (best === undefined || file < best))))) {
			best = file; bestDepth = depth; bestPriority = priority[ext];
		}
	}
	return best === undefined ? undefined : Path(root, best);
}

export interface ImportedProject {root: string; entry: string; existing: boolean;}
export interface ImportOperation {
	canceled: boolean;
	phase: "clone" | "verify";
	status?: GitOperationStatus;
}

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

// The async continuation owns its temporary directory until Git acknowledges
// cancellation. Scene cleanup only marks this operation canceled; it must never
// remove a directory while the worker is still writing into it.
export async function importRepository(url: string, operation: ImportOperation): Promise<ImportedProject> {
	const repository = normalizeRepository(url);
	if (!repository) throw new Error("Use a public HTTPS repository on GitHub, AtomGit, Gitee or GitCode.");
	const [host, owner, repo] = string.match(repository, "^https://([^/]+)/([^/]+)/([^/]+)$");
	const name = `${owner}-${repo}-${host}`;
	let root = Path(Content.writablePath, name);
	// Reuse previous imports without renaming projects or losing local edits.
	const legacyRoot = Path(Content.writablePath, `${host}-${owner}-${repo}`);
	if (!Content.exist(root) && Content.load(Path(legacyRoot, ".git", "dora-import-repository")) === repository) root = legacyRoot;
	const marker = Path(root, ".git", "dora-import-repository");
	if (Content.exist(root)) {
		if (!Content.isdir(root) || Content.load(marker) !== repository) throw new Error("The destination already exists and belongs to another project.");
		const entry = findEntry(root);
		if (!entry) throw new Error("The local project has no init entry.");
		return {root, entry, existing: true};
	}
	let temporary: string;
	do { temporary = Path(Content.writablePath, `.import-${os.time()}-${math.random(1, 2147483647)}`); } while (Content.exist(temporary));
	try {
		operation.phase = "clone";
		let stage: string | undefined;
		let lastActivity = App.runningTime;
		let lastBytes = 0;
		let lastProgress = 0;
		let stalled = false;
		const clone = await runGit(Content.writablePath, `clone --depth 1 --no-lfs ${quoteGitArgument(repository)} ${quoteGitArgument(Path.getFilename(temporary))}`, {
			timeout: false,
			isCanceled: () => {
				if (operation.canceled) return true;
				if (stage === undefined) return false;
				const idleLimit = stage === "connecting" ? 90 : 120;
				stalled = App.runningTime - lastActivity >= idleLimit;
				return stalled;
			},
			onStatus: status => {
				operation.status = status;
				const nextStage = gitTransferStage(status);
				const bytes = status.transferredBytes ?? 0;
				// The backend's aggregate progress advances per message. Only a
				// counter reported by Git itself is evidence of remote progress.
				const [counter] = string.match(status.message ?? "", "(%d+)%%");
				const progress = tonumber(counter) ?? 0;
				if (nextStage !== stage || bytes > lastBytes || progress > lastProgress) lastActivity = App.runningTime;
				lastBytes = nextStage === stage ? math.max(bytes, lastBytes) : bytes;
				lastProgress = nextStage === stage ? math.max(progress, lastProgress) : progress;
				stage = nextStage;
			},
		});
		if (operation.canceled) throw new Error("Canceled");
		if (stalled) throw new Error("Git download stalled");
		if (!clone.success) throw new Error(clone.message ?? "Clone failed");
		operation.phase = "verify";
		operation.status = undefined;
		const verified = await runGit(temporary, "verify-resource", {isCanceled: () => operation.canceled});
		if (operation.canceled) throw new Error("Canceled");
		if (!verified.success) throw new Error(verified.message ?? "Project verification failed");
		const entry = findEntry(temporary);
		if (!entry) throw new Error("The repository has no Dora init entry.");
		if (!Content.save(Path(temporary, ".git", "dora-import-repository"), repository)) throw new Error("Could not record the repository.");
		// Both paths are siblings on the workspace filesystem. Never merge into an
		// existing destination, including one created while the clone was running.
		if (Content.exist(root) || !Content.move(temporary, root)) throw new Error("Could not move the project into the workspace.");
		return {root, entry: Path(root, Path.getRelative(entry, temporary)), existing: false};
	} finally {
		if (Content.exist(temporary)) Content.remove(temporary);
	}
}
