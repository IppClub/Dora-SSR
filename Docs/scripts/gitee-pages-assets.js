import {createHash} from 'node:crypto';
import {existsSync, readFileSync, renameSync, writeFileSync} from 'node:fs';
import {dirname, join, posix} from 'node:path';

export const giteeResourceSuffix = '.bin';

function renameResource(directory, name) {
	const url = name + giteeResourceSuffix;
	renameSync(join(directory, name), join(directory, url));
	return url;
}

function prepareGallery(directory) {
	const catalogPath = join(directory, 'catalog.json');
	if (!existsSync(catalogPath)) return;
	const catalog = JSON.parse(readFileSync(catalogPath, 'utf8'));
	for (const game of catalog.games) {
		if (!game.sourceManifest) {
			const archive = `games/${game.id}/source.zip`;
			game.sourceArchive = renameResource(directory, archive);
		}

		const revision = posix.dirname(game.manifest);
		const manifestPath = join(directory, game.manifest);
		const manifest = JSON.parse(readFileSync(manifestPath, 'utf8'));
		const moved = new Map();
		for (const asset of manifest.files) {
			if (!/\.(txt|zip)$/i.test(asset.url)) continue;
			const url = renameResource(dirname(manifestPath), asset.url);
			moved.set(asset.url, url);
			asset.url = url;
		}
		if (!moved.size) continue;
		const data = JSON.stringify(manifest, null, 2) + '\n';
		const hash = createHash('sha256').update(data).digest('hex').slice(0, 16);
		const target = posix.join(posix.dirname(revision), hash);
		writeFileSync(manifestPath, data);
		if (game.sourceManifest?.startsWith(revision + '/')) {
			const sourcePath = join(directory, game.sourceManifest);
			const source = JSON.parse(readFileSync(sourcePath, 'utf8'));
			for (const asset of source.files) asset.url = moved.get(asset.url) ?? asset.url;
			writeFileSync(sourcePath, JSON.stringify(source, null, 2) + '\n');
			game.sourceManifest = target + game.sourceManifest.slice(revision.length);
		}
		renameSync(join(directory, revision), join(directory, target));
		game.manifest = posix.join(target, posix.basename(game.manifest));
		if (game.cover?.startsWith(revision + '/')) {
			game.cover = target + game.cover.slice(revision.length);
		}
	}
	writeFileSync(catalogPath, JSON.stringify(catalog, null, 2) + '\n');
}

function prepareStudio(directory) {
	const host = join(directory, 'agent-host');
	const indexPath = join(host, 'assets.json');
	if (existsSync(indexPath)) {
		const index = JSON.parse(readFileSync(indexPath, 'utf8'));
		for (const [name, record] of Object.entries(index.files)) {
			if (/\.(txt|zip)$/i.test(name)) record.url = renameResource(host, name);
		}
		writeFileSync(indexPath, JSON.stringify(index));
	}
	const compiler = join(directory, 'compiler');
	for (const license of ['LICENSE.typescript.txt', 'LICENSE.tstl.txt']) {
		if (existsSync(join(compiler, license))) renameResource(compiler, license);
	}
}

export default function giteePagesAssets() {
	return {
		name: 'gitee-pages-assets',
		postBuild({outDir}) {
			// Gitee Pages returns 404 for raw .txt and .zip URLs. Only change the
			// published filenames, keeping archive bytes and in-game paths intact.
			prepareGallery(join(outDir, 'play'));
			prepareStudio(join(outDir, 'studio'));
			renameResource(join(outDir, 'files'), 'resource-editors-demo.zip');
		},
	};
}
