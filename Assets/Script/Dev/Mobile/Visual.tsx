import { goTheme } from "Dev/Mobile/Theme";
import { React } from "DoraX";
import { Color, DrawNode, Node, Size, Vec2, View } from "Dora";
import { goIconMeshes, goIconSize, type GoIconMesh, type GoIconName } from "Dev/Mobile/GoIconPaths";
export type { GoIconName } from "Dev/Mobile/GoIconPaths";
const nvg = require("nvg") as typeof import("nvg");

interface RoundedSurfaceProps {
	x?: number;
	y?: number;
	width: number;
	height: number;
	radius: number;
	bottomRadius?: number;
	fillColor?: number;
	topColor?: number;
	bottomColor?: number;
	borderWidth?: number;
	borderColor?: number;
	shadow?: boolean;
	opacity?: number;
	renderOrder?: number;
}

/** NanoVG surface following Dora-Example/UIX's PaintNode + roundedPanel pattern. */
export function RoundedSurface(props: RoundedSurfaceProps) {
	const onCreate = () => {
		const node = Node();
		node.anchor = Vec2.zero;
		node.size = Size(props.width, props.height);
		node.onRender(() => {
			nvg.Save();
			nvg.ApplyTransform(node);
			const radius = math.max(0, math.min(props.radius, props.width / 2, props.height / 2));
			if (props.shadow) {
				nvg.BeginPath();
				nvg.RoundedRect(2, -3, props.width, props.height, radius);
				nvg.FillColor(Color(0x52000000));
				nvg.Fill();
			}
			nvg.BeginPath();
			nvg.RoundedRect(0, 0, props.width, props.height, radius);
			if (props.topColor !== undefined && props.bottomColor !== undefined) {
				nvg.FillPaint(nvg.LinearGradient(0, props.height, 0, 0, Color(props.topColor), Color(props.bottomColor)));
			} else {
				nvg.FillColor(Color(props.fillColor ?? 0xffffffff));
			}
			nvg.Fill();
			const borderWidth = props.borderWidth ?? 0;
			if (borderWidth > 0) {
				nvg.BeginPath();
				nvg.RoundedRect(
					borderWidth / 2,
					borderWidth / 2,
					props.width - borderWidth,
					props.height - borderWidth,
					math.max(0, radius - borderWidth / 2),
				);
				nvg.StrokeWidth(borderWidth);
				nvg.StrokeColor(Color(props.borderColor ?? 0xffffffff));
				nvg.Stroke();
			}
			nvg.Restore();
			return false;
		});
		return node;
	};
	return (
		<custom-node
			x={props.x ?? 0}
			y={props.y ?? 0}
			width={props.width}
			height={props.height}
			opacity={props.opacity ?? 1}
			renderOrder={props.renderOrder}
			onCreate={onCreate}
		/>
	);
}

export function VerticalGradient(props: { x?: number; y?: number; width: number; height: number; topColor: number; bottomColor: number }) {
	if (props.topColor === props.bottomColor) {
		return <draw-node x={props.x ?? 0} y={props.y ?? 0} anchorX={0} anchorY={0}>
			<rect-shape centerX={props.width / 2} centerY={props.height / 2} width={props.width} height={props.height} fillColor={props.topColor} />
		</draw-node>;
	}
	const onCreate = () => {
		const node = Node();
		node.anchor = Vec2.zero;
		node.size = Size(props.width, props.height);
		node.onRender(() => {
			nvg.Save();
			nvg.ApplyTransform(node);
			nvg.BeginPath();
			nvg.Rect(0, 0, props.width, props.height);
			nvg.FillPaint(nvg.LinearGradient(0, props.height, 0, 0, Color(props.topColor), Color(props.bottomColor)));
			nvg.Fill();
			nvg.Restore();
			return false;
		});
		return node;
	};
	return <custom-node x={props.x ?? 0} y={props.y ?? 0} width={props.width} height={props.height} onCreate={onCreate} />;
}

export function roundedRectVerts(width: number, height: number, radius: number, bottomRadius = radius) {
	const r = math.max(0, math.min(radius, width / 2, height / 2));
	const b = math.max(0, math.min(bottomRadius, width / 2, height / 2));
	const verts: Vec2.Type[] = [];
	const corners = [
		{ x: width - b, y: b, r: b, start: -math.pi / 2 },
		{ x: width - r, y: height - r, r, start: 0 },
		{ x: r, y: height - r, r, start: math.pi / 2 },
		{ x: b, y: b, r: b, start: math.pi },
	];
	for (const corner of corners) {
		for (let step = 0; step <= 12; step++) {
			const angle = corner.start + (step * math.pi) / 24;
			verts.push(Vec2(corner.x + math.cos(angle) * corner.r, corner.y + math.sin(angle) * corner.r));
		}
	}
	return verts;
}

/** Stencil-only rounded path for clipping sprites and other scene nodes. */
export function RoundedStencil(props: { width: number; height: number; radius: number }) {
	const {width, height, radius} = props;
	const verts = radius === 0
		? [Vec2(width, 0), Vec2(width, height), Vec2(0, height), Vec2.zero]
		: roundedRectVerts(width, height, radius);
	return (
		<draw-node>
			<polygon-shape verts={verts} fillColor={0xffffffff} />
		</draw-node>
	);
}

type SurfaceVertex = [Vec2.Type, Color.Type];
const surfaceMeshes = new Map<string, {faces: SurfaceVertex[][]; shadows: Vec2.Type[][]}>();

function buildSurfaceMesh(props: RoundedSurfaceProps) {
	const w = props.width,
		h = props.height;
	const top = Color(props.topColor ?? props.fillColor ?? 0xffffffff);
	const bottom = Color(props.bottomColor ?? props.fillColor ?? 0xffffffff);
	const shade = (y: number) => {
		const t = math.max(0, math.min(1, y / math.max(1, h)));
		return (
			math.floor(bottom.a + (top.a - bottom.a) * t) * 0x1000000 +
			math.floor(bottom.r + (top.r - bottom.r) * t) * 0x10000 +
			math.floor(bottom.g + (top.g - bottom.g) * t) * 0x100 +
			math.floor(bottom.b + (top.b - bottom.b) * t)
		);
	};
	const faded = (c: number) => c % 0x1000000;
	const loop = (inset: number) =>
		roundedRectVerts(
			math.max(0, w - 2 * inset),
			math.max(0, h - 2 * inset),
			math.max(0, props.radius - inset),
			math.max(0, (props.bottomRadius ?? props.radius) - inset),
		).map((p) => Vec2(p.x + inset, p.y + inset));
	const faces: SurfaceVertex[][] = [];
	const ring = (outer: number, inner: number, outerColor: (y: number) => number, innerColor: (y: number) => number) => {
		const vertices = (points: Vec2.Type[], color: (y: number) => number) =>
			points.map((p): SurfaceVertex => [p, Color(color(p.y))]);
		const a = vertices(loop(outer), outerColor),
			b = vertices(loop(inner), innerColor);
		for (let i = 0; i < a.length; i++) {
			const j = (i + 1) % a.length;
			// Start the fan at the shared diagonal to keep the same triangles.
			faces.push([b[i], a[i], a[j], b[j]]);
		}
	};
	const edge = 0.6,
		inner = loop(edge);
	const fill: SurfaceVertex[] = [[Vec2(w / 2, h / 2), Color(shade(h / 2))]];
	for (const p of inner) fill.push([p, Color(shade(p.y))]);
	fill.push(fill[1]);
	faces.push(fill);
	ring(-0.2, edge, (y) => faded(shade(y)), shade);
	const border = props.borderWidth ?? 0,
		ink = props.borderColor ?? 0xffffffff;
	if (border > 0) {
		ring(
			-0.25,
			0.4,
			() => faded(ink),
			() => ink,
		);
		if (border > 0.8)
			ring(
				0.4,
				border - 0.4,
				() => ink,
				() => ink,
			);
		ring(
			math.max(0.4, border - 0.4),
			border + 0.25,
			() => ink,
			() => faded(ink),
		);
	}
	return {faces, shadows: props.shadow ? [5, 4, 3, 2, 1].map(i => loop(-i)) : []};
}

/** Ordered surfaces with a subpixel alpha fringe instead of hard polygon strokes. */
export function SceneSurface(props: RoundedSurfaceProps) {
	const key = [props.width, props.height, props.radius, props.bottomRadius ?? props.radius,
		props.topColor ?? props.fillColor ?? 0xffffffff, props.bottomColor ?? props.fillColor ?? 0xffffffff,
		props.borderWidth ?? 0, props.borderColor ?? 0xffffffff, props.shadow ? 1 : 0].join(":");
	let mesh = surfaceMeshes.get(key);
	if (mesh === undefined) {
		mesh = buildSurfaceMesh(props);
		// Bound geometry retained across responsive layouts and transient panels.
		if (surfaceMeshes.size >= 64) surfaceMeshes.clear();
		surfaceMeshes.set(key, mesh);
	}
	const {faces, shadows} = mesh;
	return (
		<node x={props.x ?? 0} y={props.y ?? 0} opacity={props.opacity ?? 1} renderOrder={props.renderOrder}>
			{shadows.map(verts => (
				<draw-node y={-2}>
					<polygon-shape verts={verts} fillColor={0x023b452f} />
				</draw-node>
			))}
			<draw-node onMount={node => {
				for (const face of faces) node.drawVertices(face);
			}} />
		</node>
	);
}

type IconVertex = [Vec2.Type, Color.Type];

function between(a: Vec2.Type, b: Vec2.Type, t: number) {
	return Vec2(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t);
}

function drawCornerEdge(icon: DrawNode.Type, insideA: IconVertex, outsideA: IconVertex,
	insideB: IconVertex, outsideB: IconVertex, alphaA: number | undefined, alphaB: number | undefined, halfPixel: number) {
	// At a re-entrant corner a pixel covers ink on two sides. Sample that extra coverage
	// within half a pixel of the join, using disjoint triangles so translucent tints blend once.
	function section(t: number, middle = 0.5): IconVertex[] {
		const inside = between(insideA[0], insideB[0], t);
		const outside = between(outsideA[0], outsideB[0], t);
		const colorAt = (coverage: number) => Color(255, 255, 255, math.floor(255 * coverage + 0.5));
		return [
			[inside, insideA[1]],
			[between(outside, inside, 0.75), colorAt(0.75 + 0.75 * (middle - 0.5))],
			[between(outside, inside, 0.5), colorAt(middle)],
			[outside, outsideA[1]],
		];
	}
	let previous = section(0, alphaA);
	const end = section(1, alphaB);
	const length = previous[2][0].distance(end[2][0]);
	function connect(next: IconVertex[]) {
		for (let k = 0; k < 3; k++) {
			icon.drawVertices([previous[k], next[k], next[k + 1], previous[k + 1]]);
		}
		previous = next;
	}
	const correctedEnds = (alphaA !== undefined ? 1 : 0) + (alphaB !== undefined ? 1 : 0);
	if (length > halfPixel * correctedEnds) {
		const t = halfPixel / length;
		if (alphaA !== undefined) connect(section(t));
		if (alphaB !== undefined) connect(section(1 - t));
	}
	connect(end);
}

function drawIconMesh(icon: DrawNode.Type, mesh: GoIconMesh, size: number, halfPixel: number) {
	const scale = size / goIconSize;
	const solid = Color(0xffffffff);
	const clear = Color(0x00ffffff);
	const inner: IconVertex[] = [];
	const outer: IconVertex[] = [];
	const corners: Partial<Record<number, number>> = {};
	for (let k = 0; k < mesh.corners.length; k += 2) {
		corners[mesh.corners[k]] = mesh.corners[k + 1] / 255;
	}
	for (let i = 0; i < mesh.vertices.length; i += 4) {
		const x = mesh.vertices[i] * scale;
		const y = size - mesh.vertices[i + 1] * scale;
		const dx = mesh.vertices[i + 2] * halfPixel;
		const dy = -mesh.vertices[i + 3] * halfPixel;
		inner.push([Vec2(x - dx, y - dy), solid]);
		outer.push([Vec2(x + dx, y + dy), clear]);
	}
	icon.clear();
	for (let i = 0; i < mesh.indices.length; i += 3) {
		icon.drawVertices([inner[mesh.indices[i]], inner[mesh.indices[i + 1]], inner[mesh.indices[i + 2]]]);
	}
	// Each boundary, including holes, gets one coverage ramp centered on the SVG outline.
	let start = 0;
	for (const count of mesh.rings) {
		const end = start + count;
		for (let i = start; i < end; i++) {
			const next = i + 1 === end ? start : i + 1;
			if (corners[i] !== undefined || corners[next] !== undefined) {
				drawCornerEdge(icon, inner[i], outer[i], inner[next], outer[next], corners[i], corners[next], halfPixel);
			} else {
				icon.drawVertices([inner[i], inner[next], outer[next], outer[i]]);
			}
		}
		start = end;
	}
}

/** Render tintable, antialiased Lucide geometry in normal scene order. */
export function createGoIcon(name: GoIconName, size: number, color = goTheme.buttonText) {
	const icon = DrawNode();
	icon.size = Size(size, size);
	const tint = Color(color);
	icon.color3 = tint.toColor3();
	icon.opacity = tint.opacity;

	const mesh = goIconMeshes[name];
	let lastHalfPixel = 0;
	// A negative-order child runs before DrawNode submits, including the first offscreen render.
	const beforeDraw = Node();
	icon.addChild(beforeDraw, -1);
	beforeDraw.onRender(() => {
		const origin = icon.convertToWorldSpace(Vec2.zero);
		const pixelsPerUnit = origin.distance(icon.convertToWorldSpace(Vec2(1, 0))) * View.scale;
		if (pixelsPerUnit > 0) {
			const halfPixel = math.min(0.5 / pixelsPerUnit, size / goIconSize);
			// Reuse the mesh during small press animations as long as its fringe stays within 0.1 px.
			if (math.abs(halfPixel - lastHalfPixel) > halfPixel * 0.1) {
				lastHalfPixel = halfPixel;
				drawIconMesh(icon, mesh, size, halfPixel);
			}
		}
		return false;
	});
	return icon;
}

export function GoIcon(props: { name: GoIconName; x?: number; y?: number; size?: number; color?: number }) {
	const size = props.size ?? 20;
	return (
		<custom-node
			x={(props.x ?? 0) + size / 2}
			y={(props.y ?? 0) + size / 2}
			onCreate={() => createGoIcon(props.name, size, props.color)}
		/>
	);
}
