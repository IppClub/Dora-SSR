import { pressFeedback } from "Dev/Mobile/Motion";
import { goTheme } from "Dev/Mobile/Theme";
import { React } from "DoraX";
import { TextAlign } from "Dora";
import { SceneSurface as RoundedSurface, GoIcon, type GoIconName } from "Dev/Mobile/Visual";

const fontName = goTheme.font;

export function MobileNewButton(props: { tag: string; x: number; y: number; text: string; renderOrder?: number; onTapped(): void }) {
	return <MobileButton {...props} width={76} height={32} fontSize={11} icon="plus" />;
}

export function MobileButton(props: {
	tag?: string;
	x: number;
	y: number;
	width: number;
	height?: number;
	text: string;
	fontSize?: number;
	primary?: boolean;
	danger?: boolean;
	icon?: GoIconName;
	segmented?: boolean;
	selected?: boolean;
	disabled?: boolean;
	renderOrder?: number;
	onTapped(): void;
}) {
	// Explicit ordering keeps shared controls above their panel.
	const height = props.height ?? 42;
	const surfaceRenderOrder = (props.renderOrder ?? 0) + 1;
	return (
		<node
			tag={props.tag}
			x={props.x}
			y={props.y}
			anchorX={0}
			anchorY={0}
			width={props.width}
			height={height}
			renderOrder={props.renderOrder}
			opacity={props.disabled ? 0.4 : 1}
			touchEnabled={!props.disabled}
			swallowTouches={true}
			onTapped={props.disabled ? undefined : props.onTapped}
			onMount={pressFeedback}
		>
			<RoundedSurface
				width={props.width}
				height={height}
				radius={props.segmented ? 5 : goTheme.radius}
				renderOrder={surfaceRenderOrder}
				topColor={
					props.segmented
						? props.selected
							? goTheme.selected
							: 0x00000000
						: props.danger
							? goTheme.danger
							: props.primary
								? goTheme.brand
								: goTheme.button
				}
				bottomColor={
					props.segmented
						? props.selected
							? goTheme.selected
							: 0x00000000
						: props.danger
							? goTheme.danger
							: props.primary
								? goTheme.brand
								: goTheme.button
				}
				borderWidth={props.segmented ? 0 : goTheme.borderWidth}
				borderColor={props.danger ? goTheme.danger : props.primary ? goTheme.brand : goTheme.buttonBorder}
				shadow={false}
			/>
			{props.icon ? (
				<GoIcon
					name={props.icon}
					color={props.primary || props.danger ? goTheme.onAccent : goTheme.buttonText}
					x={props.text === "" ? (props.width - 18) / 2 : 12}
					y={height / 2 - (props.text === "" ? 9 : 7.5)}
					size={props.text === "" ? 18 : 15}
				/>
			) : undefined}
			<label
				x={props.width / 2 + (props.icon ? 10 : 0)}
				y={height / 2}
				fontName={fontName}
				fontSize={props.fontSize ?? 12}
				text={props.text}
				color3={props.segmented ? (props.selected ? goTheme.brand : goTheme.muted) : props.primary || props.danger ? goTheme.onAccent : goTheme.buttonText}
			/>
		</node>
	);
}

export function MobileChoiceButton(props: {
	x: number;
	y: number;
	width: number;
	text: string;
	tag?: string;
	selected: boolean;
	disabled?: boolean;
	renderOrder?: number;
	onTapped(): void;
}) {
	return (
		<node
			tag={props.tag}
			x={props.x}
			y={props.y}
			width={props.width}
			height={40}
			anchorX={0}
			anchorY={0}
			renderOrder={props.renderOrder}
			opacity={props.disabled ? 0.45 : 1}
			touchEnabled={!props.disabled}
			swallowTouches={true}
			onTapped={props.disabled ? undefined : props.onTapped}
			onMount={pressFeedback}
		>
			<RoundedSurface
				width={props.width}
				height={40}
				radius={12}
				renderOrder={props.renderOrder === undefined ? undefined : props.renderOrder + 1}
				topColor={props.selected ? goTheme.brand : goTheme.panelRaised}
				bottomColor={props.selected ? goTheme.brand : goTheme.panelRaised}
				borderWidth={goTheme.borderWidth}
				borderColor={props.selected ? goTheme.brand : goTheme.buttonBorder}
			/>
			<draw-node tag={props.tag ? `${props.tag}-radio` : undefined} x={17} y={20}>
				<dot-shape radius={7} color={props.selected ? goTheme.onAccent : goTheme.muted} />
				<dot-shape radius={5} color={props.selected ? goTheme.brand : goTheme.panel} />
				{props.selected ? (
					<draw-node tag={props.tag ? `${props.tag}-radio-dot` : undefined}>
						<dot-shape radius={2.5} color={goTheme.onAccent} />
					</draw-node>
				) : undefined}
			</draw-node>
			<label
				x={32}
				y={20}
				anchorX={0}
				fontName={fontName}
				fontSize={14}
				text={props.text}
				textWidth={props.width - 44}
				alignment={TextAlign.Left}
				color3={props.selected ? goTheme.onAccent : goTheme.buttonText}
			/>
		</node>
	);
}

export function MobilePanelSurface(props: { width: number; height: number; renderOrder?: number }) {
	return (
		<RoundedSurface
			width={props.width}
			height={props.height}
			radius={24}
			bottomRadius={0}
			topColor={goTheme.panel}
			bottomColor={goTheme.panel}
			borderWidth={goTheme.borderWidth}
			borderColor={goTheme.border}
			shadow={true}
			renderOrder={props.renderOrder}
		/>
	);
}
