---
name: screen-adaptation
description: Use when a Dora game, HUD, menu, or full-screen interactive scene must fit desktop windows, phones, tablets, or arbitrary aspect ratios (自适应、黑边/letterbox、刘海安全区、横竖屏、分辨率切换、输入错位); not for pure logic, audio, data, docs, nonvisual fixed widgets, or engine-level viewport work.
---

# Screen Adaptation

Make the game fit the viewport without stretching it. Choose between a fixed design surface with contain/letterbox and a responsive content rect; use responsive layout only where the design can reflow.

## When to Use

- Building a new Dora game or a full-screen scene, HUD, menu, or interactive screen.
- The existing game breaks when the window is resized, the device is rotated, or the same build runs on desktop and phone.
- The user asks for landscape + portrait support, "no stretching", black bars, safe areas, or multi-aspect-ratio verification.
- The UI must stay aligned with the scene, or touch/mouse hit areas drift after resizing.

## When Not to Use

- Pure logic, data, audio, documentation, or a fixed-size nonvisual tool.
- A Love game: use `love-game-development`, including its Full-Screen Adaptation section.
- A Godot game: use `godot-game-development`.
- TIC-80 or another independent runtime: use that runtime's skill/API, not Dora viewport code.
- An offline pipeline that renders a fixed-size video or image sequence; there is no live viewport to adapt.
- Engine/renderer-level letterbox, `.dora/repo.json` display metadata, or player/feed changes. This skill is game-side only.
- A pure UI restyle that does not change the viewport contract; use `ui-design`. Boundary: deciding design resolution, scale policy, bars, safe areas, or input mapping is this skill; changing palette, spacing, or hierarchy is `ui-design`.

## Inspect Before Editing

Read the entry and the existing layout before choosing a policy:

1. Find the real entry (`init.ts`, `init.lua`, `init.yue`, etc.) and the root nodes (`Director.entry`, `Director.ui`, or a project root).
2. Search for existing adaptation: `View.size`, `App.visualSize`, `App.winSize`, `App.safeArea`, `onAppChange`, `camera.zoom`, `scaleX`, `scaleY`, `fitWidth`, `fitHeight`, `letterbox`, `black bar`, `AlignNode`, `Yoga`.
3. Identify the design size and world origin. Is content centered at `(0, 0)`, or laid out from a corner? Does the game use a gameplay camera position that must not be overwritten?
4. Check input: `Touch.location`, `Touch.viewLocation`, `Touch.worldLocation`, full-window input nodes, and any manual coordinate conversion.
5. Check project memory for an orientation or design-size decision: `.agent/plan/PLAN.md`, `.agent/plan/PROGRESS.md`, `.agent/main/`, `AGENTS.md`, docs. If none exists, do not block; state the assumed default.
6. Check whether the engine already provides a content viewport. If `View.size` already equals the intended content area, do not add a second fit or a second set of bars.
7. Check `View.scale`. `View.size` is the scaled game view, `App.bufferSize` is the framebuffer size used by `Director.ui`, and `App.visualSize` is logical.

## Decide

If the request and project do not establish them, use these defaults and state them in the result:

- Landscape-first action/racing game: `1920x1080`.
- Portrait-first one-thumb game: `1080x1920`.
- Orientation-agnostic: keep one design surface and contain; reflow only if the layout genuinely benefits.
- Policy: contain (preserve aspect, fit both axes, bars when needed) is the safe default for scene-only games. For UI-heavy games, prefer a responsive content rect when the extra space can be used without distorting sprites or text.
- `fitWidth` / `fitHeight` are valid only when the user explicitly accepts cropping or overflow.
- Never scale X and Y independently.

Choose the implementation shape from the project, not from a template:

| Project shape | Default approach |
| --- | --- |
| 2D scene only | Camera `zoom` to the contain scale; center the design surface; draw screen-space bars if visible letterboxing is required. |
| UI-heavy or mixed | Prefer a responsive content rect (min/max design width) with one uniform scale and reflowed containers; keep sprites/text uniformly scaled. Use contain + bars only where reflow would harm the game. Lay out screen-space HUD in `Director.ui`; map safe areas into the active coordinate space. |
| AlignNode / Yoga UI | Adapt the root's size/position and layout properties; do not scale the whole tree unless you also handle hit testing. An `AlignNode(true)` root fills the whole window, including letterbox areas: put a content-sized child inside it, or shrink the HUD in `onAlignLayout`. Verify the root does not cover the bars. |
| 3D | Adapt the camera projection/FOV or render to a fixed-aspect target; do not apply 2D `camera.zoom` blindly. |
| Host scene (Love/Godot) | Read `love-game-development` or `godot-game-development` first. This skill only handles the host-side one-time fit; do not adapt inside both the host and the child runtime. |

Prefer one small adapter function or module. Do not scatter magic numbers through the scene.

## Implement

- Apply adaptation at the real entry path before the first presented frame. Check `View.size` and `App.bufferSize` again on subsequent frames and recompute when either size changes. Some resize paths report `Size` before the new dimensions are available.
- Use `View.size` for the camera/world scale. Use `App.visualSize` only when converting logical/OS coordinates. Use `App.winSize` only for window-level input or test harnesses.
- Center explicitly. If content is centered at `(0, 0)`, setting `camera.position = Vec2(0, 0)` is safe only when the game does not use the camera position for gameplay. Otherwise wrap the scene in a content root and offset that root.
- Do not rely on `camera.zoom` alone to create visible bars. Zoom preserves scale; the area outside the design rect still shows scene or background.
- Scaling a content root can leave child world transforms stale after a same-mode resize in some engine versions (measured in Dora SSR 1.10.2.7, 2026-12-02). Prefer camera zoom for a scene-only game. If you use a root scale, rebuild or refresh the affected transforms and test 1600x900 -> 2400x1080, not only orientation changes.
- Draw letterbox bars in `Director.ui` using four `DrawNode` rectangles. Convert content bounds from the centered game view to framebuffer coordinates using `App.bufferSize / View.size` per axis. Keep bars outside the scaled content root and above any full-screen background.
- Keep touch hit areas aligned with the visible content. `Touch.location` is node-local; `Touch.viewLocation` uses `View.size` units with a bottom-left origin. Subtract half of each view dimension and compare with the centered content rect in game-view units. If a full-window input node receives touches, reject events outside the content rect or attach input to a content-sized node.
- Respect `App.safeArea` for notches, rounded corners, and system bars. On desktop it is the full visual rect; on mobile it contains insets. Convert it into the coordinate space where the HUD lives before insetting. If mobile/notch support is in scope and you did not map it, report that as an unverified limitation instead of claiming full phone support.
- Avoid double adaptation. If the engine/content viewport already crops the game, do not apply another camera fit or another set of bars.
- Do not assume the game clear color is black. Use an explicit bar color and keep it consistent.

### Minimal verified pattern

This is the verified 2D scene pattern; adapt names and structure. It assumes the design content is centered at the world origin. Full math and coordinate-space notes are in `references/dora-letterbox.md`.

```ts
import { App, Color, Director, DrawNode, Rect, Size, TypeName, Vec2, View, tolua } from "Dora";

const DESIGN_W = 1920;
const DESIGN_H = 1080;
const BAR = Color(8, 10, 14, 255);

const bars = DrawNode();
bars.addTo(Director.ui);

let lastViewWidth = 0;
let lastViewHeight = 0;
let lastBufferWidth = 0;
let lastBufferHeight = 0;

const ensureFit = () => {
	const { width: vw, height: vh } = View.size;
	const { width: bw, height: bh } = App.bufferSize;
	if (vw <= 0 || vh <= 0 || bw <= 0 || bh <= 0) return;
	if (vw === lastViewWidth && vh === lastViewHeight && bw === lastBufferWidth && bh === lastBufferHeight) return;
	lastViewWidth = vw;
	lastViewHeight = vh;
	lastBufferWidth = bw;
	lastBufferHeight = bh;

	const scale = Math.min(vw / DESIGN_W, vh / DESIGN_H);
	const camera = tolua.cast(Director.currentCamera, TypeName.Camera2D);
	if (camera) {
		camera.zoom = scale;
		// Precondition: content is centered at the world origin and gameplay does not
		// drive camera.position. If it does (follow/shake/pan), skip this line and
		// offset a content root instead.
		camera.position = Vec2(0, 0);
	}

	// Map centered game-view coordinates to the UI camera's framebuffer coordinates.
	const cw = DESIGN_W * scale * (bw / vw);
	const ch = DESIGN_H * scale * (bh / vh);
	const left = -bw / 2;
	const right = bw / 2;
	const bottom = -bh / 2;
	const top = bh / 2;
	const contentLeft = -cw / 2;
	const contentRight = cw / 2;
	const contentBottom = -ch / 2;
	const contentTop = ch / 2;

	bars.clear();
	if (contentLeft > left) bars.drawRect(Rect(Vec2(left, bottom), Size(contentLeft - left, bh)), BAR);
	if (contentRight < right) bars.drawRect(Rect(Vec2(contentRight, bottom), Size(right - contentRight, bh)), BAR);
	if (contentBottom > bottom) bars.drawRect(Rect(Vec2(left, bottom), Size(bw, contentBottom - bottom)), BAR);
	if (contentTop < top) bars.drawRect(Rect(Vec2(left, contentTop), Size(bw, top - contentTop)), BAR);
};

ensureFit();
bars.schedule(() => {
	ensureFit();
	return false;
});
```

If the game uses a content root instead of a camera, scale that root once and use the same content-rect math for bars and hit testing.

## Verify

Do not claim adaptation from code inspection alone. Build and exercise the real entry.

1. Build the authored entry with the project's normal build path.
2. Run at least 16:9, 4:3, 9:16, and 1:1. Add a tall phone ratio such as 19.5:9 when available. Also run one same-mode resize (for example 1600x900 -> 2400x1080) and one orientation change (for example 1080x1920 -> 1920x1080); these catch stale transform and stale `View.size` bugs that first-frame captures miss.
3. Exercise both resize transitions while the same entry instance is running. After each resize, read back `App.winSize`, `View.size`, `App.visualSize`, `App.safeArea`, the applied scale, and the content rect. Assert aspect, bounds, centering, and expected scale after the new size settles. If the platform clamps the requested window, report the size actually exercised and mark the requested size unverified. Check that gameplay state survives the transition.
4. For visual review, use the capture command in `references/acceptance.md`. Prioritize representative landscape and portrait views. Each `previewGame` call starts the entry and captures at the requested times. Use one batch per target window unless a test harness changes the viewport during that same run.
5. Inspect available captures for stretch, clipping, centering, clear bars, and readable HUD. If the game uses a non-default `View.scale`, capture at that scale and check that the bars cover every pixel from the content edge to the framebuffer edge. Exercise mouse and touch hit areas separately, including a press inside the content and one in a bar. Report geometry, visual, and input evidence separately.
6. Exercise the core loop (for example bet -> race -> settle -> restart), not only the first frame. A screenshot does not prove gameplay.
7. When measuring node bounds in test code, `Node.convertToWorldSpace` already includes the node anchor. Do not add the anchor offset a second time.
8. Restore `App.winSize` and `App.fullScreen` to the user's original values after testing. Do not commit `.agent/vision` artifacts into the repository. Do not silently lower the design resolution to make text fit; report that as a design decision.

If `execute_command` is unavailable, use the normal project runner. Mark runtime checks as unverified if the entry cannot be run.

`references/acceptance.md` contains the matrix, rubric, and failure signatures. Score each rubric dimension and report the 0-14 total; below 10 is not fully adapted.

## Output

Report:

- chosen orientation, design size, and policy, or the defaults you assumed;
- files changed and the single place adaptation is applied;
- coordinate spaces used (`View.size`, `App.visualSize`, `App.safeArea`);
- viewports actually tested, how each was verified (visual vs geometry-only), and evidence paths;
- core-loop checks performed;
- the acceptance score and remaining limitations or unverified cases.
