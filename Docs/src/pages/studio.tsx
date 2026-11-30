import React, {useEffect, useRef, useState} from 'react';
import Layout from '@theme/Layout';
import {useHistory, useLocation} from '@docusaurus/router';
import useDocusaurusContext from '@docusaurus/useDocusaurusContext';
import styles from './studio.module.css';

type StudioWindow = Window & {doraStudioNeedsLeaveConfirmation?: () => boolean};

export default function Studio() {
  const {siteConfig, i18n} = useDocusaurusContext();
  const zh = i18n.currentLocale === 'zh-Hans';
  const lang = zh ? 'zh' : 'en';
  const appBase = String(siteConfig.customFields?.studioBaseUrl ?? '/studio/');
  const history = useHistory();
  const location = useLocation();
  const frame = useRef<HTMLIFrameElement>(null);
  const [src, setSrc] = useState('');

  useEffect(() => {
    const params = new URLSearchParams(location.search);
    // Old links selected the editor language in the query on the shared URL.
    const requested = params.get('lang');
    if (requested === 'zh' || requested === 'en') {
      params.delete('lang');
      if (requested !== lang) {
        const base = new URL(appBase, window.location.origin);
        const page = new URL(requested === 'zh' ? '../zh-Hans/studio/' : './', base);
        page.search = params.toString();
        page.hash = location.hash;
        window.location.replace(page);
      } else {
        history.replace({...location, search: params.toString()});
      }
      return;
    }
    // Static hosts may redirect app.html to a clean URL and drop its query.
    // The fragment survives that redirect and is read by the workspace.
    const sample = params.get('sample');
    const startup = new URLSearchParams({lang});
    if (sample) startup.set('sample', sample);
    const workspace = `${appBase}app.html#${startup}`;
    // Removing the sample after import must preserve the live project and Agent.
    setSrc(current => !current || sample ? workspace : current);
  }, [appBase, lang, history, location]);

  useEffect(() => {
    const imported = (event: MessageEvent) => {
      if (event.origin !== window.location.origin || event.source !== frame.current?.contentWindow ||
          event.data?.type !== 'dora-studio-sample-imported') return;
      const current = history.location;
      const params = new URLSearchParams(current.search);
      if (!params.has('sample') || params.get('sample') !== event.data.sample) return;
      params.delete('sample');
      history.replace({...current, search: params.toString()});
    };
    window.addEventListener('message', imported);
    return () => window.removeEventListener('message', imported);
  }, [history]);

  // Router transitions can unmount the iframe without firing beforeunload.
  useEffect(() => history.block(next => {
    const current = history.location;
    const nextSample = new URLSearchParams(next.search).get('sample');
    if (next.pathname.replace(/\/$/, '') === current.pathname.replace(/\/$/, '') &&
        (!nextSample || nextSample === new URLSearchParams(current.search).get('sample'))) return;
    const workspace = frame.current?.contentWindow as StudioWindow | null;
    if (workspace?.doraStudioNeedsLeaveConfirmation?.()) {
      return zh ? '离开 Studio 会关闭当前工作区。未保存的编辑可能丢失，正在运行的任务会中断。确定离开？'
        : 'Leave Studio? Unsaved changes may be lost and active tasks will stop.';
    }
  }), [history, zh]);

  return <Layout title="Dora Studio" noFooter wrapperClassName={styles.page}>
    <main className={styles.workspace} aria-label="Dora Studio">
      {src && <iframe ref={frame} title="Dora Studio" src={src} allow="autoplay; fullscreen" allowFullScreen />}
    </main>
  </Layout>;
}
