/* Copyright (c) 2017-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

import type { SourceFile } from "typescript";

export type TranspileTSVirtualFile = {
	file: string;
	content: string;
	moduleName?: string;
	sourcePath?: string;
};

export type TypeScriptSnapshot = {
	projectRoot: string;
	projectScriptRoot?: string;
	assetPath: string;
	defaultLibFileName: string;
	files: TranspileTSVirtualFile[];
};

export type SnapshotPayload = Omit<TypeScriptSnapshot, "files"> & {
	snapshotId?: string;
	files?: TranspileTSVirtualFile[];
	packedFiles?: {
		baseId?: string;
		contents: string[] | Record<string, never>;
		entries: (Omit<TranspileTSVirtualFile, "content"> & { index?: number; unchanged?: boolean })[];
	};
};

export type CachedSnapshot = { id: string; snapshot: TypeScriptSnapshot };

// A new HTTP snapshot always has a new files array, even for a delta.
// Neither keeping the last wire snapshot nor a slow GC cycle should pin ASTs.
const batchDeclarations = new WeakMap<TranspileTSVirtualFile[], Map<string, WeakRef<SourceFile>>>();
export function declarationsForBatch(files: TranspileTSVirtualFile[] | undefined) {
	if (!files || typeof WeakRef === "undefined") return undefined;
	let entries = batchDeclarations.get(files);
	if (!entries) {
		entries = new Map();
		batchDeclarations.set(files, entries);
	}
	return entries;
}

// Keep the base captured when the request started. A concurrent editor save
// or compiler job can replace the shared cache before this response arrives.
export function unpackSnapshot(data: SnapshotPayload, cached: CachedSnapshot | undefined): TypeScriptSnapshot {
	const { projectRoot, projectScriptRoot, assetPath, defaultLibFileName, packedFiles } = data;
	let files = data.files;
	if (packedFiles) {
		const { baseId, contents, entries } = packedFiles;
		if (baseId !== undefined && (!cached || cached.id !== baseId || cached.snapshot.projectRoot !== projectRoot)) {
			throw new Error("Invalid TypeScript snapshot base");
		}
		const previous = baseId && cached
			? new Map(cached.snapshot.files.map(entry => [entry.file, entry.content])) : undefined;
		files = entries.map(({ index, unchanged, ...entry }) => {
			const content = unchanged ? previous?.get(entry.file)
				: index !== undefined && Array.isArray(contents) ? contents[index - 1] : undefined;
			if (typeof content !== "string") throw new Error("Invalid TypeScript snapshot content index");
			return { ...entry, content };
		});
	}
	if (!Array.isArray(files)) throw new Error("Missing TypeScript snapshot files");
	return { projectRoot, projectScriptRoot, assetPath, defaultLibFileName, files };
}
