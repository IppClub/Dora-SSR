import type {ProjectFile} from '@dora-studio/contracts';
import {sourceLanguage} from './source-languages';

const sourcePath = /\.(lua|yue|tl|xml|tsx?|json|md|txt|csv|svg|vert|frag)$/i;
const utf8 = new TextDecoder('utf-8', {fatal: true, ignoreBOM: true});

/** Keep undecodable resources byte-for-byte. Source archive imports require valid UTF-8 for known source files. */
export function editableResource(file: ProjectFile, requireValidSource = false): ProjectFile {
  if (file.kind === 'text') return file;
  const source = sourcePath.test(file.path);
  if (!source && !sourceLanguage(file.path, '')) return file;
  if (!(source && requireValidSource) && file.bytes.includes(0)) return file;
  try {
    return {path: file.path, kind: 'text', text: utf8.decode(file.bytes)};
  } catch (error) {
    if (source && requireValidSource) throw error;
    return file;
  }
}
