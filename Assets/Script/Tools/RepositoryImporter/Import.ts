// @preview-file off
import { Content, Path } from "Dora";
import { runGit, quoteGitArgument, GitOperationStatus } from "Tools/ResourceDownloader/Git";

interface Repository {url: string; host: string; owner: string; repo: string; commit?: string;}

export function parseRepository(input: string): Repository | undefined {
	let [url] = string.gsub(input, "^%s*(.-)%s*$", "%1");
	[url] = string.gsub(url, "/$", "");
	let commit: string | undefined;
	const [base, page] = string.match(url, "^(https://[^/]+/[^/]+/[^/]+)/(.+)$");
	if (base !== undefined && page !== undefined) {
		const [path] = string.gsub(page, "^%-/", "");
		const [view, hash] = string.match(path, "^(%a+)/(%x+)$");
		if ((view !== "commit" && view !== "tree") || hash === undefined || hash.length !== 40) return;
		url = base;
		commit = hash.toLowerCase();
	}
	[url] = string.gsub(url, "%.git$", "");
	const [host, owner, repo] = string.match(url, "^https://([%w%.%-]+)/([%w_.%-]+)/([%w_.%-]+)$");
	if (host === undefined || owner === undefined || repo === undefined || owner === "." || owner === ".." || repo === "." || repo === "..") return;
	if (host !== "github.com" && host !== "atomgit.com" && host !== "gitee.com" && host !== "gitcode.com") return;
	return {url, host, owner, repo, commit};
}

export function findEntry(root: string): string | undefined {
	const priority: Record<string, number> = {ts: 1, tsx: 2, yue: 3, tl: 4, lua: 5, xml: 6, wasm: 7};
	let best: string | undefined, bestDepth = math.huge, bestPriority = math.huge;
	let godotConfig: string | undefined;
	let godotDepth = math.huge, ambiguousGodot = false;
	for (const item of Content.getAllFiles(root)) {
		const [file] = string.gsub(item, "\\", "/");
		if (file.startsWith(".") || string.find(file, "/%.")[0] !== undefined || string.find(`/${file.toLowerCase()}`, "/node_modules/", 1, true)[0] !== undefined) continue;
		const [, depth] = string.gsub(file, "/", "");
		if (Path.getFilename(file) === "project.godot") {
			if (depth < godotDepth) {
				godotConfig = file;
				godotDepth = depth;
				ambiguousGodot = false;
			} else if (depth === godotDepth) {
				ambiguousGodot = true;
			}
			continue;
		}
		const [ext] = string.match(file.toLowerCase(), "init%.(%w+)$");
		if (ext === undefined || Path.getName(file).toLowerCase() !== "init" || priority[ext] === undefined) continue;
		if (depth < bestDepth || (depth === bestDepth && (priority[ext] < bestPriority || (priority[ext] === bestPriority && (best === undefined || file < best))))) {
			best = file; bestDepth = depth; bestPriority = priority[ext];
		}
	}
	const entry = best ?? godotConfig;
	if (entry === undefined) return;
	return best === undefined && ambiguousGodot ? root : Path(root, entry);
}

export interface ImportedProject {root: string; entry: string; existing: boolean;}
export interface ImportOperation {
	canceled: boolean;
	phase: "clone" | "verify";
	status?: GitOperationStatus;
	retrying?: boolean;
}

// The async continuation owns its temporary directory until Git acknowledges
// cancellation. Scene cleanup only marks this operation canceled; it must never
// remove a directory while the worker is still writing into it.
export async function importRepository(repository: Repository, operation: ImportOperation): Promise<ImportedProject> {
	const {url, host, owner, repo, commit} = repository;
	const name = `${owner}-${repo}-${host}` + (commit ? `-${commit}` : "");
	let root = Path(Content.writablePath, name);
	// Reuse previous imports without renaming projects or losing local edits.
	const legacyRoot = Path(Content.writablePath, `${host}-${owner}-${repo}`);
	const legacyMarker = Path(legacyRoot, ".git", "dora-import-repository");
	if (!commit && !Content.exist(root) && Content.exist(legacyMarker) && Content.load(legacyMarker) === url) root = legacyRoot;
	for (let copy = 1; Content.exist(root); copy++) {
		const marker = Path(root, ".git", "dora-import-repository");
		if (!Content.isdir(root) || Content.load(marker) !== url) throw new Error("The destination already exists and belongs to another project.");
		if (commit) {
			const options = {isCanceled: () => operation.canceled};
			const verified = await runGit(root, "verify-resource", options);
			const status = await runGit(root, "status", options);
			if (operation.canceled) throw new Error("Canceled");
			if (!verified.success || !status.success) throw new Error(verified.message ?? status.message ?? "Could not verify the local project.");
			if (verified.status?.data?.commit !== commit || status.status?.data?.clean !== true) {
				// Preserve edits and build products from earlier imports.
				root = Path(Content.writablePath, `${name}-${copy + 1}`);
				continue;
			}
		}
		const entry = findEntry(root);
		if (!entry) throw new Error("The local project has no Dora init entry or project.godot.");
		return {root, entry, existing: true};
	}
	let temporary: string;
	do { temporary = Path(Content.writablePath, `.import-${os.time()}-${math.random(1, 2147483647)}`); } while (Content.exist(temporary));
	try {
		operation.phase = "clone";
		const command = `clone --depth 1 --no-tags --read-timeout 5m ${commit ? "--revision " + commit + " " : ""}${quoteGitArgument(url)} ${quoteGitArgument(Path.getFilename(temporary))}`;
		const options = {
			// The clone must not hang forever on "waiting for git transfer
			// data" stalls; cap it at 30 minutes so the failure path (and the
			// retryable re-clone below) can run.
			timeout: 1800,
			isCanceled: () => operation.canceled,
			onStatus: (status: GitOperationStatus) => { operation.status = status; },
		} as const;
		let clone = await runGit(Content.writablePath, command, options);
		if (operation.canceled) throw new Error("Canceled");
		if (!clone.success && clone.status?.data?.retryable === true) {
			// Smart HTTP renegotiates the pack. Retry only after the worker
			// finishes and the partial checkout has been removed.
			if (Content.exist(temporary) && !Content.remove(temporary)) throw new Error("Could not clear the interrupted download.");
			operation.retrying = true;
			operation.status = undefined;
			clone = await runGit(Content.writablePath, command, options);
		}
		if (operation.canceled) throw new Error("Canceled");
		if (!clone.success) throw new Error(clone.message ?? "Clone failed");
		operation.phase = "verify";
		operation.status = undefined;
		const verified = await runGit(temporary, "verify-resource", {isCanceled: () => operation.canceled});
		if (operation.canceled) throw new Error("Canceled");
		if (!verified.success) throw new Error(verified.message ?? "Project verification failed");
		if (commit && verified.status?.data?.commit !== commit) throw new Error("The downloaded project does not match the requested commit.");
		const entry = findEntry(temporary);
		if (!entry) throw new Error("The repository has no Dora init entry or project.godot.");
		if (!Content.save(Path(temporary, ".git", "dora-import-repository"), url)) throw new Error("Could not record the repository.");
		// Both paths are siblings on the workspace filesystem. Never merge into an
		// existing destination, including one created while the clone was running.
		if (Content.exist(root) || !Content.move(temporary, root)) throw new Error("Could not move the project into the workspace.");
		return {root, entry: entry === temporary ? root : Path(root, Path.getRelative(entry, temporary)), existing: false};
	} finally {
		if (Content.exist(temporary)) Content.remove(temporary);
	}
}
