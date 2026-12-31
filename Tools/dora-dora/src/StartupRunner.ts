import dora from '../../../Assets/Image/StartupDora.png';
import {createRunner} from '../../../Assets/Script/Dev/StartupRunner';

export function playRunner(board: HTMLCanvasElement, setLost: (lost: boolean) => void) {
	const ctx = board.getContext('2d')!;
	ctx.setTransform(2, 0, 0, 2, 0, 0);
	ctx.imageSmoothingEnabled = false;
	const sprite = new Image();
	sprite.src = dora;
	const runner = createRunner({
		rect(x, y, w, h, color, angle) {
			ctx.fillStyle = '#' + (color & 0xffffff).toString(16).padStart(6, '0');
			if (angle) {
				ctx.save();
				ctx.translate(x, y);
				ctx.rotate(angle);
				ctx.fillRect(0, 0, w, h);
				ctx.restore();
			} else ctx.fillRect(Math.round(x), Math.round(y), w, h);
		},
		player(x, y, angle) {
			if (!sprite.naturalWidth) return;
			ctx.save();
			ctx.translate(x, y);
			ctx.rotate(angle);
			ctx.scale(-1, 1);
			ctx.drawImage(sprite, -24, -48, 48, 48);
			ctx.restore();
		},
		score(best, current) {
			ctx.font = 'bold 14px monospace';
			ctx.fillStyle = '#9cb3c4';
			ctx.fillText('HI ' + String(best).padStart(5, '0'), 493, 20);
			ctx.fillStyle = '#ffd061';
			ctx.fillText(String(current).padStart(5, '0'), 589, 20);
		},
	});
	let frame = 0, previous = performance.now(), lost = false;
	function jump() { runner.jump(); }
	function draw(now: number) {
		ctx.clearRect(0, 0, 640, 180);
		const crashed = runner.draw((now - previous) / 1000, now / 1000);
		if (lost !== crashed) setLost(lost = crashed);
		previous = now;
		frame = requestAnimationFrame(draw);
	}
	function key(event: KeyboardEvent) {
		if (!['Space', 'ArrowUp'].includes(event.code) || event.target instanceof HTMLButtonElement) return;
		event.preventDefault();
		if (!event.repeat) jump();
	}
	frame = requestAnimationFrame(draw);
	board.addEventListener('click', jump);
	window.addEventListener('keydown', key);
	return () => {
		cancelAnimationFrame(frame);
		board.removeEventListener('click', jump);
		window.removeEventListener('keydown', key);
	};
}
