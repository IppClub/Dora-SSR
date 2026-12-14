import {RuntimeHost} from './runtime-host';
import {loadGalleryAssetReader} from './gallery-assets';
import type {RuntimeEvent} from '@dora-studio/contracts';

async function getAsset(url:URL, signal:AbortSignal) {
  const response = await fetch(url, {signal, mode:'same-origin', cache:'force-cache', credentials:'omit', redirect:'error'});
  if (!response.ok) throw new Error(`HTTP ${response.status} · ${url.pathname}`);
  return response;
}

// Browsers may skip their HTTP cache for large WASM/data files. Retain only
// the public, immutable engine blobs across playtests, never a project snapshot.
let engineFiles: {script:string; wasm:Blob; data:Blob} | undefined;

async function loadEngine(root:URL, signal:AbortSignal) {
  if (engineFiles) return engineFiles;
  const [script, runtime] = await Promise.all([
    getAsset(new URL('dora-player-runtime.js', root), signal).then(r => r.text()),
    loadGalleryAssetReader(root).then(reader => reader.loadRuntime(root, signal)),
  ]);
  signal.throwIfAborted();
  return engineFiles = {script, wasm: new Blob([runtime.wasm]), data: new Blob([runtime.data])};
}

/** Each playtest owns a fresh opaque iframe and an in-memory game filesystem. */
export class StaticPlayer extends RuntimeHost {
  constructor(container:HTMLElement, onEvent:(event:RuntimeEvent)=>void) {
    const studio = new URL(import.meta.env.BASE_URL, document.baseURI);
    const engineBuild = import.meta.env.VITE_DORA_ENGINE_BUILD || '';
    super(container, {
      runtimeURL:new URL('static-player.html', studio).href, engineBuild, onEvent, timeoutMs:90000,
      loadStaticEngine:async signal => {
        if (!/^[a-f0-9]+$/.test(engineBuild)) throw new Error('Invalid Dora Player configuration');
        return loadEngine(new URL(`../play/player/${engineBuild}/`, studio), signal);
      },
    });
  }
}
