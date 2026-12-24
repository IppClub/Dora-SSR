// Exercise the actual Service handlers without starting a browser or an engine.
import assert from "node:assert/strict";
import { webcrypto } from "node:crypto";
import { EventEmitter } from "node:events";
import { readFile } from "node:fs/promises";
import vm from "node:vm";
import ts from "typescript";

async function compile(name) {
	const source = await readFile(new URL(`../src/${name}.ts`, import.meta.url), "utf8");
	return ts.transpileModule(source, {
		compilerOptions: { target: ts.ScriptTarget.ES2022, module: ts.ModuleKind.CommonJS },
	}).outputText;
}

const sockets = [], requests = [], jobs = [];
class Socket {
	readyState = 1;
	sent = [];
	constructor() { sockets.push(this); }
	close() { this.readyState = 3; this.onclose?.(); }
	send(data) { this.sent.push(data); }
	receive(data) { return this.onmessage({ data: JSON.stringify(data) }); }
	async responses() {
		const texts = await Promise.all(this.sent.map(item => item.text()));
		return texts.map(text => JSON.parse(text)).filter(item => item.name.startsWith("TranspileTS"));
	}
}

const decoder = {};
vm.runInNewContext(await compile("CompilerSnapshot"), { exports: decoder });
const modules = {
	"./utils/typedEmitter": { TypedEmitter: EventEmitter },
	"./LogBuffer": { LogBuffer: class {} },
	"./NativeIDERun": { isNativeIDE: () => false },
	"./AuthSignature": {},
	"./TranspileTS": {
		...decoder,
		warmupTypescriptTranspiler: async () => {},
		transpileTypescript: async (file, content) => new Promise(resolve => jobs.push({
			content, finish: () => resolve({ success: true, luaCode: content }),
		})),
	},
};
const service = {};
vm.runInNewContext(await compile("Service"), {
	exports: service, require: name => { assert(name in modules, name); return modules[name]; },
	window: { location: { hostname: "test", href: "http://test/", search: "" }, addEventListener() {}, setInterval() {} },
	document: { hasFocus: () => true }, process: { env: { NODE_ENV: "production" } },
	WebSocket: Socket, crypto: webcrypto, URL, URLSearchParams, Blob, AbortSignal, setTimeout, clearTimeout,
	fetch: (path, init) => new Promise(resolve => requests.push({
		path, data: JSON.parse(init.body), reply: body => resolve({ ok: true, json: async () => body }),
	})),
});

const tick = () => new Promise(resolve => setImmediate(resolve));
async function connect() {
	service.openWebSocket();
	await tick();
	const socket = sockets.at(-1);
	socket.onopen();
	return socket;
}

const file = "/game/main.ts";
const project = { success: true, projectRoot: "/game", assetPath: "/assets", defaultLibFileName: "Dora.d.ts" };
const full = (snapshotId, content) => ({ ...project, snapshotId, file, content, files: [{ file, content }] });
const task = { name: "TranspileTS", snapshotViaHttp: true, id: "one", snapshotId: "one", file };
let socket = await connect();
const initial = service.tsSnapshot(file);
requests.shift().reply(full("a", "original"));
await initial;

// A newer response can replace the cache before an earlier delta arrives.
const first = service.tsSnapshot(file), second = service.tsSnapshot(file);
assert.deepEqual(requests.map(request => request.data.previous), ["a", "a"]);
requests.pop().reply(full("b", "changed"));
await second;
requests.pop().reply({ ...project, snapshotId: "c", packedFiles: {
	baseId: "a", entries: [{ file, unchanged: true }], contents: [],
} });
assert.equal((await first).files[0].content, "original");

await socket.receive({ name: "TranspileTSProbe", id: "select", selectClient: true });
const probe = (await socket.responses()).at(-1);
assert.equal(probe.compilerClient, service.importIDEClientId);
assert.equal(probe.snapshotId, "c");
const directed = { ...task, name: "TranspileTSForClient", target: probe.compilerClient };
await socket.receive({ ...directed, target: "another-page" });
await socket.receive({ ...directed, target: undefined });
await socket.receive({ ...task, legacyOnly: true });
await tick();
assert.equal(requests.length, 0);
await socket.receive(directed);
await tick();
const late = requests.shift();
assert.equal(late.data.previous, "c");

// A new engine can reuse the same job ID. Ignore work started by the old socket.
socket = await connect();
late.reply(full("one", "stale"));
await tick();
assert.equal(jobs.length, 0);
await socket.receive(task);
await tick();
assert.equal(requests[0].data.previous, undefined);
requests.shift().reply(full("one", "fresh"));
await tick();
assert.equal(jobs[0].content, "fresh");
jobs.shift().finish();
await tick();
assert.equal((await socket.responses()).at(-1).luaCode, "fresh");
await socket.receive({ ...directed, id: "two" });
await tick();
assert.equal(requests.length, 0);
socket = await connect();
jobs.shift().finish();
await tick();
assert.equal((await socket.responses()).length, 0);
service.closeWebSocket();
console.log("Web IDE compiler selection, snapshot races and reconnect tests passed.");
