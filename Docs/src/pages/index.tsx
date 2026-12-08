import React from 'react';
import Link from '@docusaurus/Link';
import Translate, {translate} from '@docusaurus/Translate';
import useDocusaurusContext from '@docusaurus/useDocusaurusContext';
import Layout from '@theme/Layout';
import HomepageFeatures from '@site/src/components/HomepageFeatures';
import styles from './index.module.css';

const doraArtwork = require('@site/static/img/art/derivative/dora-toto.webp').default;
function HomepageHeader({gamePage, playLabel}: {gamePage: string; playLabel: string}) {
  return <header className={styles.hero}>
    <div className={styles.heroArtwork}>
      <img src={doraArtwork} alt="" width="1920" height="1309" fetchPriority="high" />
    </div>
    <div className={styles.heroContent}>
      <div className={styles.intro}>
        <p className={styles.product}><Translate id="home.product">Dora SSR open-source game engine</Translate></p>
        <h1><Translate id="home.title">Make games on phones, handhelds and computers.</Translate></h1>
        <p className={styles.lead}><Translate id="home.intro">Create a game on your phone, or edit on your computer and play each change on a handheld over Wi-Fi.</Translate></p>
        <div className={styles.actions}>
          <a className={styles.primary} href="#devices"><Translate id="home.byDevice">Start with your device</Translate></a>
          <Link className={styles.play} to={gamePage}><span aria-hidden="true">▶</span>{playLabel}</Link>
        </div>
      </div>
    </div>
  </header>;
}

function DeviceGuides({zh}: {zh: boolean}) {
  const guide = (tab: string) => `/docs/tutorial/quick-start?device=${tab}#${zh ? '2-安装' : '2-installation'}`;
  return <section className={styles.guides} id="devices" aria-labelledby="devices-heading">
    <div className={styles.guideInner}>
      <h2 id="devices-heading"><Translate id="home.guides">Develop on your device</Translate></h2>
      <div className={styles.device}><h3><Translate id="home.phone">Phone or tablet</Translate></h3><Link to={guide('mobile')}>Android / iOS</Link></div>
      <div className={styles.device}><h3><Translate id="home.handheld">Open-source handheld</Translate></h3><Link to={guide('linux')}>Linux</Link></div>
      <div className={styles.device}><h3><Translate id="home.computer">Computer</Translate></h3><div><Link to={guide('desktop')}>Windows / macOS</Link><span className={styles.separator} aria-hidden="true">·</span><Link to={guide('linux')}>Linux</Link></div></div>
      <div className={styles.device}><h3><Translate id="home.browser">Browser</Translate></h3><Link to="/studio/">Studio</Link></div>
    </div>
  </section>;
}

export default function Home() {
  const {i18n, siteConfig} = useDocusaurusContext();
  const zh = i18n.currentLocale === 'zh-Hans';
  const sampleId = 'signal-run';
  const gamePage = `/play/?game=${sampleId}`;
  const playLabel = translate({id: 'home.signalRun.play', message: 'Play Signal Run'});
  // The gallery files are shared by both language sites in production.
  const gallery = process.env.NODE_ENV === 'development' ? `${siteConfig.baseUrl}play/` : String(siteConfig.customFields?.galleryBaseUrl ?? '/play/');
  const archiveSuffix = process.env.NODE_ENV === 'production' ? siteConfig.customFields?.archiveSuffix ?? '' : '';
  return <Layout title={siteConfig.title} description={translate({
    id: 'home.signalRun.description',
    message: 'Make games on phones, handhelds and computers with Dora SSR. Play Signal Run, a 56-second interactive flight, and remix its Lua source in Studio.',
  })}>
    <main>
      <HomepageHeader gamePage={gamePage} playLabel={playLabel} />
      <DeviceGuides zh={zh} />
      <section className={styles.sample} id="remix" aria-labelledby="remix-heading">
        <h2 id="remix-heading"><Translate id="home.signalRun.title">Signal Run · From pixel arcade to 3D flight</Translate></h2>
        <figure>
          <Link className={styles.gamePreview} to={gamePage} aria-label={playLabel}>
            <img src={`${gallery}games/${sampleId}/cover.jpg`} width="636" height="358" alt={translate({id: 'home.signalRun.image', message: 'A pixel spacecraft approaches a glowing note on a road at sunset'})} />
            <span className={`${styles.primary} ${styles.previewButton}`} aria-hidden="true" />
          </Link>
          <figcaption><Translate id="home.signalRun.controls">Auto-flight is on. Use the arrow keys or touch to take over.</Translate></figcaption>
        </figure>
        <div className={styles.remix}>
          <p><Translate id="home.signalRun.intro">A 56-second playable short that flies from a TIC-80 cartridge through a 2D harbor into a 3D strait.</Translate></p>
          <p><Translate id="home.signalRun.remix" values={{
            file: <code>Relay.lua</code>, before: <code>0xfff05a39</code>, after: <code>0xff21a6d9</code>,
          }}>{'In {file}, change the red palette color from {before} to {after}, then save and play to see the new livery in the harbor.'}</Translate></p>
          <div className={styles.actions}>
            <Link className={styles.primary} to={`/studio/?sample=${sampleId}`}><Translate id="home.remixAction">Remix in Dora Studio</Translate></Link>
            <a className={styles.sourceLink} href={`${gallery}games/${sampleId}/source.zip${archiveSuffix}`} download={`${sampleId}.zip`}><Translate id="home.downloadSource">Download source ZIP</Translate></a>
          </div>
          <Link className={styles.moreGames} to="/play/"><Translate id="home.moreGames">Explore more playable games</Translate></Link>
        </div>
      </section>
      <HomepageFeatures />
    </main>
  </Layout>;
}
