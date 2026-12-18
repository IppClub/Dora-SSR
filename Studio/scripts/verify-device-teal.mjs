import assert from 'node:assert/strict';
import createModule from '../packages/agent-contracts/dist/teal/compiler.mjs';
import { createTealCompiler } from '../packages/agent-contracts/src/teal-compiler.js';
import { readDeclarations } from './compiler-resources.mjs';

const calls = {
  Capture: 'openAudio()',
  MotionSensor: 'open("gyroscope")',
  Crypto: 'hmacSha256("key", "bytes")',
  Codec: 'encodeJpeg("", 1, 1)',
};
for (const language of ['en', 'zh-Hans']) {
  for (const target of ['native', 'web']) {
    const declarations = await readDeclarations(target, language, 'tl');
    const sources = {
      'main.tl': 'local ids: {integer} = Dora.Controller:getIds()\nlocal texture = Dora.Texture2D.fromRgba("", 1, 1)',
      'session.tl': 'local c = Dora.Capture\nif c then local a: c.AudioSession = c.openAudio(); a:close() end',
    };
    for (const [name, call] of Object.entries(calls)) {
      sources[name + '-field.tl'] = `Dora.${name}.${call}`;
      sources[name + '-import.tl'] = `local api = require("${name}")\napi.${call}`;
    }
    const snapshot = { version: 1, projectId: 'devices', revision: 0, entry: 'main.tl',
      files: Object.entries(sources).map(([path, text]) => ({ path, kind: 'text', text })) };
    const compiler = await createTealCompiler(snapshot, declarations, createModule);
    try {
      for (const { path } of snapshot.files) {
        const result = compiler.compile(snapshot.projectId, path);
        const expected = target === 'native' || path === 'main.tl';
        assert.equal(result.success, expected, `${language}/${target}/${path}: ${result.message}`);
        if (!expected) assert.match(result.message, /invalid key|module not found|could not find module/i);
      }
    } finally {
      compiler.dispose();
    }
  }
}
console.log('Native and Web Teal device declarations passed.');
