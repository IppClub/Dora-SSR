export const sourceLanguages: Record<string, string> = {
  ts: 'typescript', tsx: 'tsx', js: 'javascript', mjs: 'javascript', jsx: 'jsx', cjs: 'javascript', py: 'python',
  c: 'c', h: 'c', cc: 'cpp', hh: 'cpp', cpp: 'cpp', cxx: 'cpp', hpp: 'cpp', cs: 'csharp',
  lua: 'lua', tl: 'teal', yue: 'yue', wa: 'wa', gd: 'gdscript',
  xml: 'markup', svg: 'markup', html: 'markup', htm: 'markup', clip: 'markup', model: 'markup', par: 'markup', tmx: 'markup', plist: 'markup',
  json: 'json', vs: 'json', bl: 'json', yarn: 'yarn', yaml: 'yaml', yml: 'yaml',
  ini: 'ini', mod: 'ini', godot: 'ini', tscn: 'ini', tres: 'ini', md: 'markdown', csv: 'csv', css: 'css', vert: 'glsl', frag: 'glsl', glsl: 'glsl',
};

export function sourceLanguage(path: string, source: string): string | undefined {
  const extension = path.match(/\.([^./]+)$/)?.[1]?.toLowerCase();
  if (!extension || !Object.hasOwn(sourceLanguages, extension)) return undefined;
  // Tiled tilesets and TypeScript JSX share .tsx. Yarn also has a legacy JSON representation.
  const head = source.slice(0, 256).trimStart();
  if (extension === 'tsx' && /^<(?:\?xml|tileset\b)/i.test(head)) return 'markup';
  if (extension === 'yarn' && (head.startsWith('{') || head.startsWith('['))) return 'json';
  return sourceLanguages[extension];
}
