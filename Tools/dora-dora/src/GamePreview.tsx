import {useEffect, useEffectEvent, useRef, useState, type ReactNode} from 'react';
import {useTranslation} from 'react-i18next';
import {LuGamepad2, LuMaximize, LuMinimize, LuPanelRightClose, LuPlay, LuSquare} from 'react-icons/lu';
import {loadPreview, PreviewLimitError} from './PreviewSnapshot';
import {Button} from '@mui/material';
import {addLog, run as runProject, runStatus, showGame, stop as stopGame} from './Service';

export interface PreviewProject {
	runRequested: boolean;
	onRunHandled: () => void;
	root: string;
	assetPath: string;
	workspace: string;
	build: () => Promise<void>;
	confirmNative: (launch: () => void, cancel: () => void) => Promise<void>;
}

type Player = Awaited<ReturnType<typeof loadPreview>>;
type PlayerWindow = Window & {Module: Record<string, unknown>};

export default function GamePreview({project, setOpen, texture}: {
	project: PreviewProject; setOpen: (open: boolean) => void; texture?: ReactNode;
}) {
	const {t} = useTranslation();
	const [large, enlarge] = useState(false);
	const [player, setPlayer] = useState<Player>();
	const [status, setStatus] = useState<'idle'|'loading'|'running'>('idle');
	const [error, setError] = useState<{message: string; canRunNative: boolean}>();
	const [nativeId, setNativeId] = useState<number>();
	const [zoom, setZoom] = useState(1);
	const [size, setSize] = useState('');
	const [showTexture, setTexture] = useState(false);
	const frame = useRef<HTMLIFrameElement>(null);
	const job = useRef<AbortController | null>(null);
	const textureVisible = !!texture && showTexture;

	function stop() {
		setNativeId(undefined);
		job.current?.abort();
		job.current = null;
		setPlayer(undefined);
		setStatus('idle');
		setSize('');
	}
	useEffect(() => () => job.current?.abort(), []);

	function fail(message: string, canRunNative = false) {
		stop();
		setError({message, canRunNative});
		addLog('[Web] ' + message + '\n');
	}

	async function attachNative(signal: AbortSignal) {
		const state = await runStatus();
		signal.throwIfAborted();
		if (!state.success || !state.running || !state.returnToEditor || state.projectRoot !== project.root) return false;
		setNativeId(state.runId);
		setStatus('running');
		return true;
	}

	async function run(restoreOnly = false, native = false) {
		if (job.current) return;
		if (!restoreOnly) setOpen(true);
		const controller = new AbortController();
		job.current = controller;
		setTexture(false);
		setError(undefined);
		setStatus('loading');
		let built = false;
		try {
			if (await attachNative(controller.signal)) return;
			if (restoreOnly) return stop();
			await project.build();
			controller.signal.throwIfAborted();
			built = true;
			if (!native) {
				const data = await loadPreview(project.root, project.workspace, project.assetPath, controller.signal);
				controller.signal.throwIfAborted();
				setPlayer(data);
				return;
			}
		} catch (e) {
			if (controller.signal.aborted) return;
			if (!(e instanceof PreviewLimitError)) return fail(e instanceof Error ? e.message : String(e), built);
		}
		await startNative(controller);
	}

	async function startNative(controller: AbortController) {
		await project.confirmNative(async () => {
			if (controller.signal.aborted) return;
			try {
				const result = await runProject({file: project.root, asProj: true, returnToEditor: true});
				if (controller.signal.aborted && controller.signal.reason === 'stop') {
					const current = await runStatus();
					if (current.success && current.running && current.returnToEditor && current.projectRoot === project.root) await stopGame(current.runId);
					return;
				}
				if (!result.success || result.err || !await attachNative(controller.signal)) {
					throw Error(result.err || t('player.failed'));
				}
			} catch (err) {
				if (!controller.signal.aborted) fail(String(err));
			}
		}, stop).catch(err => fail(String(err)));
	}

	const launch = useEffectEvent(() => {
		if (project.runRequested) project.onRunHandled();
		void run(!project.runRequested);
	});
	useEffect(() => {
		if (project.runRequested || !job.current) launch();
	}, [project.runRequested]);

	function start() {
		const win = frame.current?.contentWindow as PlayerWindow | null;
		const signal = job.current?.signal;
		if (!win || !player || !signal || signal.aborted) return;
		const doc = win.document;
		const canvas = doc.querySelector('canvas');
		if (!canvas || !win.Module) return fail(t('player.failed'), true);
		let firstError = '';
		const log = (text: string) => {
			if (!firstError && /^\[error\]/i.test(text)) firstError = text.split('\n')[0];
			addLog('[Web] ' + text + '\n');
		};
		Object.assign(win.Module, {doraSnapshot: win.structuredClone(player.snapshot), print: log, printErr: log});
		const observer = new MutationObserver(() => {
			const state = doc.documentElement.dataset.doraState;
			if (state === 'running') {
				setStatus('running');
				setSize(canvas.width + ' × ' + canvas.height);
			} else if (state === 'faulted') {
				fail(firstError || doc.getElementById('status-message')?.innerText || t('player.failed'), true);
			} else if (state === 'stopped') stop();
		});
		observer.observe(doc.documentElement, {attributeFilter: ['data-dora-state']});
		observer.observe(canvas, {attributeFilter: ['width','height']});
		// A hidden iframe can regain its previous size without a window resize event.
		const resize = new ResizeObserver(([entry]) => {
			if (entry.contentRect.width && entry.contentRect.height) win.dispatchEvent(new Event('resize'));
		});
		resize.observe(frame.current!);
		signal.addEventListener('abort', () => {
			resize.disconnect();
			observer.disconnect();
			win.dispatchEvent(new Event('dora-stop-request'));
		}, {once:true});
		const script = doc.createElement('script');
		script.src = '/web-player/dora-player-runtime.js';
		script.onerror = () => { if (!signal.aborted) fail(t('player.failed'), true); };
		doc.body.appendChild(script);
	}

	const busy = status !== 'idle';
	return <section className={'ide-panel game-preview' + (large ? ' expanded' : '')}>
		<div className="ide-strip">
			<span>{t('player.title')}</span>
			<small data-state={status}>{t('player.' + status)}</small>
			<button title={t(busy ? 'player.stop' : 'player.run')} className={busy ? 'stop' : 'play'} onClick={async () => {
				if (!busy) return run();
				job.current?.abort('stop');
				if (nativeId !== undefined) await stopGame(nativeId);
				stop();
			}}>
				{busy ? <LuSquare/> : <LuPlay/>}<b>{t(busy ? 'player.stop' : 'player.run')}</b>
			</button>
			<button title={large ? t('shell.restore') : t('shell.maximize',{panel:t('player.title')})} onClick={()=>enlarge(!large)}>
				{large ? <LuMinimize/> : <LuMaximize/>}
			</button>
			<button title={t('shell.collapse',{panel:t('player.title')})} onClick={()=>{enlarge(false);setOpen(false);}}><LuPanelRightClose/></button>
		</div>
		<div className="game-stage" style={{display:textureVisible ? 'none' : 'grid'}}>
			{player ? <iframe ref={frame} title="Dora Web Player" srcDoc={player.html} onLoad={start}
				style={{width:100/zoom+'%',height:100/zoom+'%',transform:'scale('+zoom+')'}}/> :
				<div role="status"><LuGamepad2 size={48}/>{error?.message || t(nativeId !== undefined ? 'nativeRunning' : busy ? 'player.loading' : 'player.idle')}
					{error?.canRunNative && <Button variant="contained" startIcon={<LuPlay />} onClick={() => run(false, true)}>{t('runNative')}</Button>}
					{nativeId !== undefined && <Button variant="contained" startIcon={<LuMaximize />}
						onClick={async () => { if (!(await showGame(nativeId)).success) stop(); }}>{t('openDoraGame')}</Button>}
				</div>}
		</div>
		{textureVisible && <div style={{flex:1,overflow:'auto'}}>{texture}</div>}
		<div className="ide-strip game-footer">
			{texture && <button onClick={()=>setTexture(!showTexture)}>{textureVisible ? t('player.title') : t('player.texture')}</button>}
			<span>{textureVisible ? '' : size}</span>
			{!textureVisible && <select aria-label={t('player.zoom')} value={zoom} onChange={e=>setZoom(Number(e.target.value))}>
				{[0.5,0.75,1,1.25,1.5,2].map(value=><option key={value} value={value}>{value*100}%</option>)}
			</select>}
		</div>
	</section>;
}
