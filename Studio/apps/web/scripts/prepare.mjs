import { cp, mkdir, readFile, readdir, writeFile } from 'node:fs/promises';
import { build } from 'esbuild';
import {fileURLToPath} from 'node:url';
import { readStudioCompilerResources, studioCompilerResourcesPath } from '../../../scripts/compiler-resources.mjs';
const target = new URL('../.generated/', import.meta.url);
await mkdir(target, { recursive: true });
await cp(new URL('../../../../Projects/Web/web-package.js', import.meta.url), new URL('web-package.js', target));
await cp(new URL('../../../packages/compiler-web/dist/browser/', import.meta.url), new URL('compiler/', target), { recursive: true });
await cp(new URL('../../../../Assets/Script/Lib/Dora/en/', import.meta.url), new URL('declarations/', target), { recursive: true });
await cp(new URL('../../../../Assets/Script/Lib/lualib_bundle.lua', import.meta.url), new URL('declarations/lualib_bundle.lua', target));
await writeFile(new URL(studioCompilerResourcesPath, target), await readStudioCompilerResources());
await cp(new URL('../../../../Docs/static/img/site/logo.svg', import.meta.url), new URL('dora-symbol.svg', target));
const tealTarget = new URL('teal/', target);
await mkdir(tealTarget, {recursive:true});
for (const name of ['worker.mjs', 'compiler.mjs', 'Lua-LICENSE']) await cp(new URL(`../../../packages/agent-contracts/dist/teal/${name}`, import.meta.url), new URL(name, tealTarget));
await build({stdin:{contents:`export {createTealWorkerBuild} from './teal-worker-client.js'; export {compileTealProject} from './teal-project.js';`,
  resolveDir:new URL('../../../packages/agent-contracts/dist/', import.meta.url).pathname},bundle:true,format:'esm',platform:'browser',outfile:new URL('api.js',tealTarget).pathname});
const tealDeclarations = [];
async function collectTeal(directory, prefix = '') {
  for (const entry of await readdir(directory, {withFileTypes:true})) {
    if (entry.isDirectory()) await collectTeal(new URL(entry.name + '/', directory), prefix + entry.name + '/');
    else if (entry.name.endsWith('.d.tl')) tealDeclarations.push({path:prefix + entry.name,kind:'text',text:await readFile(new URL(entry.name,directory),'utf8')});
  }
}
await collectTeal(new URL('../../../../Assets/Script/Lib/Dora/en/', import.meta.url));
await writeFile(new URL('declarations.json',tealTarget), JSON.stringify(tealDeclarations));
const yarnTarget=new URL('yarn/',target);
await mkdir(yarnTarget,{recursive:true});
for(const name of ['worker.mjs','compiler.mjs','YarnFlow-LICENSE','YueParser-LICENSE','UTF8-LICENSE'])await cp(new URL(`../../../packages/agent-contracts/dist/yarn/${name}`,import.meta.url),new URL(name,yarnTarget));

if (process.env.VITE_STUDIO_STATIC === 'true') {
  const compiled = await build({entryPoints:[fileURLToPath(new URL('../src/runtime-entry.ts', import.meta.url))],
    bundle:true, format:'iife', platform:'browser', target:'es2022', minify:true, write:false,
    define:{__STUDIO_ENGINE_BUILD__:JSON.stringify(process.env.VITE_DORA_ENGINE_BUILD ?? ''),
      __STUDIO_ENGINE_VERSION__:JSON.stringify(process.env.VITE_STUDIO_PLAYER_VERSION ?? '')}});
  const template = await readFile(new URL('../src/static-player.html', import.meta.url), 'utf8');
  const bridge = compiled.outputFiles[0].text.replace(/<\/script/gi, '<\\/script');
  await writeFile(new URL('static-player.html', target), template.replace('<!-- STATIC_RUNTIME_BRIDGE -->', () => `<script>${bridge}</script>`));
}
