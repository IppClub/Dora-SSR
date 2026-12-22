import { AxisName, ButtonName, KeyName, Node } from "Dora";
import { GameInput } from "GameInput";

export interface MenuItem {
	node: Node.Type;
	activate(this: void): void;
	setFocused(this: void, focused: boolean): void;
	isEnabled?(this: void): boolean;
}

export interface MenuScreen {
	node: Node.Type;
	context: string;
	items: MenuItem[];
	initialIndex?: number;
	onBack(this: void): void;
}

/** Vertical menus. Each context must define Up, Down, Confirm and Back actions. */
export class GameMenu {
	private stack: { screen: MenuScreen; index: number }[] = [];
	private direction = 0;
	private repeatTime = 0;
	private held = { up: false, down: false, axis: 0 };
	private confirmDown = false;
	private backDown = false;
	private disposed = false;
	private appSlot: { enabled: boolean };
	private removed: (this: void, id: number) => void;
	private keyDown: (this: void, key: KeyName) => void;
	private keyUp: (this: void, key: KeyName) => void;
	private buttonDown: (this: void, id: number, button: ButtonName) => void;
	private buttonUp: (this: void, id: number, button: ButtonName) => void;
	private axis: (this: void, id: number, axis: AxisName, value: number) => void;

	constructor(private input: GameInput) {
		this.keyDown = key => this.handle("key", key, true);
		this.keyUp = key => this.handle("key", key, false);
		this.buttonDown = (id, button) => { if (id === 0) this.handle("button", button, true); };
		this.buttonUp = (id, button) => { if (id === 0) this.handle("button", button, false); };
		this.axis = (id, axis, value) => {
			if (id !== 0 || axis !== AxisName.LeftY || !this.active()) return;
			const deadZone = input.getDeadZone();
			this.held.axis = math.abs(value) <= deadZone ? 0 : value > 0 ? 1 : -1;
			this.updateDirection();
		};
		const node = input.manager.getNode();
		node.onKeyDown(this.keyDown);
		node.onKeyUp(this.keyUp);
		node.onButtonDown(this.buttonDown);
		node.onButtonUp(this.buttonUp);
		node.onAxis(this.axis);
		this.removed = id => { if (id === 0) this.clearHeld(); };
		node.slot("ControllerRemoved", this.removed);
		this.appSlot = node.gslot("AppEvent" as string, (event: string) => {
			if (event === "WindowFocusLost" || event === "WillEnterBackground" || event === "DidEnterBackground") this.clearHeld();
		});
		node.onUpdate(dt => {
			if (this.disposed) return true;
			if (!this.active()) { this.clearHeld(); return false; }
			this.ensureFocus();
			if (this.direction !== 0) {
				this.repeatTime -= dt;
				if (this.repeatTime <= 0) {
					this.repeatTime = 0.12;
					this.move(this.direction);
				}
			}
			return false;
		});
	}

	private active(): boolean { return !this.disposed && this.stack.length > 0 && !this.input.capturing; }

	private clearHeld() {
		this.held = { up: false, down: false, axis: 0 };
		this.direction = 0;
		this.confirmDown = this.backDown = false;
	}

	private handle(device: "key" | "button", value: string, down: boolean) {
		if (!this.active()) return;
		const { screen } = this.stack[this.stack.length - 1];
		const matches = (action: string) => this.input.getBinding(screen.context, action)[device] === value;
		if (matches("Up")) this.held.up = down;
		else if (matches("Down")) this.held.down = down;
		else if (matches("Confirm")) {
			const activate = this.confirmDown && !down;
			this.confirmDown = down;
			if (activate) this.activate();
		} else if (matches("Back")) {
			const back = this.backDown && !down;
			this.backDown = down;
			if (back) { this.clearHeld(); screen.onBack(); }
		}
		this.updateDirection();
	}

	private updateDirection() {
		const next = this.held.up === this.held.down ? this.held.axis : this.held.up ? -1 : 1;
		if (next === this.direction) return;
		this.direction = next;
		this.repeatTime = 0.4;
		if (next !== 0) this.move(next);
	}

	private enabled(item: MenuItem): boolean {
		return item.node.parent !== undefined && item.node.visible && item.node.touchEnabled &&
			(item.isEnabled === undefined || item.isEnabled());
	}

	private ensureFocus() {
		const top = this.stack[this.stack.length - 1];
		if (top === undefined) return;
		if (top.index >= 0 && this.enabled(top.screen.items[top.index])) return;
		this.move(1);
	}

	move(direction: number): void {
		if (!this.active()) return;
		const top = this.stack[this.stack.length - 1];
		const items = top.screen.items;
		const previous = top.index;
		if (previous >= 0) items[previous].setFocused(false);
		top.index = -1;
		for (let step = 1; step <= items.length; step++) {
			const index = (previous + (direction < 0 ? -step : step) + items.length * 2) % items.length;
			if (this.enabled(items[index])) {
				top.index = index;
				items[index].setFocused(true);
				break;
			}
		}
	}

	/** Touch and controller activation share the same callback. */
	activate(index?: number): void {
		if (!this.active()) return;
		const top = this.stack[this.stack.length - 1];
		const selected = index ?? top.index;
		const item = top.screen.items[selected];
		if (item === undefined || !this.enabled(item)) return;
		if (top.index >= 0) top.screen.items[top.index].setFocused(false);
		top.index = selected;
		item.setFocused(true);
		this.clearHeld();
		item.activate();
	}

	push(screen: MenuScreen): boolean {
		if (this.disposed || this.input.capturing) return false;
		for (const action of ["Up", "Down", "Confirm", "Back"]) this.input.getBinding(screen.context, action);
		if (!this.input.manager.pushContext(screen.context)) return false;
		const previous = this.stack[this.stack.length - 1];
		if (previous !== undefined) {
			if (previous.index >= 0) previous.screen.items[previous.index].setFocused(false);
			previous.screen.node.visible = false;
		}
		this.clearHeld();
		this.stack.push({ screen, index: -1 });
		screen.node.visible = true;
		const initial = screen.initialIndex ?? 0;
		const top = this.stack[this.stack.length - 1];
		if (screen.items[initial] !== undefined && this.enabled(screen.items[initial])) {
			top.index = initial;
			screen.items[initial].setFocused(true);
		} else this.ensureFocus();
		return true;
	}

	pop(): boolean {
		if (!this.active()) return false;
		const top = this.stack.pop()!;
		if (top.index >= 0) top.screen.items[top.index].setFocused(false);
		top.screen.node.visible = false;
		this.clearHeld();
		this.input.manager.popContext();
		const previous = this.stack[this.stack.length - 1];
		if (previous !== undefined) {
			previous.screen.node.visible = true;
			if (previous.index >= 0 && this.enabled(previous.screen.items[previous.index])) {
				previous.screen.items[previous.index].setFocused(true);
			} else this.ensureFocus();
		}
		return true;
	}

	destroy(): void {
		if (this.disposed) return;
		this.input.cancelCapture();
		if (this.input.capturing) {
			this.input.manager.getNode().onUpdate(() => { this.destroy(); return true; });
			return;
		}
		while (this.stack.length > 0) this.pop();
		this.disposed = true;
		this.appSlot.enabled = false;
		const node = this.input.manager.getNode();
		node.slot("KeyDown").remove(this.keyDown);
		node.slot("KeyUp").remove(this.keyUp);
		node.slot("ButtonDown").remove(this.buttonDown);
		node.slot("ButtonUp").remove(this.buttonUp);
		node.slot("Axis").remove(this.axis);
		node.slot("ControllerRemoved").remove(this.removed);
	}
}
