// @preview-file off
import { Content, Director, GodotNode, Path, json } from "Dora";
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
	return Director.findProjectEntry(root, true, true)?.file;
}

export interface ImportedProject {root: string; entry: string; existing: boolean;}
export interface ImportOperation {
	canceled: boolean;
	phase: "clone" | "verify" | "godot";
	status?: GitOperationStatus;
	assetProgress?: string;
	retrying?: boolean;
}

// Only the checkout continuation can remove its temporary directory, after Git
// acknowledges cancellation. Scene cleanup must only mark the operation canceled.
async function checkoutRepository(repository: Repository, operation: ImportOperation): Promise<ImportedProject> {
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
		if (!entry) throw new Error("The local project has no supported project entry.");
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
		if (!entry) throw new Error("The repository has no supported project entry.");
		if (!Content.save(Path(temporary, ".git", "dora-import-repository"), url)) throw new Error("Could not record the repository.");
		// Both paths are siblings on the workspace filesystem. Never merge into an
		// existing destination, including one created while the clone was running.
		if (Content.exist(root) || !Content.move(temporary, root)) throw new Error("Could not move the project into the workspace.");
		return {root, entry: entry === temporary ? root : Path(root, Path.getRelative(entry, temporary)), existing: false};
	} finally {
		if (Content.exist(temporary)) Content.remove(temporary);
	}
}

export async function importRepository(repository: Repository, operation: ImportOperation): Promise<ImportedProject> {
	const project = await checkoutRepository(repository, operation);
	if (operation.canceled) throw new Error("Canceled");
	// A Dora init (including Script/init.lua) can wrap a Godot project. Use
	// the chosen entry's root, never a sibling project or the temporary clone.
	const entry = Director.findProjectEntry(project.entry, false, true);
	if (!entry) return project;
	if (entry.kind === "godot") {
		if (Path.getFilename(entry.file) !== "project.godot") return project; // Packaged PCK.
	} else if (entry.kind !== "dora" || !Content.exist(Path(entry.root, "project.godot"))) {
		return project;
	}
	operation.phase = "godot";
	await new Promise<void>((resolve, reject) => {
		GodotNode.importProjectAsync(entry.root, (available, text) => {
			if (operation.canceled) return reject(new Error("Canceled"));
			if (!available) return reject(new Error(text));
			const [report, error] = json.decode(text);
			if (!report || Array.isArray(report)) return reject(new Error(error ?? "Invalid Godot import response."));
			if (report.success !== true) return reject(new Error(report.message ?? "Godot asset import failed."));
			resolve();
		}, (completed, total) => {
			if (!operation.canceled && total > 0) operation.assetProgress = `${completed} / ${total}`;
		});
	});
	return project;
}
