// Resolve only catalogued games before starting the shared runtime.
(async () => {
	try {
		window.doraSetProgress(0, 'Loading game catalog…');
		const gameId = new URLSearchParams(location.search).get('game');
		const catalogUrl = new URL('../../catalog.json', document.baseURI);
		const response = await fetch(catalogUrl, {cache: 'no-cache'});
		if (!response.ok) throw new Error('Game catalog is unavailable');
		const catalog = await response.json();
		const game = catalog.games.find(item => item.id === gameId);
		if (!game) throw new Error('Select a game from the gallery');
		const manifest = new URL(game.manifest, catalogUrl);
		if (manifest.origin !== location.origin) throw new Error('Invalid game origin');
		Module.doraManifestUrl = manifest.href;
		Module.doraStorageId = game.id;
		// Native Dora games write through Content.save without explicitly flushing IDBFS.
		Module.doraStorageAutoPersist = true;
		window.doraSetProgress(NaN, 'Loading Dora SSR runtime…');
		const engine = await DoraWebLoader.loadRuntime(document.baseURI);
		Module.wasmBinary = engine.wasm;
		let preload = engine.data.buffer;
		Module.getPreloadedPackage = () => {
			const bytes = preload;
			preload = null;
			return bytes;
		};
		const onRuntimeInitialized = Module.onRuntimeInitialized;
		Module.onRuntimeInitialized = () => {
			delete Module.wasmBinary;
			onRuntimeInitialized?.();
		};
		const script = document.createElement('script');
		script.src = new URL('dora-player-runtime.js', document.baseURI).href;
		script.onerror = () => window.doraSetState('faulted', 'Dora SSR runtime is unavailable');
		document.body.appendChild(script);
	} catch (error) { window.doraSetState('faulted', error.message); }
})();
