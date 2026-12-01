import { goTheme } from "Dev/Mobile/Theme";
import { React } from "DoraX";
import { DrawNode } from "Dora";
import { paintSurface, type SurfaceStyle } from "Dev/Mobile/Surface";

export function NativeRoundedSurface(props: SurfaceStyle & {width: number; height: number; radius: number; renderOrder?: number}) {
	return <custom-node renderOrder={props.renderOrder} onCreate={() => {
		const draw = DrawNode();
		paintSurface(draw, props.width, props.height, props.radius, props);
		return draw;
	}} />;
}

export function NativePanelSurface(props: {width: number; height: number; renderOrder?: number}) {
	return <NativeRoundedSurface {...props} radius={24} topColor={goTheme.panelRaised} bottomColor={goTheme.panel} borderColor={goTheme.border} shadow={true} />;
}

export function NativeDownloadProgress(props: {x: number; y: number; width: number; progress: number; renderOrder?: number}) {
	const filled = props.width * math.max(0, math.min(1, props.progress));
	return <draw-node x={props.x} y={props.y} renderOrder={props.renderOrder}>
		<rect-shape centerX={props.width / 2} width={props.width} height={6} fillColor={goTheme.border} />
		{filled > 0 ? <rect-shape centerX={filled / 2} width={filled} height={6} fillColor={goTheme.brand} /> : undefined}
	</draw-node>;
}

export function NativeButton(props: {tag?: string; x: number; y: number; width: number; height?: number; text: string; fontSize?: number; primary?: boolean; renderOrder?: number; onTapped(): void}) {
	const height = props.height ?? 48;
	return <node tag={props.tag} x={props.x} y={props.y} width={props.width} height={height} anchorX={0} anchorY={0} touchEnabled={true} swallowTouches={true} onTapped={props.onTapped}>
		<NativeRoundedSurface width={props.width} height={height} radius={14} renderOrder={props.renderOrder}
			topColor={props.primary ? goTheme.brand : goTheme.panelRaised} bottomColor={props.primary ? goTheme.brand : goTheme.panelRaised}
			borderColor={props.primary ? goTheme.brand : goTheme.border} shadow={props.primary} />
		<label x={props.width / 2} y={height / 2} renderOrder={0} fontName="sarasa-mono-sc-regular" fontSize={props.fontSize ?? 17} text={props.text} color3={props.primary ? goTheme.onAccent : goTheme.text} />
	</node>;
}
