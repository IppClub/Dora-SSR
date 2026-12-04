// Real Chromium input against the actual FileTree component; no engine files are changed.
import assert from 'node:assert/strict';
import { build } from 'esbuild';
import { spawn } from 'node:child_process';
import { existsSync } from 'node:fs';
import { mkdtemp, readFile, rm } from 'node:fs/promises';
import { createServer } from 'node:http';
import { tmpdir } from 'node:os';
import { join, dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const project = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const chrome = process.env.DORA_PERF_CHROME ?? [
	'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
	'C:/Program Files/Google/Chrome/Application/chrome.exe',
	'/usr/bin/chromium', '/usr/bin/google-chrome',
	'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
].find(path => existsSync(path));
assert.ok(chrome, 'Set DORA_PERF_CHROME to a Chromium executable');
const temporary = await mkdtemp(join(tmpdir(), 'dora-tree-drag-'));
const delay = ms => new Promise(resolve => setTimeout(resolve, ms));
let browser, socket, server;
try {
	await build({
		absWorkingDir: project, bundle: true, write: true,
		outfile: join(temporary, 'test.js'), format: 'iife', jsx: 'automatic',
		loader: { '.png': 'dataurl', '.svg': 'dataurl' },
		stdin: { resolveDir: join(project, 'src'), loader: 'tsx', contents: `
import React, {useState} from 'react';
import {createRoot} from 'react-dom/client';
import i18n from 'i18next';
import {initReactI18next} from 'react-i18next';
import FileTree from './FileTree';
i18n.use(initReactI18next).init({lng:'en',resources:{en:{translation:{}}}});
const data = [{key:'root',title:'Workspace',root:true,dir:true,children:
 Array.from({length:100},(_,i)=>({key:i===0?'item0.ts':'item'+i,title:'Project '+i,dir:false,builtin:i===5}))}];
function Test() {
 const [checked,setChecked]=useState([]), [mode,setMode]=useState(true);
 const [expanded,setExpanded]=useState(['root']), [target,setTarget]=useState(null);
 window.fixture={checked, mode, setMode, setChecked, setTarget};
 return <div style={{width:340,height:400}}><FileTree treeData={data}
 expandedKeys={expanded} selectedKeys={[]} checkedKeys={checked} multiSelectMode={mode}
 batchTargetMode={target} scrollRequest={0} resizing={false} onCheck={setChecked}
 onSelect={()=>{}} onToggleMultiSelect={()=>setMode(!mode)} onExpand={setExpanded}
 onBatchAction={()=>{}} onBatchTarget={()=>{}} onCancelBatchTarget={()=>setTarget(null)}
 onMenuClick={()=>{}} loadData={async()=>{}} onDrop={()=>{}} /></div>;
}
createRoot(document.getElementById('root')).render(<Test/>);
` },
	});
	server = createServer(async (req, res) => {
		res.setHeader('Content-Type', req.url === '/test.js' ? 'text/javascript' : 'text/html');
		res.end(req.url === '/test.js' ? await readFile(join(temporary, 'test.js'))
			: '<html><body><div id="root"></div><script src="/test.js"></script></body></html>');
	});
	await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
	browser = spawn(chrome, ['--headless=new', '--disable-gpu', '--no-first-run',
		'--remote-debugging-port=0', `--user-data-dir=${join(temporary, 'profile')}`, 'about:blank'], { windowsHide: true, stdio: 'ignore' });
	const portFile = join(temporary, 'profile', 'DevToolsActivePort');
	for (let i = 0; !existsSync(portFile) && i < 200; i++) await delay(100);
	const port = (await readFile(portFile, 'utf8')).split('\n')[0];
	const target = await (await fetch(`http://127.0.0.1:${port}/json/new?about:blank`, {method:'PUT'})).json();
	socket = new WebSocket(target.webSocketDebuggerUrl);
	await new Promise((resolve, reject) => { socket.onopen = resolve; socket.onerror = reject; });
	let sequence = 0;
	const pending = new Map();
	socket.onmessage = event => {
		const message = JSON.parse(event.data);
		if (!message.id) return;
		const call = pending.get(message.id);
		pending.delete(message.id);
		if (message.error) call.reject(new Error(message.error.message)); else call.resolve(message.result);
	};
	const send = (method, params = {}) => new Promise((resolve, reject) => {
		const id = ++sequence;
		pending.set(id, {resolve,reject});
		socket.send(JSON.stringify({id,method,params}));
	});
	const evaluate = async expression => {
		const result = await send('Runtime.evaluate', {expression, returnByValue:true, awaitPromise:true});
		if (result.exceptionDetails) throw new Error(result.exceptionDetails.exception?.description ?? result.exceptionDetails.text);
		return result.result.value;
	};
	await send('Page.navigate', {url:`http://127.0.0.1:${server.address().port}`});
	for (let i=0;i<200;i++) {
		if (await evaluate('!!window.fixture && !!document.querySelector("[data-selection-key=item8]")')) break;
		await delay(100);
	}
	assert.equal(await evaluate('!!window.fixture'), true, 'Fixture mounted');
	const point = key => evaluate(`(()=>{const r=document.querySelector('[data-selection-key="${key}"]').getBoundingClientRect();return {x:r.left+20,y:r.top+r.height/2}})()`);
	const input = (type, p, buttons = 1) => send('Input.dispatchMouseEvent', {type,...p,button:'left',buttons,clickCount:1});
	const drag = async (from, to, hold = 0) => {
		await input('mousePressed', from);
		await input('mouseMoved', to);
		if (hold) await delay(hold);
		await input('mouseReleased', to, 0);
		await delay(80);
	};
	const checked = () => evaluate('window.fixture.checked');
	const icon = await evaluate(`(()=>{const r=document.querySelector('[data-selection-key="item0.ts"]').closest('.ant-tree-treenode').querySelector('img').getBoundingClientRect();return {x:r.left+r.width/2,y:r.top+r.height/2}})()`);
	await drag(icon,await point('item3'));
	assert.deepEqual(await checked(),['item0.ts','item1','item2','item3']);
	console.log('PASS: dragging from a file image icon selects rows instead of native image dragging');
	await evaluate('window.fixture.setChecked([])'); await delay(50);
	await drag(await point('item0.ts'), await point('item8'));
	assert.deepEqual(await checked(), ['item0.ts','item1','item2','item3','item4','item6','item7','item8']);
	console.log('PASS: fast drag fills intermediate rows, skips builtin, preserves selection after release');
	await drag(await point('item8'), await point('item0.ts'));
	assert.deepEqual(await checked(), []);
	console.log('PASS: dragging from checked row continuously deselects');
	const first = await point('item1');
	await input('mousePressed',first); await input('mouseReleased',first,0); await delay(80);
	assert.deepEqual(await checked(), ['item1']);
	console.log('PASS: ordinary click toggles once');
	const checkbox = await evaluate(`(()=>{const r=document.querySelector('[data-selection-key="item2"]').closest('.ant-tree-treenode').querySelector('.ant-tree-checkbox').getBoundingClientRect();return {x:r.left+r.width/2,y:r.top+r.height/2}})()`);
	await drag(checkbox, await point('item4'));
	assert.deepEqual(await checked(), ['item1','item2','item3','item4']);
	console.log('PASS: checkbox-origin drag preserves earlier selections');
	await evaluate('window.fixture.setChecked([])'); await delay(50);
	await drag(await point('root'),await point('item3'));
	assert.deepEqual(await checked(),[]);
	console.log('PASS: root row cannot start selection');
	await evaluate('window.fixture.setChecked([])'); await delay(50);
	const bottom = await evaluate('(()=>{const r=document.querySelector(".ant-tree-list-holder").getBoundingClientRect();return {x:r.left+100,y:r.bottom-2}})()');
	await drag(await point('item0.ts'), bottom, 1400);
	const selected = await checked();
	assert.ok(selected.length > 20, `Cross-screen selected ${selected.length}`);
	const highest = Math.max(...selected.map(key=>parseInt(key.slice(4),10)));
	assert.equal(selected.length, highest, 'Every crossed row except builtin is selected');
	assert.ok(await evaluate('document.querySelector(".ant-tree-list-holder").scrollTop > 0'));
	console.log(`PASS: automatic scroll selects ${selected.length} rows without gaps`);
	const stopped = await evaluate('document.querySelector(".ant-tree-list-holder").scrollTop');
	await delay(150);
	assert.equal(await evaluate('document.querySelector(".ant-tree-list-holder").scrollTop'),stopped);
	console.log('PASS: scrolling stops on release');
	await evaluate('window.fixture.setChecked([])'); await delay(50);
	const lastVisible = await evaluate(`(()=>{const h=document.querySelector('.ant-tree-list-holder').getBoundingClientRect();const rows=[...document.querySelectorAll('[data-selection-key]')].filter(n=>{const r=n.getBoundingClientRect();return r.top>=h.top && r.bottom<h.bottom});const r=rows.at(-1).getBoundingClientRect();return {x:r.left+20,y:r.top+r.height/2}})()`);
	const top = await evaluate('(()=>{const r=document.querySelector(".ant-tree-list-holder").getBoundingClientRect();return {x:r.left+100,y:r.top+2}})()');
	await drag(lastVisible,top,1600);
	assert.ok((await checked()).includes('item0.ts'));
	assert.equal(await evaluate('document.querySelector(".ant-tree-list-holder").scrollTop'),0);
	console.log('PASS: upward edge scroll selects back to the first project');
	await evaluate('window.fixture.setChecked([])'); await delay(50);
	await drag(await point('item0.ts'), {x:500,y:250});
	const outside = await checked();
	await input('mouseMoved',await point('item4'),0); await delay(100);
	assert.deepEqual(await checked(),outside);
	console.log('PASS: releasing outside the sidebar ends the gesture');
	await evaluate('window.fixture.setChecked([])'); await delay(50);
	await send('Emulation.setTouchEmulationEnabled',{enabled:true,maxTouchPoints:1});
	const touch = await point('item1');
	await send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[touch]});
	await send('Input.dispatchTouchEvent',{type:'touchMove',touchPoints:[{x:touch.x,y:touch.y+80}]});
	await send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});
	await delay(100);
	assert.deepEqual(await checked(),[]);
	await send('Emulation.setTouchEmulationEnabled',{enabled:false});
	console.log('PASS: touch swipe does not enter mouse selection');
	await evaluate('document.querySelector(".ant-tree-list-holder").scrollTop=0; window.fixture.setChecked([])'); await delay(150);
	await input('mousePressed', await point('item0.ts'));
	await input('mouseMoved', await point('item3')); await delay(50);
	await evaluate('window.fixture.setMode(false)'); await delay(50);
	const before = await checked();
	await input('mouseMoved', bottom); await delay(150); await input('mouseReleased',bottom,0);
	assert.deepEqual(await checked(),before);
	console.log('PASS: leaving multi-select cancels active gesture');
	await evaluate('window.fixture.setMode(true);window.fixture.setTarget("copy");window.fixture.setChecked([])'); await delay(80);
	await drag(await point('item0.ts'),await point('item3'));
	assert.deepEqual(await checked(),[]);
	console.log('PASS: batch target mode does not paint selections');
} finally {
	socket?.close();
	if (browser && browser.exitCode === null) {
		const exited = new Promise(resolve => browser.once('exit',resolve));
		browser.kill();
		await exited;
	}
	if (server) await new Promise(resolve => server.close(resolve));
	await rm(temporary,{recursive:true,force:true,maxRetries:10,retryDelay:100});
}
