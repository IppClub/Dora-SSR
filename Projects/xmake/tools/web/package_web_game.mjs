import crypto from "node:crypto";
import fs from "node:fs";
import path from "node:path";
import {projectFileAllowed, projectPathIsSafe} from "./project_export_policy.mjs";
import {delivery} from "./web_delivery.mjs";

const {projectFiles} = JSON.parse(fs.readFileSync(new URL("../../../../Assets/Script/Dev/ExportPolicy.json", import.meta.url), "utf8"));

const inputDir = path.resolve(process.argv[2] || "");
const outputDir = path.resolve(process.argv[3] || "");
const entry = process.argv[4] || "init.lua";
const profile = process.env.DORA_WEB_GAME_PROFILE || "dora-preset";
const eagerAssetsValue = process.env.DORA_WEB_EAGER_GAME_ASSETS;
if (eagerAssetsValue !== undefined && eagerAssetsValue !== "0" && eagerAssetsValue !== "1") {
	throw new Error("DORA_WEB_EAGER_GAME_ASSETS must be 0 or 1");
}
const eagerAssets = eagerAssetsValue === undefined ? profile === "dora-preset" : eagerAssetsValue === "1";
const gallery = process.env.DORA_WEB_GALLERY_PACKAGE === "1";
const startupFile = "WebStartup.txt";
const maxFiles = 4096;
const maxFileSize = 64 * 1024 * 1024;
const maxTotalSize = 256 * 1024 * 1024;

if (!process.argv[2] || !process.argv[3]) {
	throw new Error("usage: package_web_game.mjs <input-dir> <output-dir> [entry]");
}
if (!fs.statSync(inputDir, { throwIfNoEntry: false })?.isDirectory()) {
	throw new Error(`game input directory does not exist: ${inputDir}`);
}

// Static hosts such as Gitee Pages do not serve common license/readme names,
// even after a content hash is inserted before the extension. These files are
// package metadata, not runtime assets, so keep them out of the game manifest.
function isPackageMetadata(relativePath) {
	return /^(?:license|fontlog|readme|copying|notice)(?:\.|$)/i.test(path.posix.basename(relativePath));
}

function collectFiles(directory, prefix = "", insideGodotCache = false) {
	const files = [];
	for (const item of fs.readdirSync(directory, { withFileTypes: true }).sort((a, b) => a.name.localeCompare(b.name))) {
		const godotCache = insideGodotCache || (process.env.DORA_WEB_INCLUDE_GODOT_CACHE === "1" && item.name === ".godot"
			&& fs.existsSync(path.join(directory, "project.godot")));
		const relativePath = prefix ? `${prefix}/${item.name}` : item.name;
		if (!projectPathIsSafe(relativePath)) throw new Error(`unsafe game path: ${JSON.stringify(relativePath)}`);
		if (!projectFileAllowed(relativePath, projectFiles, godotCache)) continue;
		const sourcePath = path.join(directory, item.name);
		if (item.isSymbolicLink()) throw new Error(`symbolic links are not supported: ${relativePath}`);
		if (item.isDirectory()) files.push(...collectFiles(sourcePath, relativePath, godotCache));
		else if (item.isFile() && !isPackageMetadata(relativePath) && (!gallery || relativePath !== startupFile)) {
			files.push({ path: relativePath, sourcePath });
		}
	}
	return files;
}

const files = collectFiles(inputDir);
if (files.length === 0 || files.length > maxFiles) throw new Error(`invalid game file count: ${files.length}`);
if (!files.some((file) => file.path === entry)) throw new Error(`game entry is missing: ${entry}`);

let startupPaths;
if (gallery && fs.existsSync(path.join(inputDir, startupFile))) {
	startupPaths = new Set([entry]);
	for (const line of fs.readFileSync(path.join(inputDir, startupFile), "utf8").split(/\r?\n/)) {
		const rule = line.trim();
		if (!rule || rule.startsWith("#")) continue;
		if (rule === "*") {
			for (const file of files) startupPaths.add(file.path);
			continue;
		}
		const exclude = rule.startsWith("!");
		const pattern = exclude ? rule.slice(1) : rule;
		if (exclude && pattern === entry) throw new Error(`${startupFile} cannot exclude the entry script`);
		const matches = files.filter(({path: name}) => rule === "*.lua"
			? !name.includes("/") && name.endsWith(".lua")
			: name === pattern);
		if (!matches.length) throw new Error(`${startupFile} refers to a missing game path: ${rule}`);
		for (const {path: name} of matches) {
			if (exclude) startupPaths.delete(name);
			else startupPaths.add(name);
		}
	}
}

fs.mkdirSync(path.join(outputDir, "assets"), { recursive: true });
let totalSize = 0;
const manifestFiles = files.map((file) => {
	const data = fs.readFileSync(file.sourcePath);
	if (data.byteLength > maxFileSize) throw new Error(`game file is too large: ${file.path}`);
	totalSize += data.byteLength;
	if (totalSize > maxTotalSize) throw new Error("game files exceed the total size limit");
	const sha256 = crypto.createHash("sha256").update(data).digest("hex");
	const extension = path.posix.extname(file.path);
	const basename = extension ? file.path.slice(0, -extension.length) : file.path;
	const outputPath = `assets/${basename}.${sha256.slice(0, 12)}${extension}`;
	const packed = delivery(file.path, outputPath, data, gallery && extension.toLowerCase() === ".glb");
	const destination = path.join(outputDir, ...packed.file.url.split("/"));
	fs.mkdirSync(path.dirname(destination), { recursive: true });
	fs.writeFileSync(destination, packed.bytes);
	return {
		...packed.file,
		startup: startupPaths ? startupPaths.has(file.path) : eagerAssets || file.path === entry
	};
});

const manifest = {
	format: "dora-web-game",
	version: 1,
	engineVersion: "1.10.4",
	profile,
	entry,
	files: manifestFiles
};
const manifestPath = path.join(outputDir, "dora-web-manifest.json");
const temporaryPath = `${manifestPath}.tmp`;
fs.writeFileSync(temporaryPath, `${JSON.stringify(manifest, null, 2)}\n`);
fs.renameSync(temporaryPath, manifestPath);
console.log(`[INFO] Packaged ${files.length} game files (${totalSize} B): ${manifestPath}`);
