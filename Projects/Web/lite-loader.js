(async function start2D(config) {
	"use strict";
	const dataFile = config.data;
	const state = () => document.documentElement.dataset.doraState;
	const outstanding = new Set();
	const preload = document.createElement("link");
	preload.rel = "preload";
	preload.as = "script";
	preload.href = "dora-player-runtime.js";
	document.head.append(preload);

	let downloaded = 0, total = 0, last = -1;
	let watchdog;
	function progress(bytes) {
		downloaded += bytes;
		const percent = Math.floor(98 * downloaded / total);
		if (percent <= last || state() !== "booting") return;
		last = percent;
		window.doraSetProgress(percent / 100, "Loading game… " + percent + "%");
		clearTimeout(watchdog);
		watchdog = setTimeout(() => {
			if (state() === "booting" || state() === "ready") document.getElementById("retry").hidden = false;
		}, 30000);
	}

	async function digest(bytes) {
		const hash = await crypto.subtle.digest("SHA-256", bytes);
		return Array.from(new Uint8Array(hash), v => v.toString(16).padStart(2, "0")).join("");
	}

	// The native decoder is used when a host serves the pack with Content-Encoding.
	// A plain static host needs no compression configuration or third-party CDN.
	let decoder;
	async function unpack(bytes) {
		decoder ??= (async () => {
			const [api, response] = await Promise.all([import("./decoder.js"), fetch("decoder.bin")]);
			if (!response.ok) throw new Error("Cannot load Brotli decoder");
			const wasm = await new Response(response.body.pipeThrough(new DecompressionStream("gzip"))).arrayBuffer();
			api.initSync({module: wasm});
			return api;
		})();
		return (await decoder).decompress(bytes);
	}

	async function read(file) {
		const weight = file.compressed ?? file.size;
		let credited = 0;
		for (let attempt = 0; attempt < 2; ++attempt) {
			const controller = new AbortController();
			outstanding.add(controller);
			let timeout;
			const arm = () => {
				clearTimeout(timeout);
				timeout = setTimeout(() => controller.abort(), 45000);
			};
			try {
				arm();
				const response = await fetch(file.url, {signal: controller.signal, cache: attempt ? "reload" : "force-cache"});
				if (!response.ok) throw new Error("HTTP " + response.status);
				const packed = file.compressed && !(file.encoding !== "deflate" && /\bbr\b/i.test(response.headers.get("content-encoding") || ""));
				const bytes = new Uint8Array(packed ? file.compressed : file.size);
				const reader = response.body.getReader();
				let offset = 0;
				for (;;) {
					const {done, value} = await reader.read();
					if (done) break;
					arm();
					bytes.set(value, offset);
					offset += value.length;
					const high = Math.floor(weight * offset / bytes.length);
					if (high > credited) progress(high - credited);
					credited = Math.max(high, credited);
				}
				if (offset !== bytes.length) throw new Error("Incomplete download");
				const result = !packed ? bytes : file.encoding === "deflate"
					? new Uint8Array(await new Response(new Blob([bytes]).stream().pipeThrough(new DecompressionStream("deflate"))).arrayBuffer())
					: await unpack(bytes);
				if (result.length !== file.size || file.compressed && await digest(result) !== file.sha256) {
					throw new Error("Incorrect runtime file");
				}
				return result;
			} catch (error) {
				controller.abort();
				if (attempt || state() === "faulted") throw new Error((file.path || file.url) + " — " + error.message);
			} finally {
				clearTimeout(timeout);
				outstanding.delete(controller);
			}
		}
	}

	// Games under different paths can reuse an engine. Treat origin storage
	// as untrusted and continue normally in private or storage-disabled tabs.
	async function binary(file) {
		const key = new URL("/_runtime/" + file.sha256, location.origin);
		let cache;
		try {
			cache = await caches.open("dora-binaries-v1");
			const hit = await cache.match(key);
			if (hit) {
				const bytes = new Uint8Array(await hit.arrayBuffer());
				if (bytes.length === file.size && await digest(bytes) === file.sha256) {
					progress(file.compressed);
					return bytes;
				}
			}
		} catch { /* Storage unavailable. */ }
		const bytes = await read(file);
		if (cache) cache.put(key, new Response(bytes)).catch(() => {});
		return bytes;
	}

	try {
		const response = await fetch("dora-web-manifest.json", {cache: "no-cache", signal: AbortSignal.timeout(45000)});
		const raw = await response.arrayBuffer();
		if (!response.ok || await digest(raw) !== config.manifest) throw new Error("Game manifest mismatch. Reload to retry.");
		const manifest = JSON.parse(new TextDecoder().decode(raw));
		const queue = manifest.files.slice();
		total = config.wasm.compressed + dataFile.compressed + queue.reduce((s, f) => s + f.size, 0);
		progress(0);
		const files = [];
		async function worker() {
			while (queue.length) {
				const f = queue.shift();
				files.push({path: f.path, bytes: await read(f)});
			}
		}
		const [wasm, data] = await Promise.all([binary(config.wasm), binary(dataFile),
			...Array.from({length: Math.min(6, queue.length)}, worker)]);
		for (const f of manifest.builtinFonts) {
			const face = config.fonts[f.sha256];
			Object.assign(f, {size: face.size, sha256: face.sha256});
			manifest.files.push(f);
			files.push({path: f.path, bytes: data.subarray(face.start, face.start + f.size)});
		}
		// mountSnapshot checks each game's file sizes and SHA-256 before writing.
		Module.wasmBinary = wasm;
		Module.getPreloadedPackage = () => data.buffer;
		Module.doraSnapshot = {manifest, files};
		Module.doraGodotEnabled = false;
		Module.locateFile = (name, prefix) => new URL(name, prefix || document.baseURI).href;
		Module.setStatus = Module.doraReportProgress = () => {};
		const initialized = Module.onRuntimeInitialized;
		Module.onRuntimeInitialized = () => {
			delete Module.wasmBinary;
			delete Module.getPreloadedPackage;
			delete Module.doraSnapshot;
			initialized();
		};
		window.doraSetProgress(0.98, "Starting game…");
		const script = document.createElement("script");
		script.src = preload.href;
		script.onerror = () => window.doraSetState("faulted", "Unable to load the Web Player.");
		document.head.append(script);
	} catch (error) {
		for (const request of outstanding) request.abort();
		window.doraSetState("faulted", error.message);
	}
})(/*CONFIG*/);
