declare module 'GameMenu' {
import { Node } from "Dora";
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
/** Vertical menu focus and modal restoration. Each context defines Up, Down, Confirm and Back; do not attach gameplay handlers to these menu actions. Confirm and Back activate on release. */
export class GameMenu {
	constructor(input: GameInput);
	move(direction: number): void;
	activate(index?: number): void;
	push(screen: MenuScreen): boolean;
	pop(): boolean;
	destroy(): void;
}
}
