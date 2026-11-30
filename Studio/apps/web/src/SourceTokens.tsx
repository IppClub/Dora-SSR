import {memo, useLayoutEffect, useMemo, useRef, useState, type ReactNode} from 'react';
import Prism from 'prismjs';
import 'prismjs/components/prism-typescript';
import 'prismjs/components/prism-jsx';
import 'prismjs/components/prism-tsx';
import 'prismjs/components/prism-json';
import 'prismjs/components/prism-python';
import 'prismjs/components/prism-ini';
import 'prismjs/components/prism-yaml';
import 'prismjs/components/prism-gdscript';
import 'prismjs/components/prism-markdown';
import 'prismjs/components/prism-csv';
import 'prismjs/components/prism-c';
import 'prismjs/components/prism-cpp';
import 'prismjs/components/prism-csharp';
import 'prismjs/components/prism-glsl';
import '../../../../Docs/src/languages/lua-prism.js';
import '../../../../Docs/src/languages/teal-prism.js';
import '../../../../Docs/src/languages/yuescript-prism.js';
import '../../../../Docs/src/languages/wa-prism.js';

Prism.manual = true;
Prism.languages.yarn = {
  comment: /^(?:[ \t]*\/\/).*$/m,
  keyword: /<<[^>\r\n]*>>|^(?:---|===)\s*$/m,
  property: /^[\w-]+(?=:)/m,
  variable: /\$\w+/,
  operator: /->/,
};
function paint(token: Prism.TokenStream, index = 0): ReactNode {
  if (typeof token === 'string') return token;
  if (Array.isArray(token)) return token.map(paint);
  const aliases = Array.isArray(token.alias) ? token.alias : [token.alias];
  return <span key={index} className={['token', token.type, ...aliases].join(' ')}>{paint(token.content)}</span>;
}

// Normal game files keep their full grammar context, including multiline comments and strings.
// For larger documents, tokenize only chunks currently visible in the editor or merge preview.
function chunksFor(source: string): string[] {
  if (source.length <= 24 * 1024) return [source];
  const chunks: string[] = [];
  for (let start = 0; start < source.length;) {
    let end = Math.min(start + 4096, source.length);
    if (end < source.length) {
      const newline = source.slice(start + 2048, end).lastIndexOf('\n');
      if (newline >= 0) end = start + 2048 + newline + 1;
      else if (/[\uD800-\uDBFF\r]/.test(source[end - 1]!)) end++;
    }
    chunks.push(source.slice(start, end));
    start = end;
  }
  return chunks;
}

const SourceChunk = memo(function SourceChunk({source, language, visible, index}: {
  source: string; language: string; visible: boolean; index: number;
}) {
  const content = useMemo(() => {
    const grammar = Prism.languages[language];
    if (!visible || !grammar) return source;
    try {
      return paint(Prism.tokenize(source, grammar));
    } catch {
      return source;
    }
  }, [source, language, visible]);
  return <span data-code-chunk={index}>{content}</span>;
});

export default function SourceTokens({source, language}: {source: string; language: string}) {
  const chunks = useMemo(() => chunksFor(source), [source]);
  const host = useRef<HTMLSpanElement>(null);
  const [visible, setVisible] = useState<ReadonlySet<number>>(() => new Set([0]));
  useLayoutEffect(() => {
    if (chunks.length === 1 || !host.current) return;
    const observer = new IntersectionObserver(entries => {
      setVisible(previous => {
        const next = new Set(previous);
        for (const entry of entries) {
          const index = Number((entry.target as HTMLElement).dataset.codeChunk);
          if (entry.isIntersecting) next.add(index);
          else next.delete(index);
        }
        return next;
      });
    }, {root: host.current.closest('.source-editor, .source-preview'), rootMargin: '180px 400px'});
    for (const chunk of Array.from(host.current.children)) observer.observe(chunk);
    return () => observer.disconnect();
  }, [chunks.length]);

  return <span ref={host}>{chunks.map((part, i) =>
    <SourceChunk key={i} source={part} language={language} index={i} visible={chunks.length === 1 || visible.has(i)}/>)}</span>;
}
