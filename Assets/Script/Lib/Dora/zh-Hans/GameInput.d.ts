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
/** 可选的单人输入设置。使用项目独立的可写绝对路径；仅检查同上下文的冲突。 */
export class GameInput {
	readonly manager: InputManager;
	constructor(defaults: InputSettings, storagePath: string, version: number, deadZone?: number);
	getBinding(context: string, action: string): ActionBinding;
	getDeadZone(): number;
	setDeadZone(value: number): boolean;
	rebind(context: string, action: string, device: "key", value: KeyName): RebindResult;
	rebind(context: string, action: string, device: "button", value: ButtonName): RebindResult;
	/** 显式加载设置。缺失、无效或版本不一致时恢复默认并返回 false。 */
	load(): boolean;
	restoreDefaults(): boolean;
	emitTouch(context: string, action: string, down: boolean): void;
	readonly capturing: boolean;
	/** 在释放时捕获一个键或 0 号手柄按钮。Escape、手柄 Back（Select）或 cancelCapture 取消；下一帧恢复上下文。 */
	beginCapture(context: string, action: string, device: "key" | "button", done: (this: void, result: RebindResult) => void): boolean;
	cancelCapture(): void;
	destroy(): void;
}
}
