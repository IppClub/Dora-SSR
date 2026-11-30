import {lazy, Suspense, type ComponentType} from 'react';

interface Props {source: string; language: string}

// Keep the grammar bundle off the launch path. If it is unavailable, the source stays readable and editable.
const SourceTokens = lazy<ComponentType<Props>>(() =>
  import('./SourceTokens').catch(() => ({default: ({source}: Props) => source})));

export function HighlightedSource({source, language}: Props) {
  return <Suspense fallback={source}><SourceTokens source={source} language={language}/></Suspense>;
}
