// Reuse the gallery Player and its xmake-managed SDK for the static Studio build.
import {execFileSync} from 'node:child_process';
import {readFileSync, renameSync} from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';

const root = fileURLToPath(new URL('../../', import.meta.url));
const docs = path.join(root, 'Docs');
const studio = path.join(root, 'Studio');
const gallery = path.join(docs, 'static/play');
const {player, games} = JSON.parse(readFileSync(path.join(gallery, 'catalog.json'), 'utf8'));
const hostOutput = path.resolve(root, process.env.STUDIO_STATIC_AGENT_ENGINE_DIR || 'build/static-studio-agent-player');
const xmake = process.env.DORA_XMAKE || 'xmake';

if (process.argv[2] !== '--with-sdk') {
  if (!process.env.STUDIO_STATIC_AGENT_ENGINE_DIR) {
    execFileSync(xmake, ['web', `--jobs=${process.env.DORA_WEB_JOBS || '8'}`], {
      cwd: root, stdio: 'inherit', env: {...process.env,
        DORA_WEB_BUILD_DIR: path.join(root, 'build/static-studio-agent'),
        DORA_WEB_PACKAGE_DIR: path.join(root, 'build/static-studio-agent-probe'),
        DORA_WEB_PLAYER_PACKAGE_DIR: hostOutput,
        DORA_WEB_STUDIO_AGENT_HOST:'1', DORA_WEB_BUILD_ENGINE:'1', DORA_WEB_LINK_PLAYER:'1',
        DORA_WEB_GODOT:'0', DORA_WEB_PTHREADS:'0', DORA_WEB_BUILD_LOVE_PROBE:'0',
        DORA_WEB_BUILD_LOVE_PTHREAD_PLAYER:'0', DORA_WEB_PROFILE:'dora-preset', DORA_WEB_FEATURE_MUSIC:'ON',
      },
    });
  }
  const engineBuild = path.resolve(root, process.env.DORA_WEB_BUILD_DIR || 'build/web');
  execFileSync(xmake, [
    'lua', 'Projects/xmake/tools/studio.lua', process.execPath, fileURLToPath(import.meta.url), '--with-sdk',
  ], {cwd: root, stdio: 'inherit', env: {...process.env, XMAKE_CONFIGDIR: path.join(engineBuild, '.xmake-config')}});
} else {
  const {engineVersion} = JSON.parse(readFileSync(path.join(gallery, games[0].manifest), 'utf8'));
  if (!/^\d+\.\d+\.\d+$/.test(engineVersion)) throw new Error('Missing gallery engine version');
  const pnpm = process.platform === 'win32' ? 'pnpm.cmd' : 'pnpm';
  const options = {cwd: studio, stdio: 'inherit', shell: process.platform === 'win32', env: {
    ...process.env,
    VITE_STUDIO_STATIC: 'true',
    VITE_DORA_ENGINE_BUILD: path.basename(player),
    VITE_STUDIO_PLAYER_VERSION: engineVersion,
    STUDIO_COMPILER_RUNTIME_DIR: path.join(gallery, player),
  }};
  execFileSync(pnpm, ['--filter', '@dora-studio/web^...', 'run', 'build'], options);
  const base = process.env.GITEE === undefined ? '/studio/' : '/Dora-SSR/studio/';
  const output = path.join(docs, 'static/studio');
  execFileSync(pnpm, ['--filter', '@dora-studio/web', 'run', 'build', '--base', base,
    '--outDir', output, '--emptyOutDir'], options);
  // Docusaurus supplies the localized /studio/ page and its site navigation.
  renameSync(path.join(output, 'index.html'), path.join(output, 'app.html'));
  // The web build prepares the Teal and Yarn workers also used by the Agent host.
  execFileSync(pnpm, ['run', 'build:agent-host'], options);
  const {buildStaticAgent} = await import('../../Studio/scripts/build-static-agent.mjs');
  await buildStaticAgent(hostOutput, path.join(output, 'agent-host'), engineVersion, process.env.EMSDK_PYTHON);
}
