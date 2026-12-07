/** Follow the host site in the embedded workspace and the system in a standalone tab. */
export function followStudioTheme(embedded: boolean) {
  const preference = window.matchMedia('(prefers-color-scheme: light)');
  const root = document.documentElement;
  let host: HTMLElement | undefined;
  if (embedded && window.parent !== window) {
    try {
      host = window.parent.document.documentElement;
    } catch {
      // Cross-origin embeds use the standalone preference.
    }
  }
  const update = () => {
    const siteTheme = host?.dataset.theme;
    root.dataset.theme = siteTheme === 'light' || siteTheme === 'dark'
      ? siteTheme : preference.matches ? 'light' : 'dark';
  };
  update();
  preference.addEventListener('change', update);
  if (host) {
    const observer = new MutationObserver(update);
    observer.observe(host, {attributeFilter: ['data-theme']});
    window.addEventListener('pagehide', event => {
      if (!event.persisted) observer.disconnect();
    });
  }
}
