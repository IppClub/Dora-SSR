import {strict as assert} from "node:assert";
import {readFileSync} from "node:fs";
import {test} from "node:test";
import {runInNewContext} from "node:vm";

// Execute the actual inline player code without starting Emscripten.
function player(path) {
	const html = readFileSync(new URL(path, import.meta.url), "utf8");
	const elements = new Map();
	const listeners = {};
	const document = {
		baseURI: "https://localhost/game/",
		documentElement: {dataset: {doraState: "booting"}},
		getElementById(id) {
			if (!elements.has(id)) elements.set(id, {
				style: {}, addEventListener() {},
				setAttribute(key, value) { this[key] = value; },
				removeAttribute(key) { delete this[key]; }
			});
			return elements.get(id);
		}
	};
	const window = {
		document, URL, performance, console: {error() {}}, CustomEvent: class {},
		addEventListener(name, handler) { listeners[name] = handler; },
		dispatchEvent() {}
	};
	window.window = window;
	runInNewContext(html.match(/<script>([\s\S]*?)<\/script>/)[1].replace("@DORA_GODOT@", "false"), window);
	return {
		window, module: window.Module, listeners, root: document.documentElement.dataset,
		value: () => Number(document.getElementById("progress-bar")["aria-valuenow"]),
		label: () => document.getElementById("status-message").textContent
	};
}

for (const shell of ["./player-shell.html", "../../Tools/dora-dora/public/export-player/index.html"]) {
	test(shell + " combines interleaved decoded package and asset bytes", () => {
		const p = player(shell);
		// Emscripten supplies the uncompressed package size here. The HTTP header
		// in setStatus describes the Brotli payload, which is about half as large.
		assert.equal(p.module.getPreloadedPackage?.("dora-player-runtime.data", 2000), undefined);
		const data = n => p.module.setStatus("Downloading data... (" + n + "/1000)");
		data(1000);
		assert.equal(p.value(), 25);
		p.module.doraReportProgress(0, 100);
		const label = p.label();
		p.module.doraReportProgress(50, 100);
		assert.equal(p.value(), 49);
		data(1500);
		assert.equal(p.value(), 62);
		assert.equal(p.label(), label);
		p.module.doraReportProgress(100, 100);
		assert.equal(p.value(), 86);
		data(2000);
		assert.equal(p.value(), 98);
		p.module.onRuntimeInitialized();
		assert.equal(p.value(), 100);
		data(500);
		assert.equal(p.value(), 100);
	});
	test(shell + " handles reversed order and late callbacks", () => {
		const p = player(shell);
		p.module.doraReportProgress(75, 100);
		const before = p.value();
		p.module.setStatus("Downloading data...");
		assert.equal(p.value(), before);
		p.module.setStatus("Downloading data... (8/16)");
		assert.ok(p.value() > before && p.value() < 100);
		p.module.onAbort("download failed");
		p.module.doraReportProgress(100, 100);
		p.module.onRuntimeInitialized();
		assert.equal(p.root.doraState, "faulted");
		assert.equal(p.label(), "download failed");
	});
	test(shell + " only treats this package's download failure as fatal", () => {
		const p = player(shell);
		p.module.getPreloadedPackage("dora-player-runtime.data", 2000);
		const reject = message => p.listeners.unhandledrejection?.({reason: new Error(message)});
		reject("Network Error: optional.data");
		assert.equal(p.root.doraState, "booting");
		reject("Network Error: dora-player-runtime.data");
		assert.equal(p.root.doraState, "faulted");
		assert.match(p.label(), /download/);
	});
	test(shell + " reports a missing runtime script, ignoring unrelated load errors", () => {
		const p = player(shell);
		p.listeners.error({target: {src: "https://localhost/game/optional.js"}});
		assert.equal(p.root.doraState, "booting");
		p.listeners.error({target: {tagName:"SCRIPT", src: "https://localhost/game/dora-player-runtime.js"}});
		assert.equal(p.root.doraState, "faulted");
	});
}
