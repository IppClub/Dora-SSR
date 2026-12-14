import {existsSync, mkdirSync, readFileSync, readdirSync, renameSync, rmSync, statSync, writeFileSync} from 'node:fs';
import {join, sep} from 'node:path';

function sameFile(left, right) {
	const info = statSync(left, {throwIfNoEntry: false});
	return info?.isFile() && info.size === statSync(right).size
		&& readFileSync(left).equals(readFileSync(right));
}

function shareGallery(outDir) {
	// The locale pages use the same catalog and game URLs.
	const shared = join(outDir, 'play');
	const localized = join(outDir, 'zh-Hans/play');
	const catalog = dir => join(dir, 'catalog.json');
	if (!existsSync(catalog(localized))) return;
	if (!sameFile(catalog(shared), catalog(localized))) {
		throw new Error('Refusing to discard a different localized game catalog');
	}
	for (const name of ['games', 'player', 'catalog.json', 'LICENSE-Dora-Demo']) {
		if (!existsSync(join(shared, name))) throw new Error(`Missing shared gallery asset: ${name}`);
		rmSync(join(localized, name), {recursive: true, force: true});
	}
}

function shareStudio(outDir) {
	const shared = join(outDir, 'studio');
	const localized = join(outDir, 'zh-Hans/studio');
	if (!existsSync(join(shared, 'app.html')) || !existsSync(join(localized, 'app.html'))) return;

	const baseUrl = process.env.GITEE === undefined ? '/' : '/Dora-SSR/';
	function shareFiles(directory) {
		for (const entry of readdirSync(join(localized, directory), {withFileTypes: true})) {
			const relative = join(directory, entry.name);
			const copy = join(localized, relative);
			if (entry.isDirectory()) {
				shareFiles(relative);
				continue;
			}
			// This index page is the localized Docusaurus wrapper around Studio.
			if (!entry.isFile() || relative === 'index.html' || !sameFile(join(shared, relative), copy)) continue;
			if (entry.name.endsWith('.html')) {
				// Preserve old direct entry points, including query and fragment.
				const target = baseUrl + 'studio/' + relative.split(sep).map(encodeURIComponent).join('/');
				writeFileSync(copy, `<!doctype html><meta charset="utf-8"><title>Dora Studio</title>
<script>location.replace(${JSON.stringify(target)} + location.search + location.hash)</script>
<a href="${target}">Open Dora Studio</a>\n`);
			} else {
				rmSync(copy);
			}
		}
	}
	shareFiles('');
}

function shareBuiltImages(outDir) {
	// The image loader emits site-root URLs in both versions of the site.
	// Move localized artwork too, so images authored only in Chinese are kept.
	const shared = join(outDir, 'assets/images');
	const localized = join(outDir, 'zh-Hans/assets/images');
	if (!existsSync(localized)) return;
	mkdirSync(shared, {recursive: true});
	for (const entry of readdirSync(localized, {withFileTypes: true})) {
		if (!entry.isFile()) throw new Error(`Unexpected image build output: ${entry.name}`);
		const copy = join(localized, entry.name);
		const target = join(shared, entry.name);
		if (existsSync(target)) {
			if (!sameFile(target, copy)) throw new Error(`Image filename collision: ${entry.name}`);
			rmSync(copy);
		} else {
			renameSync(copy, target);
		}
	}
	rmSync(localized, {recursive: true});
}

export function shareSiteAssets(outDir) {
	shareGallery(outDir);
	shareStudio(outDir);
	shareBuiltImages(outDir);
}
