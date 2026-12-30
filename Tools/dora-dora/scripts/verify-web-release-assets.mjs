import {createHash} from 'node:crypto';
import {brotliDecompressSync} from 'node:zlib';
import {existsSync} from 'node:fs';
import {readFile} from 'node:fs/promises';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
import {runtimeSourceState} from './web-runtime-source.mjs';
import {verifyPrecompressedAssets, readAsset} from './precompress-assets.mjs';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..');
const webRoot = path.resolve(process.argv[2] || path.join(root, 'Assets/www'));
const digest = bytes => createHash('sha256').update(bytes).digest('hex');
const loadBytes = file => readAsset(webRoot, path.relative(webRoot, file).split(path.sep).join('/'));
const loadJson = async file => JSON.parse((await loadBytes(file)).toString('utf8'));

for (const name of ['index.html', 'heavy-assets.json', 'export-player/index.html', 'export-player/html-loader.js',
	'video-converter/ffmpeg-core.js', 'video-converter/ffmpeg-core.wasm',
	...['FFmpeg', 'ffmpeg-wasm', 'ogg', 'theora', 'vorbis', 'Emscripten', 'musl', 'compiler-rt'].map(name => `video-converter/licenses/${name}.txt`)]) {
	const bytes = await loadBytes(path.join(webRoot, name));
	if (bytes.length === 0) throw new Error(`Missing Web IDE asset: ${name}`);
}

const sourceState = await runtimeSourceState(root);
if (!sourceState.sourceFingerprint) {
	throw new Error(`Cannot verify Web runtime source state: ${sourceState.sourceStateError || 'unknown error'}`);
}
const source = await readFile(path.join(root, 'Source/Basic/Application.cpp'), 'utf8');
const sourceVersion = source.match(/^#define DORA_VERSION "(\d+\.\d+\.\d+)"_slice$/m)?.[1];

async function verifyPlayer(player2D) {
	const playerRoot = path.join(webRoot, player2D ? 'web-player-2d' : 'web-player');
	const metadata = await loadJson(path.join(playerRoot, 'runtime.json'));
	if (metadata.version !== 1 || !/^\d+\.\d+\.\d+$/.test(metadata.engineVersion) || !metadata.files) {
		throw new Error('Invalid Web export runtime metadata');
	}

	if (metadata.sourceCommit !== sourceState.sourceCommit
		|| metadata.sourceFingerprint !== sourceState.sourceFingerprint
		|| metadata.sourceDirty !== sourceState.sourceDirty) {
		throw new Error('Web runtime was not built from the current source state; rebuild Tools/dora-dora');
	}

	if (player2D && !metadata.builtinFonts) throw new Error('Missing 2D player font table');
	const required = [
		'dora-player-runtime.js',
		'dora-player-runtime.wasm',
		'dora-player-runtime.data',
		...(metadata.builtinFonts ? ['dora-player-runtime.wasm.pack', 'decoder.js', 'decoder.bin',
			'lite-loader.js', 'LICENSE-brotli-dec-wasm.txt'] : []),
		'dora-web-features.json',
		'audio-worklet.js',
		'dora-audio-mixer.wasm',
		'dora-logo.png',
		...(player2D ? [] : ['dora-godot.js', 'dora-godot.wasm', 'shared_gl.mjs', 'runtime_bridge.mjs',
			'manifest.json', 'LICENSE.txt', 'COPYRIGHT.txt', 'AUTHORS.md'].map(name => 'godot/' + name)),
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
		if (name === 'dora-player-runtime.wasm.pack'
			&& digest(brotliDecompressSync(bytes)) !== metadata.files['dora-player-runtime.wasm'].sha256) {
			throw new Error('Precompressed WebAssembly does not match the player');
		}
	}

	const features = await loadJson(path.join(playerRoot, 'dora-web-features.json'));
	for (const name of (player2D ? ['lua', 'sprite', 'label', 'drawNode', 'renderTarget', 'builtinLuaLibraries']
		: ['model3D', 'jolt3D', 'rustBridge', 'godotNode'])) {
		if (features.modules?.[name] !== true) throw new Error(`Required Web export feature is disabled: ${name}`);
	}

	if (metadata.engineVersion !== sourceVersion) {
		throw new Error(`Web runtime engine version ${metadata.engineVersion} does not match source ${sourceVersion}`);
	}
	return required.length;
}

let count = await verifyPlayer(false);
if (existsSync(path.join(webRoot, 'web-player-2d')) || process.env.DORA_WEB_INCLUDE_2D === '1') {
	count += await verifyPlayer(true);
}
const compressedFiles = await verifyPrecompressedAssets(webRoot);
console.log('Verified Web release assets for Dora SSR ' + sourceVersion + ' at ' + sourceState.sourceCommit.slice(0, 12)
	+ (sourceState.sourceDirty ? ' (dirty)' : '') + ', ' + count + ' runtime files, ' + compressedFiles + ' gzip companions');
