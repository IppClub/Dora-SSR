import {execFileSync} from 'node:child_process';
import {createRequire} from 'node:module';
import {dirname, resolve} from 'node:path';
import {fileURLToPath} from 'node:url';
import {shareSiteAssets} from './share-site-assets.mjs';

const siteDir = fileURLToPath(new URL('../', import.meta.url));
const require = createRequire(import.meta.url);
const cli = resolve(dirname(require.resolve('@docusaurus/core/package.json')), 'bin/docusaurus.mjs');
const args = process.argv.slice(2);
const fromArg = args.find(arg => arg.startsWith('--out-dir='))?.slice('--out-dir='.length);
const outIndex = args.indexOf('--out-dir');
const outDir = resolve(siteDir, fromArg ?? (outIndex < 0 ? 'build' : args[outIndex + 1]));
const fullSite = !args.some(arg => arg === '--dev' || arg === '--locale' || arg.startsWith('--locale=')
	|| arg.startsWith('-l') || arg === '--config' || arg.startsWith('--config='));

execFileSync(process.execPath, [cli, 'build', ...args], {
	cwd: siteDir,
	stdio: 'inherit',
	env: {...process.env, DORA_DOCS_SHARE_IMAGES: fullSite ? '1' : '0'},
});
if (fullSite) shareSiteAssets(outDir);
