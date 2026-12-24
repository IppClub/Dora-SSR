import assert from "node:assert/strict";
import { join } from "node:path";
import ts from "typescript";
import { loadAgentTsModule } from "./load-agent-ts-module.mjs";

const { unpackSnapshot, declarationsForBatch } = await loadAgentTsModule(join(import.meta.dirname, "../src/CompilerSnapshot.ts"));
const project = { projectRoot: "/game", projectScriptRoot: "/game/Script", assetPath: "/assets", defaultLibFileName: "Dora.d.ts" };
const file = "/game/Script/main.ts";
const alias = "/game/Script/alias.ts";
const sourcePath = "/assets/Script/Lib/Dora.d.ts";
const raw = { ...project, files: [
	{ file, content: "文本" },
	{ file: alias, content: "文本", moduleName: "alias", sourcePath },
	{ file: "empty.ts", content: "" },
] };
const packed = (entries, contents, baseId) => ({ ...project, packedFiles: { baseId, entries, contents } });
const full = packed([
	{ file, index: 1 },
	{ file: alias, index: 1, moduleName: "alias", sourcePath },
	{ file: "empty.ts", index: 2 },
], ["文本", ""]);
const base = { id: "first", snapshot: unpackSnapshot(full) };
assert.deepEqual(base.snapshot, raw);
assert.deepEqual(unpackSnapshot(raw, base), raw);

const delta = packed([
	{ file, index: 1 },
	{ file: alias, unchanged: true, moduleName: "renamed", sourcePath },
], ["修改"], base.id);
const edited = unpackSnapshot(delta, base);
assert.deepEqual(edited.files, [
	{ file, content: "修改" },
	{ file: alias, content: "文本", moduleName: "renamed", sourcePath },
]);
// A concurrent save must still be able to decode a response based on the old snapshot.
assert.deepEqual(unpackSnapshot(packed([{ file, unchanged: true }], {}, base.id), base).files, [raw.files[0]]);
assert.deepEqual(base.snapshot, raw);
assert.throws(() => unpackSnapshot(delta), /base/);
assert.throws(() => unpackSnapshot(delta, { ...base, id: "later" }), /base/);
assert.throws(() => unpackSnapshot({ ...delta, projectRoot: "/other" }, base), /base/);
assert.throws(() => unpackSnapshot(packed([{ file: "missing", unchanged: true }], [], base.id), base), /content/);
assert.throws(() => unpackSnapshot(packed([{ file, index: 0 }], ["bad"])), /content/);
assert.throws(() => unpackSnapshot(packed([{ file, index: 2 }], ["bad"])), /content/);
assert.throws(() => unpackSnapshot(project), /files/);

const { createSnapshotProgram } = await loadAgentTsModule(join(import.meta.dirname, "../../../Studio/packages/compiler/src/index.ts"));
const declarations = declarationsForBatch(base.snapshot.files);
assert.equal(declarationsForBatch(undefined), undefined);
assert.equal(declarationsForBatch(base.snapshot.files), declarations);
assert.notEqual(declarationsForBatch(edited.files), declarations);
const lib = "/game/Dora.d.ts";
const compile = (entry, type, cache = declarations) => {
	const { program } = createSnapshotProgram(ts, {
		...project, defaultLibFileName: lib, rootNames: [entry], options: { strict: true },
		files: [
			{ file: lib, content: `declare const input: ${type};` },
			{ file: entry, content: "const result: number = input;" },
		],
	}, cache);
	return {
		types: program.getSourceFile(lib),
		source: program.getSourceFile(entry),
		codes: program.getSemanticDiagnostics().map(item => item.code),
	};
};
const first = compile(file, "number");
const second = compile(alias, "number");
assert.ok(first.types && first.source);
assert.deepEqual(second.codes, []);
assert.equal(first.types, second.types);
assert.notEqual(first.source, compile(file, "number").source);
assert.notEqual(first.types, compile(file, "number", declarationsForBatch(edited.files)).types);
const changed = compile(file, "string");
assert.notEqual(changed.types, first.types);
assert.deepEqual(changed.codes, [2322]);
declarations.set(lib, { deref: () => undefined }); // Simulate collection between jobs.
assert.deepEqual(compile(alias, "number").codes, []);
console.log("TypeScript compiler snapshot tests passed.");
