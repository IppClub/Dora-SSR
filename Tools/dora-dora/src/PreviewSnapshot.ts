import {unzipSync} from 'fflate';
import Info from './Info';
import {read} from './Service';
import {projectArchive, PreviewLimitError} from './WebPackage/Service';
export {PreviewLimitError};

const MB = 1024 * 1024;
const limits = {files: 4096, single: 64 * MB, total: 256 * MB};

export async function loadPreview(root: string, workspace: string, assetPath: string, signal: AbortSignal) {
	const [archive, template] = await Promise.all([
		projectArchive(root, workspace, false, limits),
		fetch('/export-player/index.html', {signal}),
	]);
	signal.throwIfAborted();
	const html = (await template.text()).replace('<head>', '<head><base href="/web-player/">')
		.replace('@DORA_GODOT@', 'false').replace('<script src="@DORA_LOADER@"></script>', '');
	if (!html.includes('var Module =')) throw Error('Web Player: index.html');

	// Apply the Studio Player limits before decompressing project assets.
	let total = 0, count = 0;
	const contents = unzipSync(new Uint8Array(await archive.arrayBuffer()), {
		filter: ({name, originalSize}) => {
			if (name.endsWith('/')) return false;
			total += originalSize;
			if (++count > limits.files || originalSize > limits.single || total > limits.total) throw new PreviewLimitError();
			return true;
		},
	});
	// Native TSTL modules resolve this library from the engine's Script/Lib.
	const bundle = 'lualib_bundle.lua';
	if (!contents[bundle] && Object.keys(contents).some(name => /\.tsx?$/i.test(name))) {
		const library = await read({path: Info.path.join(assetPath, 'Script', 'Lib', bundle)});
		if (!library.success) throw Error(bundle);
		contents[bundle] = new TextEncoder().encode(library.content);
	}
	// Match Entry's module lookup order in the in-memory snapshot only.
	if (contents['init.lua'] && Object.keys(contents).some(name => name.startsWith('Script/'))) {
		const setup = 'require("Dora").Content:insertSearchPath(1, "/game/Script"); ';
		contents['init.lua'] = new TextEncoder().encode(setup + new TextDecoder().decode(contents['init.lua']));
	}
	const files = Object.entries(contents).map(([path, bytes]) => ({path, bytes}));
	const metadata = await Promise.all(files.map(async ({path, bytes}, index) => {
		const digest = await crypto.subtle.digest('SHA-256', bytes.slice());
		const sha256 = Array.from(new Uint8Array(digest), b => b.toString(16).padStart(2, '0')).join('');
		return {path, url: 'files/' + index, size: bytes.length, sha256, startup: true};
	}));
	const manifest = {
		format: 'dora-web-game', version: 1, engineVersion: Info.version?.split('.').slice(0, 3).join('.'),
		profile: 'dora-preset', entry: 'init.lua', files: metadata,
	};
	return {html, snapshot: {manifest, files}};
}
