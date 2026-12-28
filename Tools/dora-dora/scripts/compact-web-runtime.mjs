import {readFile} from 'node:fs/promises';
import {brotliCompressSync, constants, gzipSync} from 'node:zlib';

// Pay the high quality Brotli encoding cost once when building the editor.
// Only the data package and the game manifest vary between ordinary exports.
export async function compactRuntime(wasm) {
  const decoder = new URL('./', import.meta.resolve('brotli-dec-wasm'));
  return {
    'dora-player-runtime.wasm.pack': brotliCompressSync(wasm, {params: {[constants.BROTLI_PARAM_QUALITY]: 11}}),
    'decoder.js': await readFile(new URL('pkg/brotli_dec_wasm.js', decoder)),
    'decoder.bin': gzipSync(await readFile(new URL('pkg/brotli_dec_wasm_bg.wasm', decoder)), {level: 9}),
    'LICENSE-brotli-dec-wasm.txt': await readFile(new URL('LICENSE-MIT.txt', decoder)),
    'lite-loader.js': await readFile(new URL('../../../Projects/Web/lite-loader.js', import.meta.url)),
  };
}
