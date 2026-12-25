import { FolderUploadQueue } from "./FolderUploadQueue";
import * as Service from "./Service";
import { uploadFile, type UploadProgress } from "./UploadFile";

export function uploadRelativeFile(path: string, name: string, source: File, signal: AbortSignal, progress: UploadProgress) {
	const url = Service.addr('/upload?path=' + encodeURIComponent(path) + '&name=' + encodeURIComponent(name));
	return uploadFile(url, new File([source], name), signal, progress);
}

type Item = { name: string; file?: File };

// Capture all handles synchronously while the drop event still grants access.
export async function readDrop(data: DataTransfer) {
	const items: Item[] = [];
	const names = new Set<string>();
	function add(name: string, file?: File) {
		if (name.split("/").some(part => !part || part === "." || part === ".." || /[\\:\0]/.test(part))
			|| names.has(name)) throw new Error(name);
		names.add(name);
		if (file?.name !== ".DS_Store") items.push({ name, file });
	}
	async function visit(entry: FileSystemEntry, prefix: string) {
		const name = prefix + entry.name;
		if (entry.isFile) {
			add(name, await new Promise<File>((resolve, reject) => (entry as FileSystemFileEntry).file(resolve, reject)));
			return;
		}
		add(name);
		const reader = (entry as FileSystemDirectoryEntry).createReader();
		for (;;) {
			const batch = await new Promise<FileSystemEntry[]>((resolve, reject) => reader.readEntries(resolve, reject));
			if (!batch.length) break;
			for (const child of batch) await visit(child, name + "/");
		}
	}
	const handles = Array.from(data.items).filter(i => i.kind === "file").map(i => i.webkitGetAsEntry?.() ?? i.getAsFile());
	if (!handles.length) handles.push(...Array.from(data.files));
	for (const handle of handles) {
		if (!handle) throw new Error("Unreadable file");
		if ("isDirectory" in handle) await visit(handle, "");
		else add(handle.webkitRelativePath || handle.name, handle);
	}
	return items;
}

export async function importDrop(items: Item[], dir: string, options: {
	key: (name: string) => string;
	isOpen: (key: string) => boolean;
	confirm: (names: string[]) => Promise<"overwrite" | "skip" | "cancel">;
	progress: (percent: number) => void;
}) {
	const conflicts = new Set<string>();
	const skipped = new Set<string>();
	const folders: string[] = [];
	const targets = new Set<string>();
	for (const { name } of items) {
		const key = options.key(name);
		if (targets.has(key)) throw new Error(name);
		targets.add(key);
	}
	for (let i = 0; i < items.length; i += 8) {
		const batch = items.slice(i, i + 8);
		const exists = await Promise.all(batch.map(item => Service.exist({ file: options.key(item.name) })));
		for (const [index, { name, file }] of batch.entries()) {
			if (!file) {
				if (!exists[index].success) folders.push(name);
				else if (!(await Service.assetChildren(options.key(name))).success) throw new Error(name);
			} else if (options.isOpen(options.key(name))) skipped.add(name);
			else if (exists[index].success) conflicts.add(name);
		}
	}
	if (conflicts.size) {
		const choice = await options.confirm([...conflicts]);
		if (choice === "cancel") return;
		if (choice === "skip") conflicts.forEach(name => skipped.add(name));
	}
	for (const name of folders) {
		if (!(await Service.newFile({ path: options.key(name), folder: true, content: "" })).success) throw new Error(name);
	}
	const files = items.filter(item => item.file && !skipped.has(item.name));
	const failed: string[] = [];
	let copied = 0;
	if (files.length) await new Promise<void>(resolve => {
		let remaining = files.length;
		let total = 0;
		function finish() {
			if (--remaining === 0) resolve();
		}
		const queue = new FolderUploadQueue<Item>({
			admit: () => true,
			async upload({ name, file }, signal) {
				if (options.isOpen(options.key(name))) skipped.add(name);
				else {
					let previous = 0;
					await uploadRelativeFile(dir, name, file!, signal, percent => {
						total += percent - previous;
						previous = percent;
						options.progress(Math.floor(total / files.length));
					});
					copied++;
				}
				finish();
			},
			error(item) { failed.push(item.name); finish(); },
		});
		files.forEach(file => queue.enqueue(file));
	});
	return { copied, skipped: skipped.size, failed };
}
