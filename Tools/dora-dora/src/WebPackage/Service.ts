import * as Service from '../Service';
import type {AndroidExportOptions} from './AndroidExportOptions';
import Info from '../Info';
import {downloadBlob} from './Download';
import {toUrlPath} from '../PathUtils';

const delay = (ms: number) => new Promise(resolve => setTimeout(resolve, ms));

// Only repeat requests that refer to the same export token or archive.
async function retryExportRequest<T>(request: () => Promise<T>, attempts = 4): Promise<T> {
  for (let attempt = 1; ; attempt++) {
    try {
      return await request();
    } catch (error) {
      const interrupted = error instanceof TypeError || error instanceof SyntaxError
        || (error instanceof DOMException && (error.name === 'AbortError' || error.name === 'TimeoutError'));
      if (!interrupted) throw error;
      if (attempt >= attempts) throw new Error('export.connectionLost');
      await delay(600 * 2 ** (attempt - 1));
    }
  }
}

async function requestWorkspaceFile(filename: string, writablePath: string, timeout = 120000): Promise<Response> {
  const relative = toUrlPath(Info.path.relative(writablePath, filename), Info.path);
  const url = Service.addr('/' + relative.split('/').map(encodeURIComponent).join('/'));
  const response = await fetch(url, {signal: AbortSignal.timeout(timeout)});
  if (!response.ok) throw new Error(`Download failed: ${response.status}`);
  return response;
}

export async function downloadWorkspaceFile(filename: string, writablePath: string, title: string) {
  downloadBlob(await (await requestWorkspaceFile(filename, writablePath)).blob(), title);
}

export async function packageDirectory(directory: string, writablePath: string, title: string, obfuscated: boolean) {
  const suffix = obfuscated ? '-obfuscated.zip' : '.zip';
  downloadBlob(await projectArchive(directory, writablePath, obfuscated), `${title}${suffix}`);
}

export class PreviewLimitError extends Error {}

export async function projectArchive(directory: string, writablePath: string, obfuscated = false, previewLimits?: Service.ZipRequest['previewLimits']) {
  const id = `${Date.now()}-${Math.random().toString(36).slice(2)}`;
  const zipFile = Info.path.join(writablePath, '.download', `export-${id}.zip`);
  try {
    const result = await Service.zip({path: directory, zipFile, obfuscated, previewLimits});
    if (result.limitExceeded) throw new PreviewLimitError();
    if (!result.success) throw new Error('export.failed');
    return await (await requestWorkspaceFile(zipFile, writablePath)).blob();
  } finally {
    await Service.deleteFile({path: zipFile}).catch(() => undefined);
  }
}

export interface AndroidDownloads {
  apk: Blob;
  store?: Blob;
  packageName: string;
  versionCode: number;
}

async function encodeKey(key: File) {
  if (key.size > 1024 * 1024) throw new Error('export.androidKeyInvalid');
  const bytes = new Uint8Array(await key.arrayBuffer());
  const parts: string[] = [];
  for (let offset = 0; offset < bytes.length; offset += 32768) {
    parts.push(String.fromCharCode(...bytes.subarray(offset, offset + 32768)));
  }
  return btoa(parts.join(''));
}

export async function packageGame(directory: string, writablePath: string, title: string, format: Service.GamePackageFormat, android?: AndroidExportOptions,
  template?: {id: string; update: (state: Service.ExportTemplateState) => void}): Promise<AndroidDownloads | boolean | undefined> {
  const signing = android && {
    game: {title: android.title, packageName: android.packageName, versionName: android.versionName, versionCode: android.versionCode},
    password: android.password,
    key: android.keyFile ? await encodeKey(android.keyFile) : undefined,
  };
  const start = () => Service.exportGame(directory, format, signing, template?.id);
  let result = template ? await retryExportRequest(start) : await start();
  let retained = false;
  if (result.pending && template) {
    for (;;) {
      await delay(600);
      const state = await retryExportRequest(() => Service.exportTemplateState(template.id, signing !== undefined, 'status'));
      if (!state.success) throw new Error('export.failed');
      if (state.result) {
        result = state.result;
        retained = state.retained === true;
        break;
      }
      template.update(state);
    }
  }
  try {
    if (result.canceled) return false;
    if (!result.success) throw new Error(result.message || 'export.failed');
    if (format === 'android' && !result.archive && !android) return true;
    const archive = result.archive;
    if (!archive) throw new Error('export.failed');
    const blob = await retryExportRequest(async () => (await requestWorkspaceFile(archive, writablePath, android ? 600000 : 120000)).blob(), 2);
    if (android) {
      const store = result.signingKey
        ? new Blob([Uint8Array.from(atob(result.signingKey), character => character.charCodeAt(0))], {type: 'application/x-pkcs12'})
        : undefined;
      return {apk: blob, store, packageName: android.packageName, versionCode: android.versionCode};
    }
    const name = format === 'windows' ? Info.path.basename(archive) : `${title}-web-${format}.zip`;
    downloadBlob(blob, name);
  } finally {
    if (template && retained) {
      await Service.exportTemplateState(template.id, signing !== undefined, 'finish').catch(() => undefined);
    } else if (result.archive) {
      await Service.deleteFile({path: Info.path.dirname(result.archive)}).catch(() => undefined);
    }
  }
}
