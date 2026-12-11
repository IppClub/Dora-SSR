import { App, ButtonName, Color3, Content, Director, KeyName, Label, Path } from "Dora";
import { React, reference, toNode } from "DoraX";
import { GameInput } from "GameInput";
import { GameMenu, MenuItem, MenuScreen } from "GameMenu";

const input = new GameInput({
	Play: {
		Jump: { key: KeyName.Space, button: ButtonName.A },
		Attack: { key: KeyName.J, button: ButtonName.X },
		Pause: { key: KeyName.Escape, button: ButtonName.Start, mode: "up" }
	},
	Menu: {
		Up: { key: KeyName.Up, button: ButtonName.Up },
		Down: { key: KeyName.Down, button: ButtonName.Down },
		Confirm: { key: KeyName.Return, button: ButtonName.A, mode: "up" },
		Back: { key: KeyName.Escape, button: ButtonName.B, mode: "up" }
	}
}, Path(Content.writablePath, "input-menu-example.json"), 1);
input.load();
input.manager.pushContext("Play");
const menu = new GameMenu(input);
const root = toNode(<node tag="input-menu-example" />)!;
root.addTo(Director.ui);
const font = "sarasa-mono-sc-regular";
const statusRef = reference<Label.Type>();
root.addChild(toNode(<label fontName={font} fontSize={20} ref={statusRef} y={-210} textWidth={680} />)!);
const status = statusRef.current!;
status.text = "方向键 / 十字键 / 左摇杆导航，Enter / A 确认，Esc / B 返回";
let playing = false;
let ended = false;
const gameplay = toNode(<node visible={false}>
	<label fontName={font} fontSize={30} y={140}>游戏操作示例</label>
	<label fontName={font} fontSize={20} y={90}>按跳跃、攻击，或打开暂停菜单</label>
</node>)!;
root.addChild(gameplay);

function createScreen(this: void, title: string): MenuScreen {
	const node = toNode(<node visible={false}>
		<label fontName={font} fontSize={30} y={180}>{title}</label>
	</node>)!;
	root.addChild(node);
	return { node, context: "Menu", items: [], onBack: () => { menu.pop(); } };
}

function addItem(this: void, screen: MenuScreen, text: string, activate: (this: void) => void): Label.Type {
	const index = screen.items.length;
	const labelRef = reference<Label.Type>();
	const node = toNode(<node width={620} height={42} y={115 - index * 48} touchEnabled>
		<label x={310} y={21} fontName={font} fontSize={22} ref={labelRef}>{text}</label>
	</node>)!;
	screen.node.addChild(node);
	const label = labelRef.current!;
	const item: MenuItem = {
		node, activate,
		setFocused: focused => { label.color3 = Color3(focused ? 0xffd166 : 0xffffff); label.scaleX = label.scaleY = focused ? 1.04 : 1; }
	};
	screen.items.push(item);
	node.onTapped(() => menu.activate(index));
	return label;
}

const main = createScreen("输入改绑与手柄菜单");
const pause = createScreen("暂停");
const settings = createScreen("操作设置");
const confirm = createScreen("恢复全部默认操作？");
const capture = createScreen("按下并释放新按键");
const keyboardLabels: { action: string; label: Label.Type }[] = [];
const controllerLabels: { action: string; label: Label.Type }[] = [];
let deadZoneLabel: Label.Type;

function refreshBindings(this: void) {
	for (const row of keyboardLabels) row.label.text = `${row.action} 键盘：${input.getBinding("Play", row.action).key}`;
	for (const row of controllerLabels) row.label.text = `${row.action} 手柄：${input.getBinding("Play", row.action).button}`;
	deadZoneLabel.text = `菜单摇杆死区：${math.floor(input.getDeadZone() * 100)}%（确认调整）`;
}

function beginRebind(this: void, action: string, device: "key" | "button") {
	menu.push(capture);
	status.text = "等待输入；Esc / Select 或点击取消可退出。冲突时保留原设置。";
	input.beginCapture("Play", action, device, result => {
		menu.pop();
		refreshBindings();
		status.text = result.success ? "已保存新按键" : result.conflict !== undefined ? `按键已被 ${result.conflict} 使用，未修改` : result.message ?? "未修改";
	});
}

addItem(capture, "取消改绑", () => input.cancelCapture());
// Capture blocks menu input, so the touch cancel button calls cancellation directly.
capture.items[0].node.onTapped(() => input.cancelCapture());

for (const action of ["Jump", "Attack"]) {
	keyboardLabels.push({ action, label: addItem(settings, "", () => beginRebind(action, "key")) });
	controllerLabels.push({ action, label: addItem(settings, "", () => beginRebind(action, "button")) });
}
deadZoneLabel = addItem(settings, "", () => {
	const value = input.getDeadZone() >= 0.6 ? 0.2 : input.getDeadZone() + 0.1;
	status.text = input.setDeadZone(value) ? "死区已保存" : "保存失败，设置未改变";
	refreshBindings();
});
addItem(settings, "恢复默认", () => { menu.push(confirm); });
addItem(settings, "返回", () => { menu.pop(); });
addItem(confirm, "恢复默认", () => {
	status.text = input.restoreDefaults() ? "已恢复全部默认操作" : "保存失败，设置未改变";
	refreshBindings();
	menu.pop();
});
addItem(confirm, "取消", () => { menu.pop(); });
confirm.initialIndex = 1;
refreshBindings();

function showSettings(this: void) { refreshBindings(); menu.push(settings); }
function resume(this: void) {
	menu.pop();
	playing = true;
	gameplay.visible = true;
	status.text = `跳跃：${input.getBinding("Play", "Jump").key} / ${input.getBinding("Play", "Jump").button}；暂停：Esc / Start`;
}
function finish(this: void) {
	menu.pop();
	playing = false;
	ended = true;
	gameplay.visible = false;
	input.manager.popContext();
	status.text = "示例已结束。重新运行可再次开始。";
}
addItem(main, "开始", resume);
addItem(main, "操作设置", showSettings);
addItem(main, "结束示例", finish);
main.onBack = () => { status.text = "选择开始或结束示例"; };
addItem(pause, "继续", resume);
addItem(pause, "操作设置", showSettings);
addItem(pause, "返回主菜单", () => { menu.pop(); playing = false; gameplay.visible = false; menu.push(main); });
pause.onBack = resume;

input.manager.onCompleted("Jump", event => { if (event.inputManager === input.manager) status.text = "跳跃！"; });
input.manager.onCompleted("Attack", event => { if (event.inputManager === input.manager) status.text = "攻击！"; });
input.manager.onCompleted("Pause", event => {
	if (event.inputManager === input.manager && playing && !ended) {
		gameplay.visible = false;
		status.text = "暂停中";
		menu.push(pause);
	}
});

function touchButton(this: void, text: string, x: number, action: string) {
	const node = toNode(<node x={x} y={-50} width={150} height={70} touchEnabled>
		<label x={75} y={35} fontName={font} fontSize={28}>{text}</label>
	</node>)!;
	gameplay.addChild(node);
	node.onTapBegan(() => input.emitTouch("Play", action, true));
	node.onTapEnded(() => input.emitTouch("Play", action, false));
}
touchButton("跳跃", -170, "Jump");
touchButton("攻击", 0, "Attack");
touchButton("暂停", 170, "Pause");
root.onUpdate(() => {
	const size = App.visualSize;
	root.scaleX = root.scaleY = math.min(size.width / 720, size.height / 620, 1) * App.devicePixelRatio;
	return false;
});
root.onCleanup(() => { menu.destroy(); input.destroy(); });
menu.push(main);
