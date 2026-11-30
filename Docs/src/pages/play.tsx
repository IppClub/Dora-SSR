import React, {useEffect, useRef, useState} from 'react';
import Layout from '@theme/Layout';
import Link from '@docusaurus/Link';
import {useHistory, useLocation} from '@docusaurus/router';
import useDocusaurusContext from '@docusaurus/useDocusaurusContext';
import styles from './play.module.css';

type Game = {id: string; title: string; cover: string | null; source: string; remix?: {zhTitle: string}};
type Catalog = {player: string; games: Game[]};
export default function Play() {
	const {siteConfig, i18n} = useDocusaurusContext();
	// Production shares assets across locales; a single-locale dev server mounts
	// its static directory below the locale-specific baseUrl instead.
	const base = process.env.NODE_ENV === 'development'
		? `${siteConfig.baseUrl}play/`
		: String(siteConfig.customFields?.galleryBaseUrl ?? '/play/');
	const zh = i18n.currentLocale === 'zh-Hans';
	const gameTitle = (game: Game) => (zh && game.remix ? game.remix.zhTitle : game.title);
	const history = useHistory();
	const location = useLocation();
	const gameId = new URLSearchParams(location.search).get('game');
	const [catalog, setCatalog] = useState<Catalog | null>(null);
	const [error, setError] = useState('');
	const active = catalog?.games.find(game => game.id === gameId);
	const [generation, setGeneration] = useState(0);
	const frame = useRef<HTMLIFrameElement>(null);
	const stage = useRef<HTMLElement>(null);
	useEffect(() => {
		const controller = new AbortController();
		fetch(`${base}catalog.json`, {signal: controller.signal, cache: 'no-cache'})
			.then(response => {if (!response.ok) throw new Error('catalog'); return response.json();})
			.then(setCatalog).catch(error => {if (error.name !== 'AbortError') setError(zh ? '试玩暂时不可用，请稍后重试。' : 'Games are temporarily unavailable. Please try again later.');});
		return () => controller.abort();
	}, [base, zh]);
	useEffect(() => {
		if (!active) return;
		let secondFrame = 0;
		const firstFrame = window.requestAnimationFrame(() => {
			secondFrame = window.requestAnimationFrame(() => stage.current?.scrollIntoView({
				behavior: window.matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth',
				block: 'start',
			}));
		});
		return () => {
			window.cancelAnimationFrame(firstFrame);
			window.cancelAnimationFrame(secondFrame);
		};
	}, [active]);
	function selectGame(id: string | null) {
		if (id === gameId) {
			setGeneration(value => value + 1);
			stage.current?.scrollIntoView({block: 'start'});
			return;
		}
		const query = new URLSearchParams(location.search);
		if (id) query.set('game', id);
		else query.delete('game');
		history.push({pathname: location.pathname, search: query.toString(), hash: location.hash});
	}
	const url = active && catalog ? `${base}${catalog.player}?game=${encodeURIComponent(active.id)}` : '';
	return <Layout title={zh ? '在线试玩' : 'Play'}>
		<main className={`container ${styles.gallery}`}>
			<h1>{zh ? '在线试玩' : 'Play Dora games'}</h1>
			<p>{zh ? '选择一款游戏开始。点击游戏画面获取键盘焦点，操作方式见游戏内提示。' : 'Choose a game to start. Click the game to focus the keyboard; follow its in-game controls.'}</p>
			{error && <p role="alert">{error}</p>}
			{!catalog && !error && <p role="status">{zh ? '加载游戏列表…' : 'Loading games…'}</p>}
			{catalog && gameId && !active && <p role="status">{zh ? '未找到这款游戏，请从下方选择其他作品。' : 'This game could not be found. Choose another game below.'}</p>}
			{active && <section ref={stage} className={styles.stage}>
				<div className={styles.toolbar}><h2>{gameTitle(active)}</h2>
					<button className={styles.stageAction} onClick={() => setGeneration(value => value+1)}>{zh ? '重新开始' : 'Restart'}</button>
					<button className={styles.stageAction} onClick={() => frame.current?.requestFullscreen().catch(() => setError(zh ? '请使用独立窗口打开游戏。' : 'Please open the game in a new window.'))}>{zh ? '全屏' : 'Fullscreen'}</button>
					<a className={styles.stageAction} href={url} target="_blank" rel="noopener noreferrer">{zh ? '独立窗口' : 'New window'}</a>
					{active.remix && <Link className={styles.stageAction} to={`/studio/?sample=${encodeURIComponent(active.id)}`}>
						{zh ? '在 Studio 改编' : 'Remix in Studio'}
					</Link>}
					<button className={styles.stageAction} onClick={() => selectGame(null)}>{zh ? '关闭游戏' : 'Close'}</button>
				</div>
				<iframe key={`${active.id}-${generation}`} ref={frame} title={gameTitle(active)} src={url} allow="fullscreen; autoplay" allowFullScreen />
			</section>}
			<div className={styles.cards}>{catalog?.games.map(game => <article key={game.id}>
				{game.cover && <img src={`${base}${game.cover}`} alt="" loading="lazy" />}
				<h2>{gameTitle(game)}</h2><div className={styles.toolbar}>
					<button className="button button--primary" onClick={() => selectGame(game.id)}>{zh ? '开始游戏' : 'Play'}</button>
					{game.remix && <Link className="button button--outline button--primary"
						to={`/studio/?sample=${encodeURIComponent(game.id)}`}
						aria-label={zh ? `在 Studio 改编《${gameTitle(game)}》` : `Remix ${game.title} in Studio`}>
						{zh ? '改编' : 'Remix'}
					</Link>}
					<a href={game.source} target="_blank" rel="noopener noreferrer">{zh ? '查看源码' : 'Source'}</a>
				</div></article>)}</div>
		</main>
	</Layout>;
}
