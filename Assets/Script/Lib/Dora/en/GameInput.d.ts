declare module 'GameInput' {
import { ButtonName, KeyName } from "Dora";
import { InputManager } from "InputManager";
export interface ActionBinding {
	key: KeyName;
	button: ButtonName;
	mode?: "down" | "up" | "pressed";
}
export type InputSettings = { [context: string]: { [action: string]: ActionBinding } };
export type RebindResult = { success: boolean; conflict?: string; message?: string };
/** Optional single-player input settings. Use a project-specific absolute writable path. Conflicts are checked within one context. */
export class GameInput {
	readonly manager: InputManager;
	constructor(defaults: InputSettings, storagePath: string, version: number, deadZone?: number);
	getBinding(context: string, action: string): ActionBinding;
	getDeadZone(): number;
	setDeadZone(value: number): boolean;
	rebind(context: string, action: string, device: "key", value: KeyName): RebindResult;
	rebind(context: string, action: string, device: "button", value: ButtonName): RebindResult;
	/** Loads settings explicitly. Missing, invalid or different-version data restores defaults and returns false. */
	load(): boolean;
	restoreDefaults(): boolean;
	emitTouch(context: string, action: string, down: boolean): void;
	readonly capturing: boolean;
	/** Captures one key or controller-0 button on release. Escape, controller Back (Select), or cancelCapture cancels. Restores context next frame. */
	beginCapture(context: string, action: string, device: "key" | "button", done: (this: void, result: RebindResult) => void): boolean;
	cancelCapture(): void;
	destroy(): void;
}
}
