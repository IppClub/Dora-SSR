import {useEffect, useRef, useState} from 'react';
import {Button} from '@mui/material';
import {LuArrowRight, LuKeyRound, LuRotateCcw} from 'react-icons/lu';
import {useTranslation} from 'react-i18next';
import {listAgentChoices} from './Service';
import {playRunner} from './StartupRunner';
import logo from './logo.svg';

function Runner() {
	const {t} = useTranslation();
	const canvas = useRef<HTMLCanvasElement>(null);
	const [lost, setLost] = useState(false);
	useEffect(() => playRunner(canvas.current!, setLost), []);
	return <div style={{position:'relative', width:'min(640px, 92vw, 175vh)'}}>
		<canvas ref={canvas} width={1280} height={360} aria-label={t('startup.jump')}
			style={{display:'block', width:'100%', touchAction:'manipulation', cursor:'pointer'}}/>
		{lost && <span style={{position:'absolute', left:'50%', top:'42%', transform:'translateX(-50%)', pointerEvents:'none', background:'#141a24ed', padding:'6px 12px', borderRadius:6, whiteSpace:'nowrap', display:'flex', gap:8, alignItems:'center'}}>
			<LuRotateCcw/>{t('startup.retry')}
		</span>}
	</div>;
}

export default function Startup({loading, enter}: {loading: boolean; enter: (configure: boolean) => void}) {
	const {t} = useTranslation();
	const [configured, setConfigured] = useState<boolean>();
	useEffect(() => {
		void listAgentChoices().then(items => setConfigured(items.length > 0), () => setConfigured(false));
	}, []);
	return <main style={{minHeight:'100dvh', display:'grid', justifyItems:'center', alignContent:'center', gap:18, background:'#1a1d20', color:'#eef1f3'}}>
		<img src={logo} width={128} alt="Dora SSR"/>
		<Runner/>
		<div style={{height:88, display:'flex', flexDirection:'column', alignItems:'center', gap:4}}>
			{loading || configured === undefined ? <small role="status" style={{color:'#adb5bd'}}>{t('player.loading')}</small> : <>
				<Button variant="contained" endIcon={configured ? <LuArrowRight/> : <LuKeyRound/>}
					sx={{minWidth:144, height:40, bgcolor:'#ffce63', color:'#191b1e', fontWeight:700, '&:hover':{bgcolor:'#ffdb89'}}}
					onClick={() => enter(!configured)}>{t(configured ? 'startup.enter' : 'startup.configure')}</Button>
				{!configured && <Button sx={{color:'#bbc2c9'}} onClick={() => enter(false)}>{t('startup.skip')}</Button>}
			</>}
		</div>
	</main>;
}
