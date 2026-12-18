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
      'main.tl': `local ids: {integer} = Dora.Controller:getIds()
local keyboard: boolean = Dora.Keyboard.connected
local mouse: boolean = Dora.Mouse.connected
local theme: string = Dora.App.systemTheme
local formFactor: string = Dora.App.deviceFormFactor
local Texture = require("Texture2D").Type
local texture = Dora.Texture2D.fromRgba("", 1, 1)
if texture is Texture then local updated: boolean = texture:update("") end`,
      'session.tl': `local c = Dora.Capture
if c then
  local audio: c.AudioSession = c.openAudio(48000, 1)
  local phase, pcm: string, string | nil = audio:read()
  audio:close()
end
local cameras, listError = c.videoDevices()
local camera, openError = c.openVideo("back")
if camera is c.VideoSession then
  local rgba, width, height, videoTs: string | nil, integer | string, integer | nil, integer | nil = camera:read()
  camera:close()
end`,
      'motion.tl': `local sensor = Dora.MotionSensor
local motion, reason = sensor.open("gyroscope")
if motion is sensor.Session then
  local x, y, z, motionTs: number | nil, number | string, number | nil, integer | nil = motion:read()
  motion:close()
end`,
      'codec.tl': `local codec = Dora.Codec
local jpeg: string | nil = codec.encodeJpeg("", 1, 1)
local qr: string | nil = codec.decodeQR("", 1, 1)
codec.encodeJpeg("", 1, 1, function(bytes: string | nil) end)
codec.decodeQR("", 1, 1, function(text: string | nil) end)
local Texture = require("Texture2D").Type
codec.decodeImage("", function(texture: Texture | nil) end)`,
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
