// node verify-web-uniforms.cjs <xmake Web Player directory>
// Requires Playwright and Chrome. No production game or server is needed.
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const {createHash} = require("node:crypto");
const {chromium} = require("playwright");

const root = path.resolve(process.argv[2]);
const manifest = JSON.parse(fs.readFileSync(path.join(root, "dora-web-manifest.json")));
const logo = manifest.files.find(file => file.path === "Image/logo.png");
assert.ok(logo, "Expected the xmake Web Player bootstrap package");
const assets = new Map();
function add(name, bytes) {
	const sha256 = createHash("sha256").update(bytes).digest("hex");
	const url = "assets/" + sha256 + "/" + name;
	assets.set(url, bytes);
	return {path: name, url, sha256, startup: true, size: bytes.length};
}
manifest.files = [
	add("Image/logo.png", fs.readFileSync(path.join(root, logo.url))),
	add("init.lua", Buffer.from(`
local Dora = require("Dora")
local sprite = Dora.Sprite("Image/logo.png")
local effect = Dora.SpriteEffect("builtin:vs_sprite", "Shader/fs_probe.sc")
local pass = effect:get(1)
pass:set("u_probe", 0.25, 1, 1, 1)
pass:set("u_palette", 0.5, 0, 0, 0)
sprite.effect = effect
sprite:addTo(Dora.Director.entry)
local tick = 0
sprite:schedule(function()
	tick = tick + 1
	if tick == 10 then pass:remove("u_probe") end
	if tick == 20 then pass:set("u_probe", 0.75, 1, 1, 1) end
	return false
end)
`)),
	add("Shader/varying.def.sc", Buffer.from("vec4 v_color0 : COLOR0;\nvec2 v_texcoord0 : TEXCOORD0;\n")),
	add("Shader/fs_probe.sc", Buffer.from(`$input v_color0, v_texcoord0
#include <bgfx_shader.sh>
SAMPLER2D(s_texColor, 0);
vec4 helper(vec4 c) { return c; }
uniform highp vec4 u_palette[(2+1)], u_probe;
void main() {
	gl_FragColor = helper(texture2D(s_texColor, v_texcoord0)) * v_color0
		* (u_probe + u_palette[0] + u_palette[2]);
}
`))
];
assets.set("dora-web-manifest.json", Buffer.from(JSON.stringify(manifest)));

(async () => {
	const browser = await chromium.launch(process.env.DORA_TEST_CHROME
		? {executablePath: process.env.DORA_TEST_CHROME} : {channel: "chrome"});
	try {
		const page = await browser.newPage();
		const errors = [];
		page.on("pageerror", error => errors.push(error.message));
		await page.route("http://localhost/**", route => {
			const name = new URL(route.request().url()).pathname.slice(1) || "index.html";
			const file = path.resolve(root, name);
			if (assets.has(name)) return route.fulfill({body: assets.get(name)});
			if (!file.startsWith(root + path.sep) || !fs.statSync(file, {throwIfNoEntry: false})?.isFile()) {
				return route.fulfill({status: 404});
			}
			return route.fulfill({path: file});
		});
		await page.addInitScript(() => {
			const api = WebGL2RenderingContext.prototype;
			window.samples = [];
			for (const name of ["drawElements", "drawElementsInstanced"]) {
				const draw = api[name];
				api[name] = function(...args) {
					const program = this.getParameter(this.CURRENT_PROGRAM);
					const probe = program && this.getUniformLocation(program, "u_probe");
					if (probe && window.samples.length < 120) {
						const palette = this.getUniformLocation(program, "u_palette[0]");
						window.samples.push([this.getUniform(program, probe)[0], this.getUniform(program, palette)[0]]);
					}
					return draw.apply(this, args);
				};
			}
		});
		await page.goto("http://localhost/");
		await page.waitForFunction(() => samples.length >= 30, null, {timeout: 15000});
		const samples = await page.evaluate(() => window.samples);
		assert.deepEqual(errors, []);
		assert.deepEqual(samples[0], [0.25, 0.5], "Failed to bind the first draw");
		assert.ok(samples.some(([a, b]) => a === 0.75 && b === 0.5), "Failed to bind the replacement handle");
		console.log("WebGL first draw, array expression and handle recreation passed");
	} finally {
		await browser.close();
	}
})().catch(error => { console.error(error); process.exitCode = 1; });
