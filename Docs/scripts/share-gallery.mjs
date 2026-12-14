import {existsSync, readFileSync, rmSync} from 'node:fs';
import {join} from 'node:path';

// Docusaurus copies static/play for every locale. Both localized pages fetch
// the same galleryBaseUrl, so retain each page but ship the games only once.
const shared = 'build/play';
const localized = 'build/zh-Hans/play';
const catalog = dir => join(dir, 'catalog.json');
if (existsSync(catalog(shared)) && existsSync(catalog(localized))) {
	if (!readFileSync(catalog(shared)).equals(readFileSync(catalog(localized)))) {
		throw new Error('Refusing to discard a different localized game catalog');
	}
	for (const name of ['games', 'player', 'catalog.json', 'LICENSE-Dora-Demo']) {
		if (!existsSync(join(shared, name))) throw new Error(`Missing shared gallery asset: ${name}`);
		rmSync(join(localized, name), {recursive: true, force: true});
	}
}
