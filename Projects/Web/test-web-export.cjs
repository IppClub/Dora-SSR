// node test-web-export.cjs <extracted-web-package> [uniform ...]
// Requires Playwright. Set DORA_TEST_CHROME to exercise an installed browser.
const assert = require("node:assert/strict");
const fs = require("node:fs");
const http = require("node:http");
const path = require("node:path");
const {pathToFileURL} = require("node:url");
const {createHash} = require("node:crypto");
const {chromium} = require("playwright");

const root = path.resolve(process.argv[2]);
const uniforms = process.argv.slice(3);
const read = name => fs.readFileSync(path.join(root, name));
const offline = fs.existsSync(path.join(root, "html-loader.js"));
const mime = {".html": "text/html", ".js": "text/javascript", ".json": "application/json",
	".png": "image/png", ".wasm": "application/wasm"};
if (fs.existsSync(path.join(root, "runtime.json"))) {
	const metadata = JSON.parse(read("runtime.json"));
	for (const [name, expected] of Object.entries(metadata.files)) {
		assert.ok(path.resolve(root, name).startsWith(root + path.sep));
		const bytes = read(name);
		assert.equal(bytes.length, expected.size, name);
		assert.equal(createHash("sha256").update(bytes).digest("hex"), expected.sha256, name);
	}
}
const server = http.createServer((req, res) => {
	const file = path.resolve(root, "." + decodeURIComponent(new URL(req.url, "http://localhost").pathname));
	if (!file.startsWith(root + path.sep) || !fs.statSync(file, {throwIfNoEntry: false})?.isFile()) {
		res.writeHead(404).end();
		return;
	}
	const body = fs.readFileSync(file);
	res.writeHead(200, {"Content-Type": mime[path.extname(file)] || "application/octet-stream", "Content-Length": body.length});
	res.end(body);
});

(async () => {
	const browser = await chromium.launch(process.env.DORA_TEST_CHROME
		? {executablePath: process.env.DORA_TEST_CHROME} : {channel: "chrome"});
	try {
		let url = pathToFileURL(path.join(root, "index.html")).href;
		if (!offline) {
			await new Promise(resolve => server.listen(0, "127.0.0.1", resolve));
			url = "http://127.0.0.1:" + server.address().port + "/index.html";
		}
		const page = await browser.newPage({viewport: {width: 540, height: 850}});
		const errors = [];
		page.on("pageerror", error => errors.push(error.message));
		page.on("response", response => {
			const url = new URL(response.url());
			if (url.hostname === "127.0.0.1" && url.pathname !== "/favicon.ico" && response.status() >= 400)
				errors.push(response.status() + " " + url.pathname);
		});
		await page.addInitScript(() => {
			window.progressLog = [];
			new MutationObserver(() => {
				const value = document.querySelector("#progress-bar")?.getAttribute("aria-valuenow");
				if (value != null && +value !== progressLog.at(-1)) progressLog.push(+value);
			}).observe(document, {attributes: true, subtree: true, attributeFilter: ["aria-valuenow"]});
			// Observe real driver calls. A declaration alone cannot prove a value
			// reached the first linked program, or that it was non-zero.
			const api = WebGL2RenderingContext.prototype;
			const names = new WeakMap();
			window.uploads = new Set();
			const lookup = api.getUniformLocation;
			api.getUniformLocation = function(program, name) {
				const loc = lookup.call(this, program, name);
				if (loc) names.set(loc, name);
				return loc;
			};
			for (const kind of ["uniform4f", "uniform4fv"]) {
				const send = api[kind];
				api[kind] = function(location, ...args) {
					const name = names.get(location);
					const offset = args[1] || 0;
					const values = kind === "uniform4f" ? args : args[0].subarray(offset, offset + 4);
					if (name && values.some(v => Number.isFinite(v) && v !== 0)) uploads.add(name);
					return send.call(this, location, ...args);
				};
			}
		});
		await page.goto(url);
		await page.waitForFunction(() => ["running", "faulted"].includes(document.documentElement.dataset.doraState));
		assert.equal(await page.locator("html").getAttribute("data-dora-state"), "running", await page.locator("body").innerText());
		await page.waitForFunction(list => list.every(name => uploads.has(name)), uniforms, {timeout: 8000});
		await page.waitForTimeout(800);
		const stats = await page.evaluate(() => {
			const requests = [...performance.getEntriesByType("navigation"), ...performance.getEntriesByType("resource")];
			const common = requests.filter(r => !new URL(r.name).pathname.includes("/assets/"))
				.reduce((sum, r) => sum + r.encodedBodySize, 0);
			return {common, progress: progressLog, uniforms: [...uploads]};
		});
		assert.equal(stats.progress.at(-1), 100);
		assert.ok(stats.progress.every((v, i, a) => !i || v >= a[i - 1]), "Progress regressed");
		assert.deepEqual(errors, []);
		if (!offline) assert.ok(stats.common > 0 && stats.common < 5000000, "2D budget exceeded: " + stats.common);
		console.log(JSON.stringify({format: offline ? "html" : "http", common: offline ? undefined : stats.common, uniforms: stats.uniforms}));
	} finally {
		await browser.close();
		if (server.listening) server.close();
	}
})().catch(error => { console.error(error); process.exitCode = 1; });
