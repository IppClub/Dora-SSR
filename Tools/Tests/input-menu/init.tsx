import "setup";
import { AxisName, ButtonName, Content, KeyName, Node, Path, emit, sleep, thread } from "Dora";
import { React, toNode } from "DoraX";
import { GameInput, InputSettings } from "GameInput";
import { GameMenu, MenuItem, MenuScreen } from "GameMenu";
import { CreateManager, Trigger } from "InputManager";

const report = Path(Content.writablePath, "input-menu.result");
const settingsPath = Path(Content.writablePath, "input-menu-test.json");
Content.save(report, "running");
const defaults: InputSettings = {
	Play: {
		Jump: { key: KeyName.Space, button: ButtonName.A },
		Attack: { key: KeyName.J, button: ButtonName.X }
	},
	Menu: {
		Up: { key: KeyName.Up, button: ButtonName.Up },
		Down: { key: KeyName.Down, button: ButtonName.Down },
		Confirm: { key: KeyName.Return, button: ButtonName.A, mode: "up" },
		Back: { key: KeyName.Escape, button: ButtonName.B, mode: "up" }
	}
};

thread(() => {
	let input: GameInput | undefined;
	let menu: GameMenu | undefined;
	const checks: string[] = [];
	function check(this: void, ok: boolean, message: string) {
		assert(ok, message);
		checks.push(message);
	}
	try {
		const previous = Trigger.KeyDown(KeyName.Q);
		const manager = CreateManager({ Test: { Replace: previous }, Idle: {} });
		let replacements = 0;
		manager.onCompleted("Replace", event => { if (event.inputManager === manager) replacements++; });
		manager.pushContext("Test");
		manager.emitKeyDown(KeyName.Q);
		manager.emitKeyUp(KeyName.Q);
		check(manager.setTrigger("Test", "Replace", Trigger.KeyDown(KeyName.W)), "replace active trigger");
		manager.emitKeyDown(KeyName.Q);
		manager.emitKeyUp(KeyName.Q);
		manager.emitKeyDown(KeyName.W);
		manager.emitKeyUp(KeyName.W);
		check(replacements === 2, "old key stops, new key works, handler retained");
		manager.pushContext("Idle");
		manager.setTrigger("Test", "Replace", Trigger.KeyDown(KeyName.E));
		manager.emitKeyDown(KeyName.E);
		manager.emitKeyUp(KeyName.E);
		check(replacements === 2, "inactive replacement stays inactive");
		manager.popContext();
		manager.emitKeyDown(KeyName.E);
		manager.emitKeyUp(KeyName.E);
		check(replacements === 3, "inactive replacement starts on context restoration");
		manager.destroy();
		emit("Input.Replace", "Completed", 0, false, "Replace", "Test", previous, manager);
		check(replacements === 3, "destroy removes action subscriptions");
		const unsavable = new GameInput(defaults, Content.writablePath, 1);
		check(!unsavable.rebind("Play", "Jump", "key", KeyName.K).success && unsavable.getBinding("Play", "Jump").key === KeyName.Space, "failed save preserves active binding");
		unsavable.destroy();

		input = new GameInput(defaults, settingsPath, 1);
		check(input.restoreDefaults(), "save default settings");
		input.manager.pushContext("Play");
		let jumps = 0;
		input.manager.onCompleted("Jump", event => { if (event.inputManager === input!.manager) jumps++; });
		const key = (key: KeyName) => { input!.manager.emitKeyDown(key); input!.manager.emitKeyUp(key); };
		const button = (button: ButtonName) => { input!.manager.emitButtonDown(button); input!.manager.emitButtonUp(button); };
		key(KeyName.Space);
		check(!input.rebind("Play", "Jump", "key", KeyName.J).success, "same-context conflict rejected");
		check(input.getBinding("Play", "Jump").key === KeyName.Space, "rejected conflict preserves binding");
		check(input.rebind("Play", "Jump", "key", KeyName.K).success, "keyboard rebind saved");
		key(KeyName.Space);
		key(KeyName.K);
		button(ButtonName.A);
		check(jumps === 3, "keyboard change retains controller binding");
		check(input.rebind("Play", "Jump", "button", ButtonName.B).success, "different contexts may share a button");
		button(ButtonName.A);
		button(ButtonName.B);
		input.emitTouch("Play", "Jump", true);
		input.emitTouch("Play", "Jump", false);
		check(jumps === 5, "touch action survives controller rebind");
		check(input.setDeadZone(0.45), "dead zone saved");
		input.destroy();
		input = new GameInput(defaults, settingsPath, 1);
		check(input.load() && input.getBinding("Play", "Jump").key === KeyName.K && input.getDeadZone() === 0.45, "new input instance loads saved settings");
		input.destroy();
		input = new GameInput(defaults, settingsPath, 2);
		check(!input.load() && input.getBinding("Play", "Jump").key === KeyName.Space && input.getDeadZone() === 0.3, "version mismatch discards old settings");
		input.manager.pushContext("Play");
		let result = false;
		input.beginCapture("Play", "Jump", "key", value => { result = value.success; });
		sleep(0.05);
		key(KeyName.L);
		check(input.capturing, "capture resumes context after input dispatch");
		sleep(0.05);
		check(result && !input.capturing && input.getBinding("Play", "Jump").key === KeyName.L, "capture finishes on release");
		input.beginCapture("Play", "Jump", "button", () => {});
		sleep(0.05);
		key(KeyName.Escape);
		sleep(0.05);
		check(!input.capturing && input.getBinding("Play", "Jump").button === ButtonName.A, "Escape cancels capture without rebinding");
		input.beginCapture("Play", "Jump", "button", () => {});
		sleep(0.05);
		button(ButtonName.B);
		sleep(0.05);
		check(input.getBinding("Play", "Jump").button === ButtonName.B, "controller B remains available for rebinding");
		input.beginCapture("Play", "Jump", "button", () => {});
		sleep(0.05);
		button(ButtonName.Back);
		sleep(0.05);
		check(!input.capturing && input.getBinding("Play", "Jump").button === ButtonName.B, "Select cancels capture without rebinding");

		menu = new GameMenu(input);
		let menuJumps = 0;
		input.rebind("Play", "Jump", "key", KeyName.Return);
		input.manager.onCompleted("Jump", event => { if (event.inputManager === input!.manager) menuJumps++; });
		const host = toNode(<node />)!;
		let selected = -1;
		let activated = 0;
		function screen(this: void, count: number): MenuScreen {
			const node = Node();
			host.addChild(node);
			const items: MenuItem[] = [];
			for (let i = 0; i < count; i++) {
				const index = i;
				const child = Node();
				child.touchEnabled = true;
				node.addChild(child);
				items.push({ node: child, activate: () => { activated++; }, setFocused: focused => { if (focused) selected = index; } });
			}
			return { node, context: "Menu", items, onBack: () => { menu!.pop(); } };
		}
		const main = screen(3);
		main.items[1].node.visible = false;
		menu.push(main);
		check(selected === 0, "default menu focus");
		key(KeyName.Down);
		check(selected === 2, "navigation skips hidden item");
		key(KeyName.Return);
		check(activated === 1, "confirm activates on release");
		check(menuJumps === 0, "menu confirmation does not trigger gameplay sharing the key");
		const modal = screen(1);
		menu.push(modal);
		check(!main.node.visible && modal.node.visible, "modal owns visible menu");
		key(KeyName.Escape);
		check(main.node.visible && !modal.node.visible && selected === 2, "back restores previous focus");
		main.items[2].node.touchEnabled = false;
		sleep(0.05);
		check(selected === 0, "invalid focus falls back to enabled item");
		main.items[1].node.visible = true;
		main.items[2].node.touchEnabled = true;
		input.manager.emitAxis(AxisName.LeftY, 0.2);
		check(selected === 0, "axis inside dead zone does not navigate");
		input.manager.emitAxis(AxisName.LeftY, 0.8);
		check(selected === 1, "positive SDL left-Y navigates down");
		input.manager.emitAxis(AxisName.LeftY, 0);
		input.manager.emitKeyDown(KeyName.Down);
		sleep(0.46);
		input.manager.emitKeyUp(KeyName.Down);
		check(selected === 0, "held direction repeats after delay");
		for (let i = 0; i < 20; i++) { menu.push(modal); menu.pop(); }
		const before = activated;
		button(ButtonName.A);
		check(activated === before + 1, "reopening menus does not duplicate activation");
		menu.destroy();
		key(KeyName.Return);
		check(menuJumps === 1, "closing menus restores gameplay input");
		input.destroy();
		host.removeFromParent();
		Content.save(report, "passed\n" + checks.join("\n"));
	} catch (error) {
		menu?.destroy();
		input?.destroy();
		Content.save(report, "failed: " + tostring(error) + "\n" + checks.join("\n"));
	}
});
