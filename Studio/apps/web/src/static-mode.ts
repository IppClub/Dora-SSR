// The website runs the local workspace inside its shared navigation layout.
export const staticStudio = import.meta.env?.VITE_STUDIO_STATIC === 'true';

/** The website passes launch parameters in the fragment so static hosts can
 * canonicalize app.html without losing them. Older links use the query. */
export function readStaticStudioLink(url: URL) {
  const fragment = new URLSearchParams(url.hash.slice(1));
  return {
    lang: fragment.get('lang') ?? url.searchParams.get('lang'),
    sample: fragment.get('sample') ?? url.searchParams.get('sample'),
    withoutSample() {
      const clean = new URL(url);
      clean.searchParams.delete('sample');
      if (fragment.has('sample')) {
        const rest = new URLSearchParams(fragment);
        rest.delete('sample');
        clean.hash = rest.toString();
      }
      return clean;
    },
  };
}
