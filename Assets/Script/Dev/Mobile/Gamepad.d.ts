import type { AxisName, ButtonName, Node } from "Dora";

export function findGamepadNode(this: void, host: Node.Type, tag: string): Node.Type | undefined;
export function selectGamepadNode(this: void, host: Node.Type, tag: string): boolean;

/** Go UI focus routing. The last visible attached screen owns controller input. */
export function attachGamepad(this: void, host: Node.Type, options: {
	initialTag?: string;
	initiallyActive?: boolean;
	compactFocus?: boolean;
	isEnabled?(this: void): boolean;
	onBack(this: void): void;
	onButton?(this: void, button: ButtonName, controllerId: number, selectedTag?: string): boolean;
	onDirectionEdge?(this: void, button: ButtonName): void;
	onAxis?(this: void, axis: AxisName, value: number): void;
	onScroll?(this: void, amount: number): void;
	onActivate?(this: void, target: Node.Type): void;
	onActive?(this: void): void;
	onSuspend?(this: void): void;
}): void;
