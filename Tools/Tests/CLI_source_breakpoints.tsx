import {Content, Director, Path, sleep, thread} from "Dora";
import {React, toNode} from "DoraX";

const mode = Content.load("debug-mode.txt") ?? "entry";
const project = Path.getPath(Content.getFullPath("debug-mode.txt"));
function save(name: string, value: string) { return Content.save(Path(project, name), value); }
const node = toNode(<node />)!;
Director.entry.addChild(node);
node.onCleanup(() => save("debug-cleanup.txt", "project cleanup ran"));

const hero = {hp: 100, damage: 15};
const bag: Record<string, unknown> = {label: "inventory"};
bag.self = bag;
setmetatable(bag, {
	__tostring: () => {save("debug-getter.txt", "ran"); return "bag";},
});

function damageHero(amount: number) {
	const inventory = bag;
	const scene = node;
	let hp = hero.hp;
	hp -= amount; // BREAK_DAMAGE
	hero.hp = hp;
	save("debug-result.txt", tostring(hero.hp)); // BREAK_RESULT
}

if (mode === "callback") {
	node.schedule(() => { damageHero(hero.damage); return true; });
} else if (mode === "coroutine") {
	thread(() => { sleep(0.05); damageHero(hero.damage); });
} else if (mode === "protected") {
	xpcall(() => {
		pcall(() => damageHero(hero.damage));
		save("debug-after-pcall.txt", "ran");
	}, () => save("debug-handler.txt", "ran"));
} else if (mode === "loop") {
	for (let i = 0; i < 2; ++i) damageHero(hero.damage);
} else {
	damageHero(hero.damage);
}
