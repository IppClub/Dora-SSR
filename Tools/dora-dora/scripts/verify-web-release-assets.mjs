import {createHash} from 'node:crypto';
import {readFile} from 'node:fs/promises';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
import {runtimeSourceState} from './web-runtime-source.mjs';
import {verifyPrecompressedAssets, readAsset} from './precompress-assets.mjs';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..');
const webRoot = path.resolve(process.argv[2] || path.join(root, 'Assets/www'));
const playerRoot = path.join(webRoot, 'web-player');
const digest = bytes => createHash('sha256').update(bytes).digest('hex');
const loadBytes = file => readAsset(webRoot, path.relative(webRoot, file).split(path.sep).join('/'));
const loadJson = async file => JSON.parse((await loadBytes(file)).toString('utf8'));

for (const name of ['index.html', 'heavy-assets.json', 'export-player/index.html', 'export-player/html-loader.js',
	'video-converter/ffmpeg-core.js', 'video-converter/ffmpeg-core.wasm',
	...['FFmpeg', 'ffmpeg-wasm', 'ogg', 'theora', 'vorbis', 'Emscripten', 'musl', 'compiler-rt'].map(name => `video-converter/licenses/${name}.txt`)]) {
	const bytes = await loadBytes(path.join(webRoot, name));
	if (bytes.length === 0) throw new Error(`Missing Web IDE asset: ${name}`);
}

const metadata = await loadJson(path.join(playerRoot, 'runtime.json'));
if (metadata.version !== 1 || !/^\d+\.\d+\.\d+$/.test(metadata.engineVersion) || !metadata.files) {
	throw new Error('Invalid Web export runtime metadata');
}

const sourceState = await runtimeSourceState(root);
if (!sourceState.sourceFingerprint) {
	throw new Error(`Cannot verify Web runtime source state: ${sourceState.sourceStateError || 'unknown error'}`);
}
if (metadata.sourceCommit !== sourceState.sourceCommit
	|| metadata.sourceFingerprint !== sourceState.sourceFingerprint
	|| metadata.sourceDirty !== sourceState.sourceDirty) {
	throw new Error('Web runtime was not built from the current source state; rebuild Tools/dora-dora');
}

const required = [
	'dora-player-runtime.js',
	'dora-player-runtime.wasm',
	'dora-player-runtime.data',
	'dora-web-features.json',
	'audio-worklet.js',
	'dora-audio-mixer.wasm',
	'dora-logo.png',
  ...['dora-godot.js', 'dora-godot.wasm', 'shared_gl.mjs', 'runtime_bridge.mjs',
    'manifest.json', 'LICENSE.txt', 'COPYRIGHT.txt', 'AUTHORS.md'].map(name => 'godot/' + name),
];
for (const name of required) {
	const expected = metadata.files[name];
	if (!expected || !Number.isSafeInteger(expected.size) || !/^[0-9a-f]{64}$/.test(expected.sha256)) {
		throw new Error(`Missing Web export runtime metadata: ${name}`);
	}
	const bytes = await loadBytes(path.join(playerRoot, name));
	if (bytes.length !== expected.size || digest(bytes) !== expected.sha256) {
		throw new Error(`Web export runtime checksum mismatch: ${name}`);
	}
}

const features = await loadJson(path.join(playerRoot, 'dora-web-features.json'));
for (const name of ['model3D', 'jolt3D', 'rustBridge', 'godotNode']) {
	if (features.modules?.[name] !== true) throw new Error(`Required Web export feature is disabled: ${name}`);
}

const source = await readFile(path.join(root, 'Source/Basic/Application.cpp'), 'utf8');
const sourceVersion = source.match(/^#define DORA_VERSION "(\d+\.\d+\.\d+)"_slice$/m)?.[1];
if (metadata.engineVersion !== sourceVersion) {
	throw new Error(`Web runtime engine version ${metadata.engineVersion} does not match source ${sourceVersion}`);
}

const compressedFiles = await verifyPrecompressedAssets(webRoot);
console.log(`Verified Web release assets for Dora SSR ${metadata.engineVersion} at ${metadata.sourceCommit.slice(0, 12)}${metadata.sourceDirty ? ' (dirty)' : ''}: ${required.length} runtime files, ${compressedFiles} gzip companions`);
