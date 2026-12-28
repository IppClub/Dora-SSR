const path = require("path");
const { spawnSync } = require("child_process");

const doraDoraDir = process.cwd();

function getPnpmCommand() {
	return "pnpm";
}

function mergeNodeOptions(extraOption) {
	const current = process.env.NODE_OPTIONS || "";
	if (!extraOption) return current;
	if (current.includes(extraOption)) return current;
	return current ? `${current} ${extraOption}` : extraOption;
}

function run(command, args, options = {}) {
	const result = spawnSync(command, args, {
		cwd: doraDoraDir,
		stdio: "inherit",
		shell: options.shell ?? true,
		env: options.env || process.env,
	});
	if (result.error) throw result.error;
	if (result.status !== 0) process.exit(result.status || 1);
}

const pnpmCmd = getPnpmCommand();
const buildEnv = { ...process.env };

if (!process.argv.includes("--frontend-only")) {
	run(process.execPath, [path.join("scripts", "prepare-web-runtime.mjs")], { shell: false });
	// Vite copies the entire public directory. Refresh an existing optional
	// player too, so a new engine never ships a stale second runtime.
	if (process.env.DORA_WEB_INCLUDE_2D === "1" || require("fs").existsSync("public/web-player-2d")) {
		run(process.execPath, [path.join("scripts", "prepare-web-runtime.mjs"), "--2d"], { shell: false });
	}
} else {
	console.log("Frontend-only build: reusing the prepared Web Player runtime.");
}
run(process.execPath, [path.join("scripts", "build-studio-compiler.cjs")], { shell: false });

// Apply a higher memory setting in a cross-platform way.
buildEnv.NODE_OPTIONS = mergeNodeOptions("--max-old-space-size=8192");

run(pnpmCmd, ["exec", "vite", "build"], { env: buildEnv });
run(process.execPath, [path.join("scripts", "minify-javascript-codes.js")], { shell: false });
run(process.execPath, [path.join("scripts", "version-heavy-assets.js")], { shell: false });
run(process.execPath, [path.join("scripts", "sync-build-to-assets.js")], { shell: false });

// Keep the Vite output usable by standard preview servers; distribution assets
// store only gzip when it saves space. Dora negotiates/decompresses on demand.
run(process.execPath, [path.join("scripts", "precompress-assets.mjs"), path.join("..", "..", "Assets", "www")], { shell: false });
