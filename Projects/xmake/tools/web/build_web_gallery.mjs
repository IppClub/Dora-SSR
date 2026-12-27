// Build once, package every official project, then publish the catalog last.
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import {execFileSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';
import {delivery} from './web_delivery.mjs';
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../../..');
const run = (exe, args, cwd = root) => execFileSync(exe, args, {cwd, stdio: 'inherit'});
const git = (dir, ...args) => execFileSync('git', ['-C', dir, ...args], {encoding: 'utf8'}).trim();
const demo = path.resolve(process.env.DORA_DEMO_DIR || path.join(root, 'build/Dora-Games'));
const projects = JSON.parse(fs.readFileSync(new URL('./gallery-projects.json', import.meta.url)));
const checkouts = [];
for (const [title, repo] of Object.entries(projects)) {
	const url = `https://github.com/ippclub/${repo}`;
	const source = path.join(demo, title);
	if (!process.env.DORA_DEMO_DIR) {
		if (!fs.existsSync(source)) run('git', ['clone', '--depth=1', url + '.git', source]);
		if (git(source, 'remote', 'get-url', 'origin').toLowerCase() !== (url + '.git').toLowerCase())
			throw new Error(`Unexpected origin for ${title}`);
		if (git(source, 'status', '--porcelain')) throw new Error(`Local changes in ${source}`);
		run('git', ['fetch', '--depth=1', 'origin', 'HEAD'], source);
		run('git', ['switch', '--detach', 'FETCH_HEAD'], source);
	}
	if (git(source, 'rev-parse', '--show-prefix') || git(source, 'diff', '--name-only', 'HEAD'))
		throw new Error(`Expected a clean independent checkout for ${title}`);
	const commit = git(source, 'rev-parse', 'HEAD');
	checkouts.push({title, source, commit, sourceURL: `${url}/tree/${commit}`});
}
const build = path.resolve(process.env.DORA_WEB_BUILD_DIR || path.join(root, 'build/web'));
const requiredFeatures = ['PHYSICS_2D', 'ENTITY', 'PLATFORMER', 'BUILTIN_LIBS', 'ML', 'YUE', 'MODEL_3D'];
const builtinFont = path.join(root, 'Assets/Font/sarasa-mono-sc-regular.ttf');
// Reconfigure every invocation; xmake handles incremental builds and profile isolation.
execFileSync(process.env.DORA_XMAKE || 'xmake', ['web', `--jobs=${process.env.DORA_WEB_JOBS || '8'}`], {cwd: root, stdio: 'inherit', env: {...process.env,
  DORA_WEB_BUILD_DIR: build,
  DORA_WEB_BUILD_ENGINE: '1', DORA_WEB_LINK_PLAYER: '1', DORA_WEB_GODOT: '0', DORA_WEB_BUILD_LOVE_PROBE: '0', DORA_WEB_BUILD_LOVE_PTHREAD_PLAYER: '0', DORA_WEB_PTHREADS: '0', DORA_WEB_PROFILE: 'dora-preset',
  DORA_WEB_FEATURE_LOVE: 'OFF', DORA_WEB_FEATURE_MUSIC: 'OFF', DORA_WEB_BUILTIN_FONT: builtinFont,
  ...Object.fromEntries(requiredFeatures.map(feature => [`DORA_WEB_FEATURE_${feature}`, 'ON']))}});
const features = JSON.parse(fs.readFileSync(path.join(build, 'dora-web-features.json')));
if (features.modules.godotNode !== false) throw new Error('Docs gallery must use a Dora-only Player without Godot');
if (features.activeProfile !== 'dora-preset' || features.modules.crossOriginIsolationRequired
	|| !features.modules.machineLearning || !features.modules.yueCompiler
	|| !features.modules.model3D || !features.modules.jolt3D || !features.modules.rustBridge) {
	throw new Error('Gallery requires a single-threaded dora-preset build with ML, Yue and Model3D/Jolt3D');
}
const destination = path.resolve(process.env.DORA_WEB_GALLERY_DIR || path.join(root, 'Docs/static/play'));
const output = fs.mkdtempSync(path.join(root, 'build/web-gallery-output-'));
let galleryPublished = false;
process.on('exit', () => { if (!galleryPublished) fs.rmSync(output, {recursive: true, force: true}); });
const artifacts = ['dora-player-runtime.js', 'dora-web-features.json', 'dora-audio-mixer.wasm', 'audio-worklet.js'];
const runtimeNames = ['dora-player-runtime.wasm', 'dora-player-runtime.data'];
const runtimeFiles = runtimeNames.map(name => delivery(name, name, fs.readFileSync(path.join(build, name)), true));
const runtimeManifest = JSON.stringify({
	format: 'dora-web-runtime', version: 1, engineVersion: '1.10.4', profile: 'dora-preset',
	entry: runtimeNames[0], files: runtimeFiles.map(({file}) => ({...file, startup: true})),
}, null, 2) + '\n';
const shell = fs.readFileSync(path.join(root, 'Projects/Web/player-shell.html'), 'utf8')
	.replace('<head>', `<head><script>const base = document.createElement('base'); base.href = location.pathname.endsWith('.html') ? new URL('.', location.href).href : location.origin + location.pathname.replace(/\\/$/, '') + '/'; document.head.appendChild(base);</script>`)
	.replace('{{{ SCRIPT }}}', '<script src="asset-reader.js" data-dora-asset-reader></script><script src="gallery-player.js"></script>');
const bridge = fs.readFileSync(path.join(root, 'Projects/Web/gallery-player.js'));
const assetReader = fs.readFileSync(path.join(root, 'Projects/Web/web-loader.js'));
const hash = crypto.createHash('sha256').update(shell).update(bridge).update(assetReader).update(runtimeManifest);
for (const file of artifacts) hash.update(fs.readFileSync(path.join(build, file)));
const player = `player/${hash.digest('hex').slice(0, 16)}`;
fs.mkdirSync(path.join(output, player), {recursive: true});
for (const file of artifacts) fs.copyFileSync(path.join(build, file), path.join(output, player, file));
for (const {file, bytes} of runtimeFiles) fs.writeFileSync(path.join(output, player, file.url), bytes);
fs.writeFileSync(path.join(output, player, 'runtime-assets.json'), runtimeManifest);
fs.writeFileSync(path.join(output, player, 'asset-reader.js'), assetReader);
fs.writeFileSync(path.join(output, player, 'index.html'), shell);
fs.writeFileSync(path.join(output, player, 'gallery-player.js'), bridge);
const editorDefaults = new Map([
	['returning-home', {editorFile: 'src/Data.ts', zhTitle: '归灯'}],
	['fruit-2048', {editorFile: 'Game/FruitGame.ts', zhTitle: '水果 2048'}],
	['cloud-cruise', {editorFile: 'FlightModel.ts', zhTitle: '云际巡航'}],
	['strange-snake', {editorFile: 'SnakeModel.lua', zhTitle: '奇怪的贪吃蛇'}],
	['lsd-opening', {editorFile: 'OpeningSequence.lua', zhTitle: '灵数奇缘 · 开场动画'}],
	['signal-run', {editorFile: 'Relay.lua', zhTitle: '越维'}],
	['steel-tempest', {editorFile: 'STPilots.lua', zhTitle: '钢铁风暴 · 第八个信号'}],
]);
const editorEntries = ['init.ts', 'init.tsx', 'init.tl', 'init.yue', 'init.xml', 'init.lua'];
const games = [];
// The large projects can share the published game assets with the Studio import.
// Keep the existing static ZIP entry points for the other samples.
const sharedProjects = new Set(['ember-run', 'steel-tempest']);

function writeSourceManifest(stage, source, title, manifest, sourceURL) {
	const sourcePaths = git(source, 'ls-tree', '-r', '-z', '--name-only', 'HEAD').split('\0')
		.filter(name => name && !name.startsWith('.'));
	const tracked = new Set(sourcePaths);
	if (manifest.files.some(file => !tracked.has(file.path))) throw new Error(`Untracked runtime assets in ${title}`);
	const delivered = new Set(manifest.files.map(file => file.path));
	const sourceFiles = [...manifest.files];
	const add = (name, data) => {
		const hash = crypto.createHash('sha256').update(data).digest('hex').slice(0, 16);
		const resource = delivery(name, `source/${hash}.bin`, data);
		fs.mkdirSync(path.join(stage, 'source'), {recursive: true});
		fs.writeFileSync(path.join(stage, resource.file.url), resource.bytes);
		sourceFiles.push({...resource.file, startup: false});
	};
	for (const name of sourcePaths) {
		if (!delivered.has(name)) add(name, fs.readFileSync(path.join(source, ...name.split('/'))));
	}
	if (!tracked.has('LICENSE')) throw new Error(`Missing license: ${title}`);
	add('SOURCE.txt', Buffer.from(`${sourceURL}\n`));
	fs.writeFileSync(path.join(stage, 'source-manifest.json'), JSON.stringify({...manifest, files: sourceFiles}, null, 2) + '\n');
}

for (const {title, source, commit, sourceURL} of checkouts) {
	if (!fs.existsSync(path.join(source, 'init.lua'))) throw new Error(`Missing generated init.lua: ${title}`);
	const id = title.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
	if (!id || games.some(game => game.id === id)) throw new Error(`Invalid or duplicate ID: ${title}`);
	const stage = fs.mkdtempSync(path.join(root, 'build/gallery-game-'));
	execFileSync(process.execPath, ['Projects/xmake/tools/web/package_web_game.mjs', source, stage], {cwd: root, stdio: 'inherit', env: {...process.env, DORA_WEB_GAME_PROFILE: 'dora-preset', DORA_WEB_EAGER_GAME_ASSETS: '1', DORA_WEB_GALLERY_PACKAGE: '1'}});
	const manifestData = fs.readFileSync(path.join(stage, 'dora-web-manifest.json'));
	const revision = crypto.createHash('sha256').update(manifestData).digest('hex').slice(0,16);
	const target = `games/${id}/${revision}`;
	const manifest = JSON.parse(manifestData);
	const cover = manifest.files.find(file => /(?:banner|cover)\.(?:jpg|png)$/i.test(file.path));
	const remix = editorDefaults.get(id) ?? {
		editorFile: editorEntries.find(entry => manifest.files.some(file => file.path === entry)),
		zhTitle: title,
	};
	if (!remix.editorFile) throw new Error(`Missing editable entry for ${title}`);
	git(source, 'cat-file', '-e', `${commit}:${remix.editorFile}`);
	const banner = path.join(source, 'Image/banner.jpg');
	fs.mkdirSync(path.join(output, 'games', id), {recursive: true});
	if (fs.existsSync(banner)) fs.copyFileSync(banner, path.join(output, 'games', id, 'cover.jpg'));
	const game = {id, title, commit, manifest: `${target}/dora-web-manifest.json`, cover: cover ? `${target}/${cover.url}` : null, source: sourceURL, remix};
	if (sharedProjects.has(id)) {
		writeSourceManifest(stage, source, title, manifest, sourceURL);
		game.sourceManifest = `${target}/source-manifest.json`;
	} else {
		run('git', ['archive', '--format=zip', '--output', path.join(output, 'games', id, 'source.zip'),
			`--add-virtual-file=SOURCE.txt:${sourceURL}\n`,
			commit, '--', '.', ':(exclude).*'], source);
	}
	fs.renameSync(stage, path.join(output, target));
	games.push(game);
}
if (!games.length) throw new Error('No games found');
fs.copyFileSync(path.join(checkouts[0].source, 'LICENSE'), path.join(output, 'LICENSE-Dora-Demo'));
const catalog = {version: 1, player: `${player}/`, engineCommit: git(root, 'rev-parse', 'HEAD'), games};
fs.writeFileSync(path.join(output, 'catalog.json.tmp'), JSON.stringify(catalog, null, 2)+'\n');
fs.renameSync(path.join(output, 'catalog.json.tmp'), path.join(output, 'catalog.json'));
fs.mkdirSync(path.dirname(destination), {recursive: true});
fs.rmSync(destination, {recursive: true, force: true});
fs.renameSync(output, destination);
galleryPublished = true;
console.log(`Gallery ready: ${games.length} games, one player. ${destination}`);
