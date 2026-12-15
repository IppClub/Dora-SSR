// @preview-file off clear
import { App, Content, Director, GodotNode, Path, Log } from 'Dora';
import { checkGodotFile } from 'Agent/Tool/GodotCheck';
import type { BuildMessage } from 'Agent/Tool/Build';
import { safeJsonDecode } from 'Agent/Utils';

export const GODOT_RUNTIME_VERSION = '4.7.2';
const activeProjects = new Set<string>();
type PreparedGodotAssets = { project: string; error?: never } | { project?: never; error: string };
const pendingImports = new Map<string, { result?: PreparedGodotAssets }>();
export type GodotBuildResult = BuildMessage & { messages: BuildMessage[] };

export function findGodotProject(workDir: string, target: string): string | undefined {
	workDir = Path.getPath(Path(workDir, 'project.godot'));
	target = Path(target);
	let dir = Content.isdir(target) ? Path.getPath(Path(target, 'project.godot')) : Path.getPath(target);
	while (dir === workDir || dir.startsWith(`${workDir}/`)) {
		if (Content.exist(Path(dir, 'project.godot'))) return dir;
		if (dir === workDir) break;
		const parent = Path.getPath(dir);
		if (parent === dir) break;
		dir = parent;
	}
	return undefined;
}

// The importer prepares a project copy with its own asset cache.
function prepareGodotAssets(project: string, cancelled?: () => boolean): Promise<PreparedGodotAssets | undefined> {
	if (GodotNode === undefined || typeof GodotNode.importProjectAsync !== 'function') return Promise.resolve({ project });
	let needPrepare = false;
	for (const imp of Content.glob(project, ['**/*.import', '!**/.*/**', '!**/node_modules/**'])) {
		const body = Content.load(Path(project, imp));
		if (typeof body !== 'string') continue;
		const [source] = string.match(body, 'source_file%s*=%s*"res://([^"]+)"');
		for (const [dest] of string.gmatch(body, '"res://([^"]+)"')) {
			if (dest !== source && !Content.exist(Path(project, dest))) {
				needPrepare = true;
				break;
			}
		}
		if (needPrepare) break;
	}
	if (!needPrepare) return Promise.resolve({ project });
	let request = pendingImports.get(project);
	if (request === undefined) {
		const pending: { result?: PreparedGodotAssets } = {};
		request = pending;
		pendingImports.set(project, pending);
		Log('Info', `Importing missing Godot assets for ${project}`);
		const [ok, error] = pcall(GodotNode.importProjectAsync, GodotNode, project, (available: boolean, text: string) => {
			pendingImports.delete(project);
			const [decoded] = safeJsonDecode(text);
			const report = decoded as { success?: boolean; project?: string; message?: string } | undefined;
			if (available && type(report) === 'table' && report?.success === true && typeof report.project === 'string') {
				pending.result = { project: report.project };
			} else {
				pending.result = { error: type(report) === 'table' ? report?.message ?? text : text };
			}
		});
		if (!ok) {
			pendingImports.delete(project);
			return Promise.resolve({ error: tostring(error) });
		}
	}
	// Let Dora advance the importer between polls. A canceled build releases
	// its waiter while an immediate retry can still join the native request.
	const pending = request;
	const deadline = App.runningTime + 1800;
	return new Promise(resolve => {
		Director.systemScheduler.schedule(() => {
			if (cancelled?.() === true) { resolve(undefined); return true; }
			if (pending.result !== undefined) { resolve(pending.result); return true; }
			if (App.runningTime >= deadline) { resolve({ error: 'Godot project import timed out.' }); return true; }
			return false;
		});
	});
}

// Build uses exactly the same bundled runtime compiler as live editor checks.
export async function buildGodotProject(project: string, cancelled?: () => boolean): Promise<GodotBuildResult> {
	project = Path.getPath(Path(project, 'project.godot'));
	const file = Path(project, 'project.godot');
	const completed: BuildMessage[] = [];
	const finish = (result: BuildMessage): GodotBuildResult => ({ ...result, messages: result.success ? completed : [...completed, result] });
	const interrupted = () => finish({ success: false, file, interrupted: true, failureKind: 'tool', message: 'Godot build canceled.' });
	if (activeProjects.has(project)) return finish({ success: false, file, failureKind: 'tool', message: 'A Godot build is already running for this project.' });
	activeProjects.add(project);
	try {
		if (cancelled?.() === true) return interrupted();
		const main = Content.load(file);
		if (main === undefined) return finish({ success: false, file, message: 'Cannot read Godot project file.' });
		const [format] = string.match(main, 'config_version%s*=%s*(%d+)');
		if (format === undefined) return finish({ success: false, file, message: 'Missing config_version in project.godot. Dora builds require Godot 4 (config_version=5).' });
		if (format !== '5') {
			// Repositories may contain legacy Godot 3 sub-projects that get swept
			// into the build; skip them instead of failing the whole build (the
			// Godot 4 runtime cannot run them either way).
			Log('Info', `Skipping non-Godot-4 project (config_version=${format}): ${project}`);
			return finish({ success: true, file, message: `Skipped non-Godot-4 project (config_version=${format}).` });
		}
		if (main.split('\n').some(line => line.trim().startsWith('config/features') && line.includes('"C#"'))
			|| Content.glob(project, ['**/*.gdextension', '!**/.*/**', '!**/node_modules/**']).length > 0)
			return finish({ success: false, file, message: 'Dora Godot projects do not support C#/Mono or native GDExtension sidecars.' });
		const prepared = await prepareGodotAssets(project, cancelled);
		if (prepared === undefined || cancelled?.() === true) return interrupted();
		if (prepared.error !== undefined) return finish({ success: false, file, failureKind: 'tool', message: `Godot project import failed: ${prepared.error}` });
		for (const relative of ['project.godot', ...Content.glob(project, ['**/*.gd', '**/*.tscn', '**/*.tres', '**/*.gdshader', '**/*.gdshaderinc', '!**/.*/**', '!**/node_modules/**', '!**/build/**', '!**/dist/**',
			// Editor addons are not loaded or compiled in exported Godot games;
			// checking them with the runtime (no editor classes) caused false
			// build failures (e.g. "Could not find type EditorSettings").
			'!**/addons/**'])]) {
			if (cancelled?.() === true) return interrupted();
			const target = Path(project, relative);
			const content = Content.load(target);
			if (content === undefined) return finish({ success: false, file: target, message: 'Cannot read Godot source file.' });
			const checked = await checkGodotFile(prepared.project, Path(prepared.project, relative), content, false);
			if (cancelled?.() === true) return interrupted();
			if (checked.skipped) return finish({ success: false, file: target, failureKind: 'tool', message: 'Godot check was superseded by a newer editor request; retry the build.' });
			if (!checked.success) return finish({ success: false, file: target,
				failureKind: checked.info?.some(item => item[0] === 'tool') ? 'tool' : undefined,
				message: checked.info !== undefined && checked.info.length > 0
					? checked.info.map(item => `res://${Path.getRelative(item[1], prepared.project)}:${item[2]}:${item[3]}: ${item[4]}`).join('\n')
					: 'Embedded Godot compiler check failed.' });
			completed.push({ success: true, file: target, message: 'Godot validation passed (bundled runtime).' });
			// User-visible build output must not be filtered by Agent debug levels.
			Log('Info', `Built Godot ${Path(Path.getFilename(project), relative)}`);
		}
		return finish({ success: true, file, message: `${completed.length} Godot file(s) passed validation.` });
	} finally {
		activeProjects.delete(project);
	}
}
