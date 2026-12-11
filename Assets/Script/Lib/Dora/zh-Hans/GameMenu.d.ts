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
/** 纵向菜单焦点和模态恢复。上下文须定义 Up、Down、Confirm、Back；不要为这些菜单动作接入玩法回调。确认和返回在释放时执行。 */
export class GameMenu {
	constructor(input: GameInput);
	move(direction: number): void;
	activate(index?: number): void;
	push(screen: MenuScreen): boolean;
	pop(): boolean;
	destroy(): void;
}
}
