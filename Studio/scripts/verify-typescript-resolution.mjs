import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import { build } from 'esbuild';
import { readDeclarations, readStudioCompilerResources } from './compiler-resources.mjs';

const studio = fileURLToPath(new URL('../', import.meta.url));
const { outputFiles } = await build({
  stdin: {
    contents: `
      export { compile, COMPILER_VERSION } from './packages/compiler-web/src/worker.mjs';
      export { compileSnapshot, doraCompilerOptions } from './packages/compiler/src/index.ts';
      export { Transpiler, LuaTarget, LuaLibImportKind } from './packages/tstl/index.ts';
    `,
    resolveDir: studio,
  },
  bundle: true, write: false, platform: 'node', format: 'cjs', external: ['typescript', 'source-map'],
});
const module = { exports: {} };
const require = createRequire(new URL('../packages/tstl/package.json', import.meta.url));
new Function('module', 'exports', 'require', 'self', outputFiles[0].text)(module, module.exports, require, {});
const { compile, COMPILER_VERSION, compileSnapshot, doraCompilerOptions, Transpiler, LuaTarget, LuaLibImportKind } = module.exports;
const ts = require('typescript');
const assetPath = '/data/app/~~install-id/base.apk/assets';
const android = assetPath + '/Script/Lib/Dora/en';
const projectRoot = '/data/user/0/org.ippclub.dorassr/files/Project';
const loadNative = async language => (await readDeclarations('native', language, 'ts'))
  .map(({ path, text }) => ({ file: `${android}/${path}`, moduleName: path.slice(0, -5), content: text }));
const nativeDeclarations = await loadNative('en');
const nativeModuleConfig = JSON.parse(await readFile(
  new URL('../../Tools/dora-dora/config/compiler-runtime-modules.json', import.meta.url), 'utf8',
));
const nativeRuntimeModules = [...nativeModuleConfig.common, ...nativeModuleConfig.native, ...nativeModuleConfig.android, ...nativeModuleConfig.love];
const native = (entry, files, projectScriptRoot, bundled = [], runtimeModules = nativeRuntimeModules, declarations = nativeDeclarations) => compileSnapshot(ts, {
  projectScriptRoot,
  rootNames: [`${projectRoot}/${entry}`], projectRoot, defaultLibFileName: `${android}/Dora.d.ts`,
  files: [...declarations, ...bundled, ...Object.entries(files).map(([name, content]) => ({ file: `${projectRoot}/${name}`, content }))],
  options: doraCompilerOptions(ts, LuaTarget.Lua55, LuaLibImportKind.Require, runtimeModules, assetPath),
}, (program, emitHost, writeFile) => new Transpiler({ emitHost }).emit({ program, writeFile }).diagnostics);

const sharedApi = `import { App, Controller, Keyboard, Mouse, Texture2D } from "Dora";
export const ids: number[] = Controller.getIds();
export const theme: "dark" | "light" | "unknown" = App.systemTheme;
export const formFactor: string = App.deviceFormFactor;
export const keyboard: boolean = Keyboard.connected;
export const mouse: boolean = Mouse.connected;
export const updated: boolean | undefined = Texture2D.fromRgba("", 1, 1)?.update("");`;
const devices = ['Capture', 'Codec', 'Crypto', 'MotionSensor'];
const deviceImports = `import { ${devices.join(', ')} } from "Dora";`;
const deviceApi = deviceImports + `
const audio: Capture.AudioSession = Capture.openAudio(48000, 1);
const [phase, pcm] = audio.read();
audio.close();
export const inputs: string[] = Capture.audioDevices();
const [cameras, listError] = Capture.videoDevices();
const [video, videoError] = Capture.openVideo("back");
if (video) {
  const [rgba, width, height, videoTimestamp] = video.read();
  checkVideo(rgba, width, height, videoTimestamp);
  video.close();
}
export const jpeg: string | undefined = Codec.encodeJpeg("", 1, 1);
export const qr: string | undefined = Codec.decodeQR("", 1, 1);
Codec.encodeJpeg("", 1, 1, bytes => checkBytes(bytes));
Codec.decodeQR("", 1, 1, text => checkBytes(text));
Codec.decodeImage("", texture => texture?.update(""));
export const hash: string = Crypto.hmacSha256("", "");
const [motion, motionError] = MotionSensor.open("gyroscope");
if (motion) {
  const [x, y, z, motionTimestamp] = motion.read();
  checkMotion(x, y, z, motionTimestamp);
  motion.close();
}
declare function checkVideo(this: void, rgba: string | undefined, width: number | string, height: number | undefined, timestamp: number | undefined): void;
declare function checkMotion(this: void, x: number | undefined, y: number | string, z: number | undefined, timestamp: number | undefined): void;
declare function checkBytes(this: void, bytes: string | undefined): void;`;
for (const declarations of [nativeDeclarations, await loadNative('zh-Hans')]) {
  const result = native('main.ts', { 'main.ts': sharedApi + deviceApi }, undefined, [], nativeRuntimeModules, declarations);
  assert.deepEqual(result.diagnostics.map(d => ts.flattenDiagnosticMessageText(d.messageText, '\n')), []);
  const lua = result.output.get(projectRoot + '/main.lua').content;
  assert.match(lua, /Capture\.openAudio\(48000, 1\)/);
  assert.match(lua, /local phase, pcm = audio:read\(\)/);
  assert.match(lua, /local cameras, listError = Capture\.videoDevices\(\)/);
  assert.match(lua, /local rgba, width, height, videoTimestamp = video:read\(\)/);
  assert.match(lua, /local x, y, z, motionTimestamp = motion:read\(\)/);
  assert.match(lua, /Controller:getIds\(\)/);
}

const builtins = ['love', 'ImGui', 'nvg', 'DoraX', 'InputManager', 'Platformer', 'bit32', 'socket', 'socket.http', 'socket.url', 'ssl.https', 'mime', 'ltn12'];
const builtinSource = builtins.map((name, i) => `import * as module${i} from "${name}"; export const value${i} = module${i};`).join('\n');
const builtinResult = native('main.ts', {
  'main.ts': builtinSource,
  'DoraX.lua': 'return {}',
  'InputManager.lua': 'return {}',
});
assert.deepEqual(builtinResult.diagnostics, []);
const builtinLua = builtinResult.output.get(`${projectRoot}/main.lua`).content;
for (const name of builtins) assert.ok(builtinLua.includes(`require("${name}")`), name);
assert.ok(!builtinLua.includes('base.apk'));

const luaDependency = native('main.ts', {
  'main.ts': 'import hooks from "hooks"; export const value = hooks;',
  'hooks.d.ts': 'declare const hooks: number; export default hooks;',
  'hooks.lua': 'local DB = require("DB"); local thread = require("thread"); return 42;',
});
assert.deepEqual(luaDependency.diagnostics, []);
assert.ok(luaDependency.output.get(projectRoot + '/hooks.lua').content.includes('require("DB")'));
const doraArray = native('main.ts', {
  'main.ts': 'import {Node} from "Dora"; export const child = Node().children?.get(1);',
});
assert.deepEqual(doraArray.diagnostics, []);

const result = native('game/main.ts', {
  'game/main.ts': 'import {x} from "model"; import {y} from "pkg/config.local"; import {z} from "widget"; export const answer = x + y + z;',
  'game/model.ts': 'export const x = 1;',
  'model.lua': 'return { x = false }',
  'pkg/config.local.ts': 'export const y = 2;',
  'widget/index.ts': 'export const z = 3;',
});
assert.deepEqual(result.diagnostics, []);
const lua = result.output.get(`${projectRoot}/game/main.lua`).content;
assert.ok(lua.includes('require("game.model")'));
assert.ok(lua.includes('require("./pkg/config.local.lua")'));
assert.ok(lua.includes('require("widget.index")'));
assert.ok(result.output.has(`${projectRoot}/pkg/config.local.lua`));
assert.ok(!result.output.has(`${projectRoot}/model.lua`));
const missing = native('main.ts', { 'main.ts': 'import {x} from "pkg"; export const value = x;', 'pkg.d.ts': 'export const x: number;' });
assert.ok(missing.diagnostics.some(d => String(d.messageText).includes("Could not resolve lua source files for require path 'pkg'")));

const mountedDeclaration = {
  file: projectRoot + '/Mounted.d.ts',
  sourcePath: assetPath + '/Script/Lib/Mounted.d.ts',
  content: 'export const value: number;',
};
const mountedSource = { 'main.ts': 'import {value} from "Mounted"; export const result = value;' };
const mounted = native('main.ts', mountedSource, undefined, [mountedDeclaration]);
assert.deepEqual(mounted.diagnostics, []);
assert.ok(mounted.output.get(projectRoot + '/main.lua').content.includes('require("Mounted")'));
const untrustedMount = native('main.ts', mountedSource, undefined, [{
  ...mountedDeclaration, sourcePath: assetPath + '-other/Script/Lib/Mounted.d.ts',
}]);
assert.ok(untrustedMount.diagnostics.some(d => String(d.messageText).includes("require path 'Mounted'")));

const projectImplementation = native('main.ts', {
  ...mountedSource,
  'Mounted.ts': 'export const value = 42;',
}, undefined, [mountedDeclaration]);
assert.deepEqual(projectImplementation.diagnostics, []);
assert.ok(projectImplementation.output.get(projectRoot + '/Mounted.lua').content.includes('42'));

const suppliedAtRuntime = native('main.ts', {
  'main.ts': 'import hooks from "fixture.extension"; export const value = hooks;',
  'fixture.extension.d.ts': 'declare const hooks: number; export default hooks;',
}, undefined, [], [...nativeRuntimeModules, 'fixture.extension']);
assert.deepEqual(suppliedAtRuntime.diagnostics, []);
assert.ok(suppliedAtRuntime.output.get(projectRoot + '/main.lua').content.includes('require("fixture.extension")'));

const exportTemplate = native('main.ts', {
  'main.ts': 'import canExport from "dora.android_has_export_template"; export const value = canExport();',
  'dora.android_has_export_template.d.ts': 'export default function canExport(this: void): boolean;',
});
assert.deepEqual(exportTemplate.diagnostics, []);
assert.ok(exportTemplate.output.get(projectRoot + '/main.lua').content.includes('require("dora.android_has_export_template")'));

const desktopOnly = native('main.ts', {
  'main.ts': 'import process from "Process"; export const result = process;',
  'Process.d.ts': 'declare const process: unknown; export default process;',
});
assert.ok(desktopOnly.diagnostics.some(d => String(d.messageText).includes("Could not resolve lua source files for require path 'Process'")));

const grouped = native('main.ts', {
  'main.ts': 'import {value} from "fixture.grouped"; export const result = value;',
}, undefined, [{
  file: android + '/unrelated-file-name.d.ts',
  content: 'declare module "fixture.grouped" { export const value: number; }',
}]);
assert.deepEqual(grouped.diagnostics, []);
assert.ok(grouped.output.get(projectRoot + '/main.lua').content.includes('require("fixture.grouped")'));

for (const [name, expected] of [['thread.ts', './thread.lua'], ['game/thread.ts', 'game.thread']]) {
  const entry = name.startsWith('game/') ? 'game/main.ts' : 'main.ts';
  const shadowedRuntime = native(entry, {
    [entry]: 'import {value} from "thread"; export const result = value;',
    [name]: 'export const value = 42;',
  });
  assert.deepEqual(shadowedRuntime.diagnostics, []);
  assert.ok(shadowedRuntime.output.get(projectRoot + '/' + entry.replace('.ts', '.lua')).content.includes(`require("${expected}")`));
}

const scriptRoot = native('Test/main.ts', {
  'Test/main.ts': 'import {value} from "UIX"; export const result: number = value;',
  'Script/UIX.ts': 'export {value} from "widgets/value";',
  'Script/widgets/value.ts': 'export const value = 42;',
  'UIX.ts': 'export const value = "shadowed by Script";',
}, projectRoot + '/Script');
assert.deepEqual(scriptRoot.diagnostics, []);
assert.ok(scriptRoot.output.get(projectRoot + '/Test/main.lua').content.includes('require("UIX")'));
assert.ok(scriptRoot.output.get(projectRoot + '/Script/UIX.lua').content.includes('require("widgets.value")'));

const studioSources = {
  'main.ts': `import {React} from "DoraX"; import * as nvg from "nvg"; import * as love from "love";
import {x} from "pkg"; export const values = {React, nvg, love, x};`,
  'pkg.d.ts': 'export const x: number;',
  'pkg/init.lua': '-- Authored Lua\nreturn { x = 1 }\n',
};
const studioRequest = {
  type: 'compile', version: 1, sessionId: 'resolution', projectId: 'resolution', revision: 0,
  requestId: 'resolution', buildId: 'resolution', compilerVersion: COMPILER_VERSION, options: {},
  declarations: JSON.parse(await readStudioCompilerResources()),
  snapshot: {
    version: 1, projectId: 'resolution', revision: 0, entry: 'main.ts',
    files: Object.entries(studioSources).map(([path, text]) => ({ path, kind: 'text', text })),
  },
};
const localized = await readDeclarations('web', 'zh-Hans', 'ts');
const zhResources = studioRequest.declarations.map(file => localized.find(d => d.path === file.path) ?? file);
for (const declarations of [studioRequest.declarations, zhResources]) {
  const compileWeb = text => compile({
    ...studioRequest, declarations,
    snapshot: { ...studioRequest.snapshot, files: [{ path: 'main.ts', kind: 'text', text }] },
  });
  const shared = await compileWeb(sharedApi);
  assert.equal(shared.type, 'compiled', JSON.stringify(shared.diagnostics));
  const unavailable = await compileWeb(deviceImports + `export const modules = { ${devices.join(', ')} };`);
  assert.equal(unavailable.type, 'compileFailed');
  for (const name of devices) {
    assert.ok(unavailable.diagnostics.some(d => d.code === '2305' && d.message.includes(name)), name);
  }
}
const reply = await compile(studioRequest);
assert.equal(reply.type, 'compiled', JSON.stringify(reply.diagnostics));
assert.deepEqual(reply.diagnostics, []);
const artifact = new Map(reply.artifact.files.map(file => [file.path, file.text]));
assert.equal(artifact.get('pkg/init.lua'), studioSources['pkg/init.lua']);
for (const name of ['DoraX', 'nvg', 'love', 'pkg.init']) assert.ok(artifact.get('main.lua').includes(`require("${name}")`), name);
for (const [name, expected] of [['socket.http', 'compileFailed'], ['mime', 'compiled'], ['ltn12', 'compiled']]) {
  const result = await compile({
    ...studioRequest,
    snapshot: {
      ...studioRequest.snapshot,
      files: [{ path: 'main.ts', kind: 'text', text: `import * as mod from "${name}"; export const value = mod;` }],
    },
  });
  assert.equal(result.type, expected, JSON.stringify(result.diagnostics));
}
console.log('TypeScript module resolution and Studio Lua resources passed.');
