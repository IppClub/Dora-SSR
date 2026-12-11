import { ButtonName, Content, KeyName, json } from "Dora";
import { CreateManager, InputBinding, InputManager, Trigger } from "InputManager";

export interface ActionBinding {
	key: KeyName;
	button: ButtonName;
	mode?: "down" | "up" | "pressed";
}

export type InputSettings = { [context: string]: { [action: string]: ActionBinding } };
export type RebindResult = { success: boolean; conflict?: string; message?: string };

const captureContext = "__GameInputCapture";
const touchController = -1;

function copySettings(this: void, source: InputSettings): InputSettings {
	const result: InputSettings = {};
	for (const [context, actions] of pairs(source)) {
		const target: { [action: string]: ActionBinding } = {};
		for (const [action, binding] of pairs(actions)) target[action] = { ...binding };
		result[context] = target;
	}
	return result;
}

/** Optional single-player bindings. Supply a project-specific absolute writable file path. */
export class GameInput {
	readonly manager: InputManager;
	private defaults: InputSettings;
	private settings: InputSettings;
	private deadZone: number;
	private defaultDeadZone: number;
	private capture?: {
		context: string; action: string; device: "key" | "button";
		pending?: KeyName | ButtonName;
		armed: boolean;
		done: (this: void, result: RebindResult) => void;
	};

	constructor(defaults: InputSettings, private storagePath: string, private version: number, deadZone = 0.3) {
		assert(defaults[captureContext] === undefined, "Reserved input context");
		this.defaults = copySettings(defaults);
		this.settings = copySettings(defaults);
		this.defaultDeadZone = this.deadZone = math.max(0, math.min(0.95, deadZone));
		const contexts: { [context: string]: { [action: string]: Trigger } } = {};
		for (const [contextKey, actions] of pairs(defaults)) {
			const context = contextKey as string;
			contexts[context] = {};
			for (const [actionKey, binding] of pairs(actions)) {
				const action = actionKey as string;
				assert(this.findConflict(defaults, context, action, "key", binding.key) === undefined, "Duplicate default key");
				assert(this.findConflict(defaults, context, action, "button", binding.button) === undefined, "Duplicate default button");
				contexts[context][action] = this.makeTrigger(context, action, binding);
			}
		}
		contexts[captureContext] = {};
		this.manager = CreateManager(contexts);
		const node = this.manager.getNode();
		node.keyboardEnabled = true;
		node.controllerEnabled = true;
		node.onKeyDown(key => {
			if (key === KeyName.Escape && this.capture !== undefined) this.cancelCapture();
			else if (this.capture?.armed && this.capture.device === "key") this.capture.pending = key;
		});
		node.onButtonDown((id, button) => {
			if (id !== 0) return;
			if (button === ButtonName.Back && this.capture !== undefined) this.cancelCapture();
			else if (this.capture?.armed && this.capture.device === "button") this.capture.pending = button;
		});
		node.onKeyUp(key => {
			if (this.capture?.device === "key" && this.capture.pending === key) this.completeCapture();
		});
		node.onButtonUp((id, button) => {
			if (id === 0 && this.capture?.device === "button" && this.capture.pending === button) this.completeCapture();
		});
		node.slot("ControllerRemoved", (id: number) => { if (id === 0) this.cancelCapture(); });
	}

	private makeTrigger(context: string, action: string, binding: ActionBinding): Trigger {
		const inputs: InputBinding[] = [
			{ key: binding.key }, { button: binding.button },
			{ button: this.defaults[context][action].button, controllerId: touchController }
		];
		switch (binding.mode) {
			case "pressed": return Trigger.Pressed(inputs);
			case "up": return Trigger.Up(inputs);
			default: return Trigger.Down(inputs);
		}
	}

	private findConflict(settings: InputSettings, context: string, action: string, device: "key" | "button", value: string): string | undefined {
		for (const [name, binding] of pairs(settings[context])) {
			if (name !== action && binding[device] === value) return name as string;
		}
		return undefined;
	}

	private save(settings: InputSettings, deadZone: number): boolean {
		const [text] = json.encode({ version: this.version, settings, deadZone });
		return text !== undefined && Content.save(this.storagePath, text);
	}

	private apply(settings: InputSettings) {
		this.settings = settings;
		for (const [context, actions] of pairs(settings)) {
			for (const [action, binding] of pairs(actions)) {
				this.manager.setTrigger(context as string, action as string, this.makeTrigger(context as string, action as string, binding));
			}
		}
	}

	getBinding(context: string, action: string): ActionBinding {
		return { ...this.settings[context][action] };
	}

	getDeadZone(): number { return this.deadZone; }

	setDeadZone(value: number): boolean {
		if (!(value >= 0 && value <= 0.95)) return false;
		if (!this.save(this.settings, value)) return false;
		this.deadZone = value;
		return true;
	}

	rebind(context: string, action: string, device: "key", value: KeyName): RebindResult;
	rebind(context: string, action: string, device: "button", value: ButtonName): RebindResult;
	rebind(context: string, action: string, device: "key" | "button", value: KeyName | ButtonName): RebindResult {
		if (this.settings[context]?.[action] === undefined) return { success: false, message: "Unknown action" };
		const conflict = this.findConflict(this.settings, context, action, device, value);
		if (conflict !== undefined) return { success: false, conflict };
		const next = copySettings(this.settings);
		if (device === "key") next[context][action].key = value as KeyName;
		else next[context][action].button = value as ButtonName;
		if (!this.save(next, this.deadZone)) return { success: false, message: "Could not save input settings" };
		this.settings = next;
		this.manager.setTrigger(context, action, this.makeTrigger(context, action, next[context][action]));
		return { success: true };
	}

	/** Returns false for missing, invalid, or different-version settings; defaults remain active. */
	load(): boolean {
		if (this.capture !== undefined) return false;
		this.deadZone = this.defaultDeadZone;
		this.apply(copySettings(this.defaults));
		if (!Content.exist(this.storagePath)) return false;
		const [decoded] = json.decode(Content.load(this.storagePath));
		if (type(decoded) !== "table") return false;
		const data = decoded as { version?: number; settings?: InputSettings; deadZone?: number } | undefined;
		if (data === undefined || data.version !== this.version || type(data.settings) !== "table" ||
			typeof data.deadZone !== "number" || !(data.deadZone >= 0 && data.deadZone <= 0.95)) return false;
		const next = copySettings(this.defaults);
		for (const [context, actions] of pairs(next)) {
			if (type(data.settings![context]) !== "table") return false;
			for (const [action, binding] of pairs(actions)) {
				const stored = data.settings![context][action];
				if (type(stored) !== "table" || typeof stored.key !== "string" || typeof stored.button !== "string") return false;
				binding.key = stored.key;
				binding.button = stored.button;
			}
			for (const [action, binding] of pairs(actions)) {
				if (this.findConflict(next, context as string, action as string, "key", binding.key) !== undefined ||
					this.findConflict(next, context as string, action as string, "button", binding.button) !== undefined) return false;
			}
		}
		this.deadZone = data.deadZone;
		this.apply(next);
		return true;
	}

	restoreDefaults(): boolean {
		if (this.capture !== undefined) return false;
		const next = copySettings(this.defaults);
		if (!this.save(next, this.defaultDeadZone)) return false;
		this.deadZone = this.defaultDeadZone;
		this.apply(next);
		return true;
	}

	/** Touch buttons keep their default identity on a separate virtual controller. */
	emitTouch(context: string, action: string, down: boolean): void {
		const button = this.defaults[context][action].button;
		if (down) this.manager.emitButtonDown(button, touchController);
		else this.manager.emitButtonUp(button, touchController);
	}

	get capturing(): boolean { return this.capture !== undefined; }

	beginCapture(context: string, action: string, device: "key" | "button", done: (this: void, result: RebindResult) => void): boolean {
		if (this.capture !== undefined || this.settings[context]?.[action] === undefined) return false;
		this.manager.pushContext(captureContext);
		this.capture = { context, action, device, armed: false, done };
		const capture = this.capture;
		this.manager.getNode().onUpdate(() => {
			if (this.capture === capture) capture.armed = true;
			return true;
		});
		return true;
	}

	private completeCapture() {
		const capture = this.capture!;
		if (capture.pending === undefined) return;
		const result = capture.device === "key"
			? this.rebind(capture.context, capture.action, "key", capture.pending as KeyName)
			: this.rebind(capture.context, capture.action, "button", capture.pending as ButtonName);
		this.finishCapture(result);
	}

	cancelCapture(): void {
		if (this.capture !== undefined) this.finishCapture({ success: false, message: "Cancelled" });
	}

	private finishCapture(result: RebindResult) {
		const capture = this.capture!;
		capture.armed = false;
		capture.pending = undefined;
		this.manager.getNode().onUpdate(() => {
			if (this.capture === capture) {
				this.capture = undefined;
				this.manager.popContext();
				capture.done(result);
			}
			return true;
		});
	}

	destroy(): void {
		this.capture = undefined;
		this.manager.destroy();
	}
}
