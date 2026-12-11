// @preview-file off clear
import { Content, GodotNode, Path, Log, sleep } from 'Dora';
import { checkGodotFile } from 'Agent/Tool/GodotCheck';
import type { BuildMessage } from 'Agent/Tool/Build';

export const GODOT_RUNTIME_VERSION = '4.7.2';
const activeProjects = new Set<string>();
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

// Import missing Godot asset caches (.godot/imported) before validating
// sources, so preload() in .gd/.tscn files can resolve. Repositories often
// don't commit the import caches; the whole-project prepare API fills them
// in-place when its dest files are missing. Waits with a bounded deadline and
// only logs on failure - validation proceeds either way.
function prepareGodotAssets(project: string): void {
	if (GodotNode === undefined || typeof GodotNode.importProjectAsync !== 'function') return;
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
	if (!needPrepare) return;
	Log('Info', `Importing missing Godot assets for ${project}`);
	let prepDone: string | undefined;
	const [ok, prepErr] = pcall(GodotNode.importProjectAsync, GodotNode, project, (available: boolean, text: string) => {
		prepDone = text ?? (available ? 'ok' : 'unavailable');
	});
	if (!ok) {
		Log('Error', `Godot project prepare failed: ${prepErr}`);
		return;
	}
	const deadline = os.time() + 1800;
	while (prepDone === undefined && os.time() < deadline) sleep(0.05);
	Log('Info', `Godot project prepared: ${prepDone ?? 'timed out'}`);
}

// Build uses exactly the same bundled runtime compiler as live editor checks.
// Imported asset generation is separate; it is not silently delegated to an
// installed editor or reported as successful by this static validation pass.
export async function buildGodotProject(project: string, cancelled?: () => boolean): Promise<GodotBuildResult> {
	project = Path.getPath(Path(project, 'project.godot'));
	const file = Path(project, 'project.godot');
	const completed: BuildMessage[] = [];
	const finish = (result: BuildMessage): GodotBuildResult => ({ ...result, messages: result.success ? completed : [...completed, result] });
	if (activeProjects.has(project)) return finish({ success: false, file, failureKind: 'tool', message: 'A Godot build is already running for this project.' });
	activeProjects.add(project);
	try {
		const [format] = string.match(Content.load(file) ?? '', 'config_version%s*=%s*(%d+)');
		if (format !== '5') {
			// Repositories may contain legacy Godot 3 sub-projects that get swept
			// into the build; skip them instead of failing the whole build (the
			// Godot 4 runtime cannot run them either way).
			Log('Info', `Skipping non-Godot-4 project (config_version=${format}): ${project}`);
			return finish({ success: true, file, message: `Skipped non-Godot-4 project (config_version=${format}).` });
		}
		const main = Content.load(file) ?? '';
		if (main.split('\n').some(line => line.trim().startsWith('config/features') && line.includes('"C#"'))
			|| Content.glob(project, ['**/*.gdextension', '!**/.*/**', '!**/node_modules/**']).length > 0)
			return finish({ success: false, file, message: 'Dora Godot projects do not support C#/Mono or native GDExtension sidecars.' });
		prepareGodotAssets(project);
		for (const relative of ['project.godot', ...Content.glob(project, ['**/*.gd', '**/*.tscn', '**/*.tres', '**/*.gdshader', '**/*.gdshaderinc', '!**/.*/**', '!**/node_modules/**', '!**/build/**', '!**/dist/**',
			// Editor addons are not loaded or compiled in exported Godot games;
			// checking them with the runtime (no editor classes) caused false
			// build failures (e.g. "Could not find type EditorSettings").
			'!**/addons/**'])]) {
			if (cancelled?.() === true) return finish({ success: false, file, interrupted: true, failureKind: 'tool', message: 'Godot build canceled.' });
			const target = Path(project, relative);
			const content = Content.load(target);
			if (content === undefined) return finish({ success: false, file: target, message: 'Cannot read Godot source file.' });
			const checked = await checkGodotFile(project, target, content, false);
			if (checked.skipped) return finish({ success: false, file: target, failureKind: 'tool', message: 'Godot check was superseded by a newer editor request; retry the build.' });
			if (!checked.success) return finish({ success: false, file: target,
				failureKind: checked.info?.some(item => item[0] === 'tool') ? 'tool' : undefined,
				message: checked.info !== undefined && checked.info.length > 0
					? checked.info.map(item => `res://${Path.getRelative(item[1], project)}:${item[2]}:${item[3]}: ${item[4]}`).join('\n')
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
