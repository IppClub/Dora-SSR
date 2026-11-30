import {isProjectPath, validateSnapshot, type ProjectSnapshot} from '@dora-studio/contracts';
import {compileAgentTypeScriptWorker} from './agent-tool-build';
import {compileAgentScriptWorker} from './agent-tool-script-build';

/** The editor owns the same-origin compiler Workers. Only project data crosses
 * the Agent's isolated frame; the requested source is never run in the editor. */
export function compileStaticAgentFile(kind:'ts'|'script', snapshot:ProjectSnapshot, path:string, signal:AbortSignal) {
  if (validateSnapshot(snapshot).length || !isProjectPath(path) || snapshot.entry !== path) {
    throw new Error('Invalid local Agent compiler input');
  }
  if (kind === 'ts' && /\.tsx?$/.test(path) && !path.endsWith('.d.ts')) {
    return compileAgentTypeScriptWorker(snapshot,path,signal);
  }
  if (kind === 'script' && /\.(lua|tl|yarn)$/.test(path) && !path.endsWith('.d.tl')) {
    return compileAgentScriptWorker(snapshot,path,signal);
  }
  throw new Error('Invalid local Agent compiler target');
}
