import {Component, useEffect, useRef, useState, type ReactNode} from 'react';
import {LuRotateCcw} from 'react-icons/lu';
import {useTranslation} from 'react-i18next';
import {playRunner} from './StartupRunner';
import logo from './logo.svg?inline';

function Runner() {
	const {t} = useTranslation();
	const canvas = useRef<HTMLCanvasElement>(null);
	const [lost, setLost] = useState(false);
	useEffect(() => playRunner(canvas.current!, setLost), []);
	return <div style={{position:'relative', width:'min(640px, 92vw, 175vh)'}}>
		<canvas ref={canvas} width={1280} height={360} aria-label={t('runner.jump')}
			style={{display:'block', background:'transparent', width:'100%', touchAction:'manipulation', cursor:'pointer'}}/>
		{lost && <span style={{position:'absolute', left:'50%', top:'42%', transform:'translateX(-50%)', pointerEvents:'none', background:'#141a24ed', padding:'6px 12px', borderRadius:6, whiteSpace:'nowrap', display:'flex', gap:8, alignItems:'center'}}>
			<LuRotateCcw/>{t('runner.retry')}
		</span>}
	</div>;
}

export type ErrorReason = 'engineUnavailable' | 'editorFailed';

export default function ErrorPage({reason, reconnecting = false}: {reason: ErrorReason; reconnecting?: boolean}) {
	const {t} = useTranslation();
	return <main style={{minHeight:'100dvh', display:'grid', justifyItems:'center', alignContent:'center', gap:18, background:'#1a1d20', color:'#eef1f3', textAlign:'center'}}>
		<img src={logo} width={112} alt="Dora SSR"/>
		<Runner/>
		<div role="alert" style={{maxWidth:'90vw', fontSize:17, fontWeight:600}}>{t('alert.' + reason)}</div>
		{reconnecting ? <small role="status" style={{color:'#adb5bd'}}>{t('alert.reconnecting')}</small> :
			<button type="button" onClick={() => window.location.reload()}
				style={{display:'flex', alignItems:'center', gap:8, padding:'10px 20px', background:'#ffce63', color:'#191b1e', fontWeight:700, border:0, borderRadius:6, cursor:'pointer'}}>
				<LuRotateCcw/>{t('alert.retryConnection')}
			</button>}
	</main>;
}

export class EditorBoundary extends Component<{children: ReactNode}> {
	state = {failed: false};
	static getDerivedStateFromError() { return {failed: true}; }
	render() {
		return this.state.failed ? <ErrorPage reason="editorFailed"/> : this.props.children;
	}
}
