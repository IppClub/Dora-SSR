type GalleryAsset = {path: string; url: string; size: number; sha256: string};
type AssetReader = {
  loadManifest(url: URL, options: {signal: AbortSignal}): Promise<{files: readonly GalleryAsset[]}>;
  loadRuntime(url: URL, signal: AbortSignal): Promise<{wasm: Uint8Array<ArrayBuffer>; data: Uint8Array<ArrayBuffer>}>;
  fetchBytes(asset: GalleryAsset, progress: undefined, signal: AbortSignal): Promise<Uint8Array<ArrayBuffer>>;
};

export async function loadGalleryAssetReader(player: URL) {
  if (player.origin !== location.origin) throw new Error('Invalid gallery player origin');
  await import(/* @vite-ignore */ new URL('asset-reader.js', player).href);
  return (globalThis as typeof globalThis & {DoraWebLoader: AssetReader}).DoraWebLoader;
}

export async function loadGalleryProject(player: URL, manifest: URL, signal: AbortSignal) {
  const reader = await loadGalleryAssetReader(player);
  const {files} = await reader.loadManifest(manifest, {signal});
  const project: {path: string; data: Uint8Array<ArrayBuffer>}[] = [];
  let next = 0;
  await Promise.all(Array.from({length: Math.min(6, files.length)}, async () => {
    while (next < files.length) {
      signal.throwIfAborted();
      const index = next++;
      const file = files[index]!;
      project[index] = {path: file.path, data: await reader.fetchBytes(file, undefined, signal)};
    }
  }));
  return project;
}
