import React from 'react';
import Link from '@docusaurus/Link';
import Translate, {translate} from '@docusaurus/Translate';
import useDocusaurusContext from '@docusaurus/useDocusaurusContext';
import Layout from '@theme/Layout';
import HomepageFeatures from '@site/src/components/HomepageFeatures';
import styles from './index.module.css';

const doraArtwork = require('@site/static/img/art/derivative/dora-toto.webp').default;
const sampleId = 'cloud-cruise';
const gamePage = `/play/?game=${sampleId}`;

function HomepageHeader() {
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
          <Link className={styles.play} to={gamePage}><span aria-hidden="true">▶</span><Translate id="home.playSample">Play Cloud Cruise</Translate></Link>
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
  // The gallery files are shared by both language sites in production.
  const gallery = process.env.NODE_ENV === 'development' ? `${siteConfig.baseUrl}play/` : String(siteConfig.customFields?.galleryBaseUrl ?? '/play/');
  return <Layout title={siteConfig.title} description={translate({
    id: 'home.description',
    message: 'Make games on phones, handhelds and computers with Dora SSR. Play Cloud Cruise and open its TypeScript project in Dora Studio to make your own version.',
  })}>
    <main>
      <HomepageHeader />
      <DeviceGuides zh={zh} />
      <section className={styles.sample} id="remix" aria-labelledby="remix-heading">
        <h2 id="remix-heading"><Translate id="home.remixTitle">Widen the gates in Cloud Cruise</Translate></h2>
        <figure>
          <Link className={styles.gamePreview} to={gamePage} aria-label={translate({id: 'home.playSample', message: 'Play Cloud Cruise'})}>
            <img src={`${gallery}games/${sampleId}/cover.jpg`} width="636" height="358" alt={translate({id:'home.gameImage', message:'A small plane approaches a gap between two gates above the clouds'})} />
            <span className={`${styles.primary} ${styles.previewButton}`} aria-hidden="true" />
          </Link>
          <figcaption><Translate id="home.controls">Drag up or down, or use the arrow keys, to fly through the moving gates.</Translate></figcaption>
        </figure>
        <div className={styles.remix}>
          <p><Translate id="home.remixIntro" values={{
            file: <code>FlightModel.ts</code>, gap: <code>STARTING_GATE_GAP</code>,
            before: <code>124</code>, after: <code>180</code>,
          }}>{'In {file}, change {gap} from {before} to {after}. Save, compile and start a flight. The first gate now gives your plane more room to pass.'}</Translate></p>
          <div className={styles.actions}>
            <Link className={styles.primary} to={`/studio/?sample=${sampleId}`}><Translate id="home.remixAction">Remix in Dora Studio</Translate></Link>
            <a className={styles.sourceLink} href={`${gallery}games/${sampleId}/source.zip`} download={`${sampleId}.zip`}><Translate id="home.downloadSource">Download source ZIP</Translate></a>
          </div>
          <Link className={styles.moreGames} to="/play/"><Translate id="home.moreGames">Explore more playable games</Translate></Link>
        </div>
      </section>
      <HomepageFeatures />
    </main>
  </Layout>;
}
