import assert from 'node:assert/strict';
import {readFile} from 'node:fs/promises';
import {fileURLToPath} from 'node:url';
import ts from 'typescript';
import {loadAgentTsModule} from './load-agent-ts-module.mjs';

const agentRoot = new URL('../../../Assets/Script/Lib/Agent/', import.meta.url);
const {LLM_PROVIDER_PRESETS} = await loadAgentTsModule(fileURLToPath(new URL('Config/ProviderPresets.ts', agentRoot)));
const {getProviderRequestHeaders} = await loadAgentTsModule(fileURLToPath(new URL('Config/ProviderProfiles.ts', agentRoot)));
const preset = LLM_PROVIDER_PRESETS.find(item => item.id === 'opencode-go');
assert.ok(preset);
assert.equal(preset.model, 'deepseek-v4.1-flash');
assert.equal(preset.contextWindow, 1_000_000);
assert.equal(JSON.parse(preset.customOptions).auxiliaryOptions.thinking.type, 'disabled');

// Exercise the production transport with a fake HTTP boundary; no API key or network required.
const source = await readFile(new URL('Utils.ts', agentRoot), 'utf8');
const ast = ts.createSourceFile('Utils.ts', source, ts.ScriptTarget.Latest, true);
const transport = ast.statements.find(statement => ts.isVariableStatement(statement)
	&& statement.declarationList.declarations.some(item => item.name.getText(ast) === 'postLLM'));
assert.ok(transport);
const {outputText} = ts.transpileModule(transport.getText(ast), {
	compilerOptions: {target: ts.ScriptTarget.ES2022, module: ts.ModuleKind.CommonJS},
});
const requests = [];
let identity = 0;
const postLLM = new Function('getProviderRequestHeaders', 'HttpClient', 'Director', 'once',
	'createLocalToolCallId', 'createStudioModelRequestId', 'safeStableJsonEncode', 'emit',
	'LLM_STREAM_TIMEOUT', 'LLM_TIMEOUT', `${outputText}; return postLLM;`)(
	getProviderRequestHeaders,
	{post(url, headers, body, timeout, ...callbacks) {
		requests.push({url, headers, body: JSON.parse(body)});
		callbacks.at(-1)('{}');
		return requests.length;
	}},
	{systemScheduler: {schedule(callback) { if (callback.once) callback.once(); }}},
	callback => ({once: callback}),
	() => `generated-${++identity}`, () => 'studio-request',
	value => [JSON.stringify(value)], () => {}, 600, 600,
);
const messages = [{role: 'user', content: 'Write a function.'}];
const config = {...preset, apiKey: 'test-key', requestSessionId: 'dora-session-42'};
await postLLM(messages, config, {}, true, () => false);
await postLLM(messages, config, {}, false);
for (const request of requests) {
	assert.ok(request.headers.includes('x-opencode-session: dora-session-42'));
	assert.ok(request.headers.some(header => header.startsWith('User-Agent: DoraSSR')));
	assert.ok(request.headers.includes('Authorization: Bearer test-key'));
	assert.equal(request.body.requestSessionId, undefined);
	assert.equal(request.body.model, preset.model);
}
assert.equal(requests[0].body.stream, true);
assert.equal(requests[1].body.stream, false);

// Editing the model keeps the Go transport and its conversation identity.
await postLLM(messages, {...config, model: 'glm-5.3'}, {}, false);
assert.equal(requests.at(-1).body.model, 'glm-5.3');
assert.ok(requests.at(-1).headers.includes('x-opencode-session: dora-session-42'));

const standalone = {...config, requestSessionId: undefined};
await postLLM(messages, standalone, {}, false);
await postLLM(messages, standalone, {}, false);
assert.equal(identity, 1, 'A runtime config allocates its fallback identity only once');
assert.deepEqual(requests.at(-1).headers, requests.at(-2).headers);

for (const url of [
	'https://api.deepseek.com/v1/chat/completions',
	'https://opencode.ai/inference/openai/v1/chat/completions',
	'https://opencode.ai.evil.example/inference/go/openai/v1/chat/completions',
]) {
	assert.deepEqual(getProviderRequestHeaders(url, 'session'), []);
}
assert.deepEqual(getProviderRequestHeaders(`${preset.url}/`, 'session'),
	getProviderRequestHeaders(preset.url, 'session'));
await postLLM(messages, {...config, studioGateway: true}, {}, false);
assert.ok(requests.at(-1).headers.includes('X-Studio-Model-Request-Id: studio-request'));
assert.ok(!requests.at(-1).headers.some(header => header.startsWith('x-opencode-session:')));
console.log('OpenCode Go preset and request transport checks passed.');
