import {useEffect, useRef, useState} from 'react';
import {Button} from '@mui/material';
import {LuArrowRight, LuKeyRound, LuRotateCcw} from 'react-icons/lu';
import {useTranslation} from 'react-i18next';
import {listAgentChoices} from './Service';
import logo from './logo.svg';

function Runner() {
	const {t} = useTranslation();
	const canvas = useRef<HTMLCanvasElement>(null);
	const [lost, setLost] = useState(false);
	useEffect(() => {
		const board = canvas.current!;
		const ctx = board.getContext('2d')!;
		ctx.setTransform(2, 0, 0, 2, 0, 0);
		const mark = new Image();
		mark.src = logo;
		let active = false, crashed = false, best = 0;
		let distance = 0, time = 0, height = 0, velocity = 0;
		let obstacles = [{x: 490, count: 1}];
		function jump() {
			if (crashed) {
				time = distance = height = 0;
				obstacles = [{x: 490, count: 1}];
				crashed = false;
				setLost(false);
			}
			active = true;
			if (!height) velocity = 495;
		}
		function key(event: KeyboardEvent) {
			if (!['Space', 'ArrowUp'].includes(event.code) || event.target instanceof HTMLButtonElement) return;
			event.preventDefault();
			if (!event.repeat) jump();
		}
		let frame = 0, previous = performance.now();
		function draw(now: number) {
			const dt = Math.min((now - previous) / 1000, 0.04);
			previous = now;
			if (active) {
				time += dt;
				const level = Math.min(time / 60, 1);
				const speed = 225 + level * 255;
				distance += speed * dt;
				velocity -= 1500 * dt;
				height = Math.max(0, height + velocity * dt);
				for (const rock of obstacles) {
					rock.x -= speed * dt;
					if (rock.x < 100 && rock.x + rock.count * 20 > 72 && height < 25) {
						active = false;
						crashed = true;
						best = Math.max(best, distance);
						setLost(true);
					}
				}
				const last = obstacles[obstacles.length - 1];
				if (last.x < 300) {
					// Leave at least one full jump and landing between groups.
					const gap = speed * (1.28 - level * 0.4 + Math.random() * 0.35);
					obstacles.push({x: last.x + gap, count: level > .2 && Math.random() < level ? 2 : 1});
				}
				if (obstacles[0].x < -50) obstacles.shift();
			}
			ctx.clearRect(0, 0, 640, 180);
			ctx.font = '15px monospace';
			ctx.fillStyle = '#abb4bc';
			ctx.fillText('HI ' + String(Math.floor(best / 10)).padStart(5, '0'), 490, 22);
			ctx.fillStyle = '#ffd061';
			ctx.fillText(String(Math.floor(distance / 10)).padStart(5, '0'), 587, 22);
			for (let i = 0; i < 28; i++) {
				ctx.fillStyle = '#566069';
				const x = (i * 137 - distance * .12 % 640 + 640) % 640;
				ctx.fillRect(x, 12 + i * 37 % 102, 2, 2);
			}
			ctx.fillStyle = '#69737b';
			ctx.fillRect(0, 148, 640, 2);
			for (let i = 0; i < 42; i++) ctx.fillRect(i * 17 - distance % 34, 155 + i % 3 * 4, 3 + i % 7, 2);
			for (const rock of obstacles) {
				for (let i = 0; i < rock.count; i++) {
					const x = rock.x + i * 20;
					ctx.fillStyle = '#e68956';
					ctx.fillRect(x, 126, 18, 22);
					ctx.fillStyle = '#ffcb65';
					ctx.fillRect(x + 4, 120, 10, 6);
					ctx.fillRect(x + 3, 129, 3, 14);
				}
			}
			if (mark.naturalWidth) {
				ctx.save();
				ctx.translate(86, 128 - height - (active && !height ? Math.abs(Math.sin(distance / 15)) * 3 : 0));
				ctx.rotate(height ? -velocity / 1800 : 0);
				ctx.beginPath();
				ctx.rect(-20, -20, 40, 40);
				ctx.clip();
				ctx.drawImage(mark, -20, -20, 40 * mark.naturalWidth / mark.naturalHeight, 40);
				ctx.restore();
			}
			frame = requestAnimationFrame(draw);
		}
		frame = requestAnimationFrame(draw);
		board.addEventListener('click', jump);
		window.addEventListener('keydown', key);
		return () => {
			cancelAnimationFrame(frame);
			board.removeEventListener('click', jump);
			window.removeEventListener('keydown', key);
		};
	}, []);
	return <div style={{position:'relative', width:'min(640px, 92vw, 175vh)'}}>
		<canvas ref={canvas} width={1280} height={360} aria-label={t('startup.jump')}
			style={{display:'block', width:'100%', touchAction:'manipulation', cursor:'pointer'}}/>
		{lost && <span style={{position:'absolute', left:'50%', top:'42%', transform:'translateX(-50%)', pointerEvents:'none', display:'flex', gap:8, alignItems:'center'}}>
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
