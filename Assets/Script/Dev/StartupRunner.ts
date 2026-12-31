const floor = 148, player = 86;
type Trap = {x: number; width: number; saw: boolean; passed: boolean};

// The shortest beat (0.85 s) leaves room to land after a 0.66 s jump.
const rhythms = [
	[1.55, 1.38, 1.55, 1.28, 1.45, 1.75],
	[1.24, 1.08, 1.46, 1.16, 1.08, 1.62],
	[1.08, .98, 1.32, .96, 1.12, 1.52],
	[.94, .92, 1.26, 1.08, .9, 1.46],
	[.87, 1.14, .85, .92, 1.24, 1.4],
];

export interface RunnerRenderer {
	rect(this: void, x: number, y: number, w: number, h: number, color: number, angle?: number): void;
	player(this: void, x: number, y: number, angle: number): void;
	score(this: void, best: number, score: number): void;
}

export function createRunner(view: RunnerRenderer) {
	const rect = view.rect;
	let active = false, crashed = false, best = 0;
	let distance = 0, speed = 220, height = 0, velocity = 0, queued = 0;
	let passed = 0, dust = 0;
	const first = (): Trap => ({x: 442, width: 36, saw: false, passed: false});
	let traps = [first()];

	function jump() {
		if (crashed) {
			distance = passed = height = velocity = dust = 0;
			speed = 220;
			traps = [first()];
			crashed = false;
		}
		active = true;
		queued = .105;
	}

	function update(dt: number) {
		const level = Math.min(4, Math.floor(passed / 6));
		speed = Math.min(speed + dt * 22, 220 + 43 * level);
		distance += speed * dt;
		if (queued > 0 && height === 0) {
			velocity = 495;
			queued = 0;
		}
		queued -= dt;
		if (velocity !== 0 || height !== 0) {
			height += velocity * dt - 750 * dt * dt;
			velocity -= 1500 * dt;
			if (height <= 0) {
				height = velocity = 0;
				dust = .19;
			}
		}
		for (const trap of traps) {
			trap.x -= speed * dt;
			const dx = Math.abs(trap.x - player);
			if (dx < trap.width / 2 + 8 && height < (trap.saw ? 31 : 23)) {
				active = false;
				crashed = true;
				best = Math.max(best, score());
				return;
			}
			if (!trap.passed && trap.x + trap.width / 2 < player - 10) {
				trap.passed = true;
				passed++;
			}
		}
		const last = traps[traps.length - 1];
		if (last.x < 640) {
			const beat = (passed + traps.filter(t => !t.passed).length) % 6;
			const saw = level > 0 && (beat === 2 || (level >= 3 && beat === 4));
			const spikes = beat === 0 ? 1 : 1 + Math.floor(Math.random() * Math.min(4, level + 2));
			traps.push({x: last.x + speed * rhythms[level][beat], width: saw ? 36 : spikes * 18, saw, passed: false});
		}
		if (traps[0].x < -50) traps.shift();
	}

	const score = () => Math.floor(distance / 10);
	function skyline() {
		for (let layer = 0; layer < 2; layer++) {
			const step = layer !== 0 ? 46 : 32;
			const scroll = distance * (layer !== 0 ? .29 : .12);
			const color = layer !== 0 ? 0xff293444 : 0xff222b37;
			for (let i = 0; i <= 640 / step + 1; i++) {
				const n = i + Math.floor(scroll / step);
				const x = i * step - scroll % step;
				const h = (layer !== 0 ? 18 : 42) + n * 31 % 39;
				const y = floor - h;
				rect(x, y, step - 3, h, color);
				rect(x + 6, y - 5, step - 16, 6, color);
				if (n % 3 === 0) {
					rect(x + 10, y - 22, 2, 18, color);
					rect(x + 9, y - 23, 4, 3, 0xffae6255);
				}
				for (let k = 0; k < 6; k++) {
					if ((n * 13 + k * 17) % 7 < 3 && h > 20)
						rect(x + 5 + k % 3 * 8, y + 5 + Math.floor(k / 3) * 9, 4, 5, n % 4 !== 0 ? 0xff3a5162 : 0xff81654c);
				}
			}
		}
		rect(0, floor, 640, 3, 0xff8ba8ae);
		rect(0, floor + 3, 640, 12, 0xff394959);
		for (let x = -distance % 32; x < 640; x += 32) {
			rect(x, floor, 2, 16, 0xff1a1d20);
			rect(x + 4, floor + 6, 16, 2, 0xff25303c);
			rect(x + 24, floor + 6, 3, 3, 0xff87c2bd);
			rect(x + 8, floor + 15, 16, 4, 0xff27313c);
		}
	}

	function drawTrap(trap: Trap, time: number) {
		const {x, width, saw} = trap;
		if (x > 680) return;
		if (saw) {
			for (let i = 0; i < 8; i++) {
				const a = -time * 4 + i * Math.PI / 4;
				const tooth = (u: number, v: number, w: number, h: number, color: number) =>
					rect(x + u * Math.cos(a) - v * Math.sin(a), floor - 16 + u * Math.sin(a) + v * Math.cos(a), w, h, color, a);
				tooth(-6, -14, 12, 14, 0xffdf554d);
				tooth(-5, -19, 7, 7, 0xffff9360);
				tooth(-5, -19, 3, 5, 0xffffe0a2);
			}
			rect(x - 7, floor - 23, 14, 14, 0xff592e43);
			rect(x - 3, floor - 19, 6, 6, 0xffffc259);
		} else {
			for (let i = x - width / 2; i < x + width / 2; i += 18) {
				for (let k = 0; k < 8; k++) {
					rect(i + 8 - k, floor - 27 + 3 * k, k + 2, 3, k < 2 ? 0xfffff6be : 0xffff9560);
					rect(i + 10, floor - 27 + 3 * k, k, 3, k < 3 ? 0xfff66e54 : 0xffbe4053);
				}
				rect(i + 6, floor - 15, 2, 6, 0xffffe38c);
			}
		}
		rect(x - width / 2 - 2, floor - 5, width + 4, 5, 0xff80364b);
		rect(x - width / 2, floor - 5, width, 2, 0xffffad65);
	}

	function draw(delta: number, time: number) {
		const dt = Math.min(delta, .05);
		dust = Math.max(0, dust - dt);
		// Subdivide slow frames so a narrow spike can't pass through the player.
		for (let left = dt; active && left > 0; left -= 1 / 120) update(Math.min(left, 1 / 120));
		skyline();
		for (const trap of traps) drawTrap(trap, time);
		view.score(best, score());
		rect(player - 14, floor - 2, 28, 3, 0xff182131);
		if (dust > 0) for (let i = 0; i < 5; i++)
			rect(player - 15 - (.19 - dust) * (85 + 24 * i), floor - 4 - 4 * (i % 3), 5, 3, 0xff9cb3c4);
		const stride = active && height === 0 ? Math.sin(distance / 8) : 0;
		const bob = active ? Math.abs(stride) * 3 : Math.sin(time * 3) + 1;
		view.player(player, Math.round(floor - height - bob), crashed ? -.32 : height > 0 ? -velocity / 2200 : stride * .04);
		return crashed;
	}
	return {jump, draw};
}
