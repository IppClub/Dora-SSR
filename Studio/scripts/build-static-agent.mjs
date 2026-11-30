import {execFileSync} from 'node:child_process';
import {createHash} from 'node:crypto';
import {mkdir, readFile, writeFile} from 'node:fs/promises';
import {join} from 'node:path';
import {fileURLToPath} from 'node:url';
import {build} from 'esbuild';
import {createAgentHostSnapshot} from './agent-host-snapshot.mjs';
import '../../Projects/Web/web-package.js';

// Python is part of the managed Emscripten build. Deflate the Studio ZIP's
// text entries so the Agent can load both documentation languages in one request.
const deflateArchive = `
import io, sys, zipfile
with zipfile.ZipFile(io.BytesIO(sys.stdin.buffer.read())) as source:
    with zipfile.ZipFile(sys.stdout.buffer, 'w') as result:
        for file in source.infolist():
            result.writestr(file, source.read(file), compress_type=zipfile.ZIP_DEFLATED)
`;

export async function buildStaticAgent(engineDirectory, outputDirectory, engineVersion, python) {
  const json = async name => JSON.parse(await readFile(join(engineDirectory, name), 'utf8'));
  const features = await json('dora-web-features.json');
  if (features.studioAgentHost !== true || features.activeProfile !== 'dora-preset' ||
      features.modules.threads !== false || features.modules.crossOriginIsolationRequired !== false ||
      features.modules.godotNode !== false || (await json('dora-web-manifest.json')).engineVersion !== engineVersion) {
    throw new Error('The website needs a dedicated single-threaded, Godot-free Agent host matching the gallery engine version');
  }
  await mkdir(outputDirectory, {recursive:true});
  const files = {};
  const save = async (name, bytes) => {
    files[name] = {size:bytes.length, sha256:createHash('sha256').update(bytes).digest('hex')};
    await writeFile(join(outputDirectory, name), bytes);
  };
  for (const name of ['dora-player-runtime.js','dora-player-runtime.wasm','dora-player-runtime.data']) {
    const bytes = await readFile(join(engineDirectory, name));
    if (!bytes.length || (name.endsWith('.wasm') && !WebAssembly.validate(bytes)) ||
        (name.endsWith('.js') && !bytes.includes('_dora_web_agent_request'))) {
      throw new Error(`Invalid Agent host artifact: ${name}`);
    }
    await save(name, bytes);
  }
  // Only projectRoot and title are serialized into the fixed Lua bootstrap.
  // Browser sessions supply their actual bindings privately over a MessagePort.
  const {manifest, files: support} = await createAgentHostSnapshot({
    version:1, parentOrigin:'https://studio.invalid', accountId:'local', projectId:'local',
    generation:'static', projectRoot:'/user/studio-project', title:'',
  }, {engineVersion});
  async function saveArchive(name, manifest, contents) {
    const archive = globalThis.DoraWebPackage.createArchive([
      {path:'manifest.json', data:Buffer.from(JSON.stringify(manifest))},
      ...contents.map(({path, bytes}) => ({path, data:bytes})),
    ]);
    const zip = execFileSync(python, ['-c',deflateArchive], {input:archive, maxBuffer:archive.length + 65536});
    await save(name,zip);
  }
  await saveArchive('support.zip',manifest,support);

  // Share the WASM engine, but the compiler gets only its adapters and entry.
  const adapters = new Set(['StudioAgentYueBuild.lua','StudioAgentXmlBuild.lua','Utils.lua']);
  const compilerFiles = support.filter(file=>adapters.has(file.path));
  const entry = await readFile(new URL('../packages/runtime-web/StudioProjectBuild.lua',import.meta.url));
  const compilerManifest = {...manifest,files:[
    ...manifest.files.filter(file=>adapters.has(file.path)),
    {path:'init.lua',url:'host-files/init.lua',size:entry.length,sha256:createHash('sha256').update(entry).digest('hex'),startup:true},
  ]};
  await saveArchive('compiler.zip',compilerManifest,[...compilerFiles,{path:'init.lua',bytes:entry}]);

  const page = await build({
    entryPoints:[fileURLToPath(new URL('../apps/web/src/static-agent-host-page.ts', import.meta.url))],
    bundle:true, platform:'browser', format:'iife', target:'es2022', minify:true, write:false,
  });
  const template = await readFile(new URL('../packages/runtime-web/static-agent-host.html', import.meta.url), 'utf8');
  const marker = '<!-- AGENT_HOST_SCRIPT -->';
  if (!template.includes(marker)) throw new Error('Missing static Agent host script placeholder');
  const script = page.outputFiles[0].text.replace(/<\/script/gi, '<\\/script');
  await save('static.html', Buffer.from(template.replace(marker, () => `<script>${script}</script>`)));
  await writeFile(join(outputDirectory, 'assets.json'), JSON.stringify({version:1, engineVersion, files}));
  console.log(`Packaged static Agent with ${support.length} trusted files and the script compiler with ${compilerFiles.length} adapters/libraries`);
}
