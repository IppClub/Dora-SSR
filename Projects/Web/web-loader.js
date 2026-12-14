(function(scope) {
	"use strict";

	const LIMITS = Object.freeze({
		manifestBytes: 1024 * 1024,
		files: 4096,
		fileBytes: 64 * 1024 * 1024,
		totalBytes: 256 * 1024 * 1024,
		startupFiles: 4096
	});

	function validatePath(value, label) {
		if (typeof value !== "string" || !value || value.startsWith("/") || value.includes("\\") || /[\0-\x1f]/.test(value)) {
			throw new Error(`${label} is not a safe relative path`);
		}
		const parts = value.split("/");
		if (parts.some((part) => !part || part === "." || part === "..")) {
			throw new Error(`${label} is not a safe relative path`);
		}
		return value;
	}

	function validateManifest(input, manifestUrl, options) {
		if (!input || typeof input !== "object" || Array.isArray(input)) throw new Error("manifest must be an object");
		if (input.format !== (options?.format ?? "dora-web-game") || input.version !== 1) throw new Error("unsupported Dora Web manifest format or version");
		if (input.engineVersion !== "1.10.3") throw new Error(`unsupported engine version: ${input.engineVersion}`);
		const supportedProfiles = new Set(["core", "dora-preset", "custom"]);
		if (!supportedProfiles.has(input.profile)) {
			throw new Error(`unsupported Web profile: ${input.profile}`);
		}
		const entry = validatePath(input.entry, "manifest entry");
		if (!Array.isArray(input.files) || input.files.length === 0 || input.files.length > LIMITS.files) {
			throw new Error("manifest file count is invalid");
		}

		const baseUrl = new URL(manifestUrl, scope.location && scope.location.href);
		const allowedOrigins = new Set([baseUrl.origin, ...((options && options.allowedOrigins) || [])]);
		const paths = new Set();
		let totalBytes = 0;
		let startupFiles = 0;
		const files = input.files.map((file, index) => {
			if (!file || typeof file !== "object") throw new Error(`manifest file ${index} is invalid`);
			const filePath = validatePath(file.path, `manifest file ${index} path`);
			if (paths.has(filePath)) throw new Error(`duplicate manifest path: ${filePath}`);
			paths.add(filePath);
			if (!Number.isSafeInteger(file.size) || file.size < 0 || file.size > LIMITS.fileBytes) {
				throw new Error(`manifest file size is invalid: ${filePath}`);
			}
			totalBytes += file.size;
			if (totalBytes > LIMITS.totalBytes) throw new Error("manifest exceeds the total size limit");
			if (typeof file.sha256 !== "string" || !/^[0-9a-f]{64}$/.test(file.sha256)) {
				throw new Error(`manifest SHA-256 is invalid: ${filePath}`);
			}
			if (file.encoding !== undefined && (file.encoding !== "gzip" || !Number.isSafeInteger(file.encodedSize)
				|| file.encodedSize <= 0 || file.encodedSize >= file.size)
				|| file.encoding === undefined && file.encodedSize !== undefined) {
				throw new Error(`manifest encoding is invalid: ${filePath}`);
			}
			const url = new URL(file.url, baseUrl);
			if ((url.protocol !== "http:" && url.protocol !== "https:") || url.username || url.password || !allowedOrigins.has(url.origin)) {
				throw new Error(`manifest URL is not allowed: ${file.url}`);
			}
			const startup = file.startup === true;
			if (startup) startupFiles++;
			const transport = file.encoding === "gzip" ? {encoding: file.encoding, encodedSize: file.encodedSize} : {};
			return Object.freeze({ path: filePath, url: url.href, size: file.size, sha256: file.sha256, startup, ...transport });
		});
		if (startupFiles === 0 || startupFiles > LIMITS.startupFiles) throw new Error("manifest startup file count is invalid");
		const entryFile = files.find((file) => file.path === entry);
		if (!entryFile || !entryFile.startup) throw new Error("manifest entry must be a startup file");
		return Object.freeze({
			format: input.format,
			version: input.version,
			engineVersion: input.engineVersion,
			profile: input.profile,
			entry,
			files: Object.freeze(files)
		});
	}

	async function sha256Hex(data) {
		if (!scope.crypto || !scope.crypto.subtle) throw new Error("Web Crypto SHA-256 is unavailable");
		const digest = await scope.crypto.subtle.digest("SHA-256", data);
		return Array.from(new Uint8Array(digest), (byte) => byte.toString(16).padStart(2, "0")).join("");
	}

	async function fetchBytes(file, onProgress, signal) {
		const response = await scope.fetch(file.url, { credentials: "same-origin", cache: "force-cache", signal });
		if (!response.ok) throw new Error(`asset request failed (${response.status}): ${file.path}`);
		const transferSize = file.encodedSize ?? file.size;
		const declaredLength = Number(response.headers.get("content-length"));
		const httpEncoding = response.headers.get("content-encoding");
		// Fetch removes HTTP content coding before exposing the body. Its
		// Content-Length still describes the wire representation, which can be
		// larger than the .gz.bin payload when a CDN compresses it again.
		if ((!httpEncoding || httpEncoding.toLowerCase() === "identity")
			&& Number.isFinite(declaredLength) && declaredLength > transferSize) {
			throw new Error(`asset is larger than declared: ${file.path}`);
		}
		let stream = response.body;
		if (file.encoding === "gzip") {
			if (!stream || typeof scope.DecompressionStream !== "function") throw new Error("This browser cannot decompress game resources");
			let received = 0;
			stream = stream.pipeThrough(new scope.TransformStream({
				transform(chunk, controller) {
					received += chunk.byteLength;
					if (received > transferSize) throw new Error(`compressed asset is larger than declared: ${file.path}`);
					onProgress?.(received, transferSize);
					controller.enqueue(chunk);
				},
				flush() {
					if (received !== transferSize) throw new Error(`compressed asset size mismatch: ${file.path}`);
				}
			})).pipeThrough(new scope.DecompressionStream("gzip"));
		}
		let data;
		if (stream && typeof stream.getReader === "function") {
			const reader = stream.getReader();
			data = new Uint8Array(file.size);
			let loaded = 0;
			try {
				while (true) {
					const result = await reader.read();
					if (result.done) break;
					const next = loaded + result.value.byteLength;
					if (next > file.size) throw new Error(`asset is larger than declared: ${file.path}`);
					data.set(result.value, loaded);
					loaded = next;
					if (!file.encoding) onProgress?.(loaded, file.size);
				}
			} catch (error) {
				reader.cancel().catch(() => {});
				throw error;
			} finally {
				reader.releaseLock();
			}
			if (loaded !== file.size) throw new Error(`asset size mismatch: ${file.path}`);
		} else {
			data = new Uint8Array(await response.arrayBuffer());
			if (onProgress) onProgress(data.byteLength, file.size);
		}
		if (data.byteLength !== file.size) throw new Error(`asset size mismatch: ${file.path}`);
		if (await sha256Hex(data) !== file.sha256) throw new Error(`asset SHA-256 mismatch: ${file.path}`);
		return data;
	}

	async function loadManifest(manifestUrl, options) {
		const requestedUrl = new URL(manifestUrl, scope.location && scope.location.href);
		const allowedOrigins = new Set([
			...(scope.location && scope.location.origin ? [scope.location.origin] : [requestedUrl.origin]),
			...((options && options.allowedOrigins) || [])
		]);
		if (requestedUrl.username || requestedUrl.password || !allowedOrigins.has(requestedUrl.origin)) {
			throw new Error(`manifest origin is not allowed: ${requestedUrl.origin}`);
		}
		const response = await scope.fetch(requestedUrl.href, { credentials: "same-origin", cache: "no-cache", signal: options?.signal });
		if (!response.ok) throw new Error(`manifest request failed (${response.status})`);
		if (response.url && !allowedOrigins.has(new URL(response.url).origin)) throw new Error("manifest redirected to a disallowed origin");
		const declaredLength = Number(response.headers.get("content-length"));
		if (Number.isFinite(declaredLength) && declaredLength > LIMITS.manifestBytes) throw new Error("manifest is too large");
		const source = await response.text();
		if (source.length > LIMITS.manifestBytes) throw new Error("manifest is too large");
		let input;
		try { input = JSON.parse(source); } catch (error) { throw new Error(`manifest JSON is invalid: ${error.message}`); }
		return validateManifest(input, response.url || requestedUrl.href, { ...options, allowedOrigins: [...allowedOrigins] });
	}

	async function loadRuntime(base, signal) {
		const manifest = await loadManifest(new URL("runtime-assets.json", base), {format: "dora-web-runtime", signal});
		const names = ["dora-player-runtime.wasm", "dora-player-runtime.data"];
		const files = names.map(name => manifest.files.find(file => file.path === name));
		if (manifest.files.length !== names.length || files.some(file => !file)) throw new Error("invalid gallery runtime assets");
		const [wasm, data] = await Promise.all(files.map(file => fetchBytes(file, undefined, signal)));
		return {wasm, data};
	}

	const moduleStates = new WeakMap();

	function normalizeGamePath(value) {
		if (typeof value !== "string") throw new Error("asset path must be a string");
		const relativePath = value.startsWith("/game/") ? value.slice(6) : value;
		if (relativePath.startsWith("/")) throw new Error(`asset is outside /game: ${value}`);
		return validatePath(relativePath, "asset path");
	}

	function writeVerifiedFile(fileSystem, file, data, root = "/game") {
		const target = `${root}/${file.path}`;
		fileSystem.mkdirTree(target.slice(0, target.lastIndexOf("/")));
		const temporary = `${target}.dora-download`;
		try { fileSystem.unlink(temporary); } catch (_) { }
		fileSystem.writeFile(temporary, data);
		fileSystem.rename(temporary, target);
	}

	function removeTree(fileSystem, target) {
		if (!fileSystem.analyzePath(target).exists) return;
		const stat = fileSystem.stat(target);
		if (!fileSystem.isDir(stat.mode)) {
			fileSystem.unlink(target);
			return;
		}
		for (const child of fileSystem.readdir(target)) {
			if (child !== "." && child !== "..") removeTree(fileSystem, `${target}/${child}`);
		}
		fileSystem.rmdir(target);
	}

	function manifestState(module) {
		const state = moduleStates.get(module);
		if (!state) throw new Error("Dora Web manifest is not mounted");
		return state;
	}

	async function fetchPath(module, value) {
		const relativePath = normalizeGamePath(value);
		const state = manifestState(module);
		const target = `/game/${relativePath}`;
		const file = state.files.get(relativePath);
		if (!file) throw new Error(`asset is not declared in the manifest: ${relativePath}`);
		if (state.mounted.has(relativePath) && state.fileSystem.analyzePath(target).exists) return target;
		if (state.inflight.has(relativePath)) return state.inflight.get(relativePath);
		const request = (async () => {
			const data = await fetchBytes(file);
			if (!state.active || moduleStates.get(module) !== state) throw new Error("asset request belongs to a superseded manifest");
			writeVerifiedFile(state.fileSystem, file, data);
			state.mounted.add(relativePath);
			return target;
		})();
		state.inflight.set(relativePath, request);
		try {
			return await request;
		} finally {
			state.inflight.delete(relativePath);
		}
	}

	async function mountStartup(module, manifestUrl) {
		scope.performance?.mark?.("dora-manifest-start");
		const manifest = await loadManifest(manifestUrl, { allowedOrigins: module.doraAllowedOrigins || [] });
		scope.performance?.mark?.("dora-manifest-ready");
		const startupFiles = manifest.files.filter((file) => file.startup);
		const totalBytes = startupFiles.reduce((total, file) => total + (file.encodedSize ?? file.size), 0);
		let totalLoaded = 0;
		const loadedBytes = new Map(startupFiles.map(file => [file.path, 0]));
		const reportProgress = (file, value) => {
			totalLoaded += value - loadedBytes.get(file.path);
			loadedBytes.set(file.path, value);
			module.doraReportProgress?.(totalLoaded, totalBytes, "Loading game resources…");
		};
		module.doraReportProgress?.(0, totalBytes, "Loading game resources…");
		const loaded = await Promise.all(startupFiles.map(async (file) => ({ file, data: await fetchBytes(file, (value) => reportProgress(file, value)) })));
		scope.performance?.mark?.("dora-startup-assets-ready");
		return mountLoaded(module, manifest, loaded);
	}

	// RuntimeHost supplies an immutable structured-cloned snapshot. Validate all
	// bytes before touching the current /game tree; this path never fetches URLs.
	async function mountSnapshot(module, input, files) {
		const manifest = validateManifest(input, "https://snapshot.invalid/manifest.json");
		if (!Array.isArray(files) || files.length !== manifest.files.length) throw new Error("snapshot file count mismatch");
		const expected = new Map(manifest.files.map(file => [file.path, file.size]));
		const supplied = new Map();
		for (const item of files) {
			if (!item || typeof item.path !== "string" || !(item.bytes instanceof Uint8Array) || supplied.has(item.path)) {
				throw new Error("invalid or duplicate snapshot file");
			}
			if (expected.get(item.path) !== item.bytes.byteLength) throw new Error(`snapshot size mismatch: ${item.path}`);
			supplied.set(item.path, new Uint8Array(item.bytes));
		}
		const loaded = await Promise.all(manifest.files.map(async (file) => {
			const data = supplied.get(file.path);
			if (!data || data.byteLength !== file.size || await sha256Hex(data) !== file.sha256) {
				throw new Error(`snapshot integrity mismatch: ${file.path}`);
			}
			return {file, data};
		}));
		return mountLoaded(module, manifest, loaded);
	}

	function mountLoaded(module, manifest, loaded) {
		const fileSystem = module.FS;
		if (!fileSystem) throw new Error("Emscripten filesystem is unavailable");
		const previous = moduleStates.get(module);
		const generation = (previous?.generation || 0) + 1;
		const staging = `/tmp/dora-game-stage-${generation}`;
		const backup = `/tmp/dora-game-backup-${generation}`;
		fileSystem.mkdirTree("/tmp");
		removeTree(fileSystem, staging);
		removeTree(fileSystem, backup);
		const state = {
			fileSystem,
			generation,
			active: false,
			files: new Map(manifest.files.map((file) => [file.path, file])),
			inflight: new Map(),
			mounted: new Set()
		};
		try {
			fileSystem.mkdirTree(staging);
			for (const item of loaded) {
				writeVerifiedFile(fileSystem, item.file, item.data, staging);
				state.mounted.add(item.file.path);
			}
			const hadGame = fileSystem.analyzePath("/game").exists;
			if (hadGame) fileSystem.rename("/game", backup);
			try {
				fileSystem.rename(staging, "/game");
			} catch (error) {
				if (fileSystem.analyzePath("/game").exists) removeTree(fileSystem, "/game");
				if (hadGame && fileSystem.analyzePath(backup).exists) fileSystem.rename(backup, "/game");
				throw error;
			}
			if (fileSystem.analyzePath(backup).exists) removeTree(fileSystem, backup);
		} catch (error) {
			removeTree(fileSystem, staging);
			throw error;
		}
		if (previous) previous.active = false;
		state.active = true;
		moduleStates.set(module, state);
		module.doraManifest = manifest;
		return manifest;
	}

	async function mountUserStorage(module) {
		scope.performance?.mark?.("dora-storage-start");
		module.doraStorageState = "mounting";
		const fileSystem = module.FS;
		if (!fileSystem || !module.IDBFS) throw new Error("IDBFS is unavailable");
		const storageId = await module.doraStorageId;
		if (storageId !== undefined && !/^[a-z0-9-]{1,80}$/.test(storageId)) throw new Error("invalid game storage ID");
		if (storageId) {
			fileSystem.mkdirTree(`/dora-saves/${storageId}`);
			const options = module.doraStorageAutoPersist === true ? {autoPersist: true} : {};
			fileSystem.mount(module.IDBFS, options, `/dora-saves/${storageId}`);
			fileSystem.symlink(`/dora-saves/${storageId}`, "/user");
		} else {
			try { fileSystem.mkdir("/user"); } catch (error) {
				if (!fileSystem.analyzePath("/user").exists) throw error;
			}
			fileSystem.mount(module.IDBFS, {}, "/user");
		}
		module.doraStorageState = "loading";
		await new Promise((resolve, reject) => {
			// This is a notice threshold, not a deadline: slow or blocked storage
			// keeps its original request and can still finish without losing saves.
			const noticeMs = Number.isFinite(module.doraStorageWaitNoticeMs) && module.doraStorageWaitNoticeMs >= 0
				? module.doraStorageWaitNoticeMs : 10000;
			const now = () => scope.performance?.now?.() ?? Date.now();
			let lastTick = now(), elapsed = 0, settled = false, notified = false;
			let visible = !scope.document?.hidden;
			const notify = (state) => {
				if (scope.dispatchEvent && typeof scope.CustomEvent === "function") {
					scope.dispatchEvent(new scope.CustomEvent("dora-storage-wait", {detail: {state}}));
				}
			};
			const tick = () => {
				const current = now();
				if (visible) elapsed += Math.max(0, current - lastTick);
				lastTick = current;
				if (!settled && !notified && visible && !scope.document?.hidden && elapsed >= noticeMs) {
					notified = true;
					notify("slow");
				}
			};
			const visibilityChanged = () => {
				tick();
				visible = !scope.document.hidden;
			};
			const keepWaiting = () => {
				if (settled) return;
				elapsed = 0;
				lastTick = now();
				notified = false;
				notify("loading");
			};
			const timer = scope.setInterval?.(tick, Math.min(1000, Math.max(1, noticeMs)));
			scope.document?.addEventListener?.("visibilitychange", visibilityChanged);
			scope.addEventListener?.("dora-storage-wait-continue", keepWaiting);
			const finish = (error) => {
				if (settled) return;
				settled = true;
				scope.clearInterval?.(timer);
				scope.document?.removeEventListener?.("visibilitychange", visibilityChanged);
				scope.removeEventListener?.("dora-storage-wait-continue", keepWaiting);
				module.doraStorageState = error ? `failed: ${error}` : "loaded";
				notify(error ? "failed" : "loaded");
				error ? reject(error) : resolve();
			};
			try { fileSystem.syncfs(true, finish); } catch (error) { finish(error); }
		});
		for (const directory of ["/user/saves", "/user/settings", "/user/projects"]) fileSystem.mkdirTree(directory);
		scope.performance?.mark?.("dora-storage-ready");
		module.doraStorageState = "ready";
		let syncInFlight = null;
		let queuedSync = null;
		function storageError(error) {
			if (error && (error.name === "QuotaExceededError" || error.code === 22)) return new Error("IDBFS quota exceeded");
			return new Error(`IDBFS sync failed: ${error && error.message ? error.message : error}`);
		}
		function runSync(afterCurrent) {
			if (syncInFlight) {
				if (!afterCurrent) return syncInFlight;
				return syncInFlight.catch(function() { }).then(function() { return runSync(false); });
			}
			syncInFlight = new Promise((resolve, reject) => {
				fileSystem.syncfs(false, (error) => error ? reject(storageError(error)) : resolve());
			}).finally(function() { syncInFlight = null; });
			return syncInFlight;
		}
		module.doraSyncUserStorage = function(options) {
			const batch = queuedSync;
			queuedSync = null;
			if (batch) clearTimeout(batch.timer);
			// A lifecycle barrier must include writes made after an older sync began.
			// Ordinary autosave callers retain the existing in-flight deduplication.
			const syncing = runSync(Boolean(options?.afterCurrent || (batch && syncInFlight)));
			if (batch) syncing.then(batch.resolve, batch.reject);
			return syncing;
		};
		module.doraQueueUserStorageSync = function(delay = 250) {
			if (!Number.isFinite(delay) || delay < 0 || delay > 5000) return Promise.reject(new Error("IDBFS sync delay is invalid"));
			if (queuedSync) {
				clearTimeout(queuedSync.timer);
				queuedSync.timer = setTimeout(module.doraSyncUserStorage, delay);
				return queuedSync.promise;
			}
			let resolveBatch;
			let rejectBatch;
			const promise = new Promise((resolve, reject) => { resolveBatch = resolve; rejectBatch = reject; });
			queuedSync = {promise, resolve: resolveBatch, reject: rejectBatch, timer: setTimeout(module.doraSyncUserStorage, delay)};
			return promise;
		};
		const testParams = new URLSearchParams(scope.location && scope.location.search || "");
		if (testParams.has("dora-test-storage-write")) {
			fileSystem.writeFile("/user/settings/web-test.txt", testParams.get("dora-test-storage-write"));
			await module.doraSyncUserStorage();
			document.documentElement.dataset.doraStorageTest = "written";
		} else if (testParams.has("dora-test-storage-read")) {
			const expected = testParams.get("dora-test-storage-read");
			const actual = fileSystem.readFile("/user/settings/web-test.txt", { encoding: "utf8" });
			if (actual !== expected) throw new Error("IDBFS persistence check failed");
			document.documentElement.dataset.doraStorageTest = "passed";
		}
	}

	const api = Object.freeze({ LIMITS, validateManifest, loadManifest, loadRuntime, fetchBytes, fetchPath, mountStartup, mountSnapshot, mountUserStorage });
	scope.DoraWebLoader = api;

	if (typeof Module !== "undefined" && typeof document !== "undefined"
		&& !document.currentScript?.hasAttribute("data-dora-asset-reader") && !Module.doraSkipAutoMount) {
		Module.preRun = Module.preRun || [];
		Module.preRun.push(function() {
			Module.FS = FS;
			Module.IDBFS = IDBFS;
			const manifestUrl = Module.doraManifestUrl || new URLSearchParams(location.search).get("manifest") || "dora-web-manifest.json";
			const dependency = "dora-web-manifest";
			addRunDependency(dependency);
			const mounts = [api.mountUserStorage(Module)];
			if (Module.doraSnapshot !== undefined) {
				// RuntimeHost may provide a Promise while its authenticated message
				// channel receives the snapshot. Keep main behind the run dependency.
				mounts.push(Promise.resolve(Module.doraSnapshot).then(snapshot => {
					if (!snapshot || typeof snapshot !== "object") throw new Error("invalid runtime snapshot");
					return api.mountSnapshot(Module, snapshot.manifest, snapshot.files);
				}));
			} else if (!Module.doraSkipManifestMount) mounts.push(api.mountStartup(Module, manifestUrl));
			Promise.all(mounts).then(function() { return Module.doraPrepareRuntime?.(); }).then(function() {
				// A late storage callback must not start main after another fatal
				// startup error. Reloading creates a fresh initialization instead.
				if (Module.doraStartupFailed) return;
				scope.performance?.mark?.("dora-content-ready");
				removeRunDependency(dependency);
			}).catch(function(error) {
				if (typeof window.doraSetState === "function") window.doraSetState("faulted", error.message);
				abort(error.message);
			});
		});
	}
})(typeof globalThis !== "undefined" ? globalThis : self);
