import {useLayoutEffect, useRef, useState, type RefObject} from 'react';
import {HighlightedSource} from './HighlightedSource';
import {sourceLanguage} from './source-languages';

interface Props {
  editor: RefObject<HTMLTextAreaElement | null>;
  path: string;
  value: string;
  label: string;
  disabled: boolean;
  onChange(value: string): void;
}

export function SourceEditor({editor, path, value, label, disabled, onChange}: Props) {
  const mirror = useRef<HTMLPreElement>(null);
  const [composing, setComposing] = useState(false);
  const language = composing ? undefined : sourceLanguage(path, value);

  function syncScroll() {
    if (mirror.current && editor.current) {
      mirror.current.style.transform = `translate(${-editor.current.scrollLeft}px, ${-editor.current.scrollTop}px)`;
    }
  }
  useLayoutEffect(syncScroll, [value, language, editor]);

  return <div className="source-editor" data-highlighted={!!language}>
    {language && <pre ref={mirror} className="source-highlight" aria-hidden="true"><HighlightedSource source={value} language={language}/></pre>}
    <textarea ref={editor} aria-label={label} spellCheck={false} autoCapitalize="off" autoCorrect="off" wrap="off"
      disabled={disabled} value={value} onChange={event => onChange(event.currentTarget.value)} onScroll={syncScroll}
      onCompositionStart={() => setComposing(true)} onCompositionEnd={() => setComposing(false)}/>
  </div>;
}
