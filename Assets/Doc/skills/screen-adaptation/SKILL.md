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
7. Check `View.scale`. `View.size` is in buffer/scaled pixels; `App.visualSize` is logical. Do not mix them in one conversion.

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

- Apply adaptation at the real entry path before the first presented frame, and recompute on `Director.entry.onAppChange` when `name === "Size"`. Some resize paths call the callback before `View.size` reflects the new size. Prefer a cheap per-frame `ensureFit()` that compares `View.size` with the last applied size and returns immediately when unchanged, or defer one frame.
- Use `View.size` for the camera/world scale. Use `App.visualSize` only when converting logical/OS coordinates. Use `App.winSize` only for window-level input or test harnesses.
- Center explicitly. If content is centered at `(0, 0)`, setting `camera.position = Vec2(0, 0)` is safe only when the game does not use the camera position for gameplay. Otherwise wrap the scene in a content root and offset that root.
- Do not rely on `camera.zoom` alone to create visible bars. Zoom preserves scale; the area outside the design rect still shows scene or background.
- Scaling a content root can leave child world transforms stale after a same-mode resize in some engine versions (measured in Dora SSR 1.10.2.7, 2026-12-02). Prefer camera zoom for a scene-only game. If you use a root scale, rebuild or refresh the affected transforms and test 1600x900 -> 2400x1080, not only orientation changes.
- Draw letterbox bars in screen space, normally `Director.ui`, using four `DrawNode` rectangles around the content rect. Do not draw bars inside the scaled content root, where they will scale and clip. Do not let a full-screen background root cover the bars.
- Keep touch hit areas aligned with the visible content. `Touch.location` is node-local; `Touch.viewLocation` is view-logical. If a full-window input node receives touches, reject events outside the content rect or attach input to a content-sized node.
- Respect `App.safeArea` for notches, rounded corners, and system bars. On desktop it is the full visual rect; on mobile it contains insets. Convert it into the coordinate space where the HUD lives before insetting. If mobile/notch support is in scope and you did not map it, report that as an unverified limitation instead of claiming full phone support.
- Avoid double adaptation. If the engine/content viewport already crops the game, do not apply another camera fit or another set of bars.
- Do not assume the game clear color is black. Use an explicit bar color and keep it consistent.
- If `View.scale` is changed by the game, recompute the content rect after the change; `View.size` is buffer divided by scale.

### Minimal verified pattern

This is the verified 2D scene pattern; adapt names and structure. It assumes the design content is centered at the world origin. Full math and coordinate-space notes are in `references/dora-letterbox.md`.

```ts
import { Color, Director, DrawNode, Rect, Size, TypeName, Vec2, View, tolua } from "Dora";

const DESIGN_W = 1920;
const DESIGN_H = 1080;
const BAR = Color(8, 10, 14, 255);

const bars = DrawNode();
bars.addTo(Director.ui);

const fit = () => {
	const vw = View.size.width;
	const vh = View.size.height;
	const scale = Math.min(vw / DESIGN_W, vh / DESIGN_H);
	const camera = tolua.cast(Director.currentCamera, TypeName.Camera2D);
	if (camera) {
		camera.zoom = scale;
		// Precondition: content is centered at the world origin and gameplay does not
		// drive camera.position. If it does (follow/shake/pan), skip this line and
		// offset a content root instead.
		camera.position = Vec2(0, 0);
	}

	const cw = DESIGN_W * scale;
	const ch = DESIGN_H * scale;
	const left = -vw / 2;
	const right = vw / 2;
	const bottom = -vh / 2;
	const top = vh / 2;
	const contentLeft = -cw / 2;
	const contentRight = cw / 2;
	const contentBottom = -ch / 2;
	const contentTop = ch / 2;

	bars.clear();
	if (contentLeft > left) bars.drawRect(Rect(Vec2(left, bottom), Size(contentLeft - left, vh)), BAR);
	if (contentRight < right) bars.drawRect(Rect(Vec2(contentRight, bottom), Size(right - contentRight, vh)), BAR);
	if (contentBottom > bottom) bars.drawRect(Rect(Vec2(left, bottom), Size(vw, contentBottom - bottom)), BAR);
	if (contentTop < top) bars.drawRect(Rect(Vec2(left, contentTop), Size(vw, top - contentTop)), BAR);
};

fit();
Director.entry.onAppChange((name) => {
	if (name === "Size") fit();
});
```

If the game uses a content root instead of a camera, scale that root once and use the same content-rect math for bars and hit testing.

## Verify

Do not claim adaptation from code inspection alone. Build and exercise the real entry.

1. Build the authored entry with the project's normal build path.
2. Run at least 16:9, 4:3, 9:16, and 1:1. Add a tall phone ratio such as 19.5:9 when available. Also run one same-mode resize (for example 1600x900 -> 2400x1080) and one orientation change (for example 1080x1920 -> 1920x1080); these catch stale transform and stale `View.size` bugs that first-frame captures miss.
3. In a Dora Agent `execute_command` Lua task, resize the desktop window and capture the real entry:

```lua
App.fullScreen = false
App.winSize = Size(1024, 768)
sleep(1)
local r = previewGame({entry = "init.ts", captureAtSeconds = {1}})
print(r.success, r.message or "", r.files and table.concat(r.files, ",") or "")
```

`previewGame` allows 1-3 increasing capture times from 0 to 10 seconds, saves PNGs under `.agent/vision`, has a 40-second internal timeout, and has a task budget of 3 batches / 6 frames. Do not mix it with `enterEntryAsync` in the same command. If the budget would exceed 6 frames, prioritize 16:9, 9:16, 4:3 (3 frames) + one same-mode resize + one orientation change (2 frames) = 5 frames / 2 batches; use deterministic geometry assertions for the remaining ratios and label them geometry-verified, not visually verified.

4. Read back the runtime values after each resize: `View.size`, `App.visualSize`, `App.safeArea`, applied `camera.zoom`, and the content rect. If the requested `App.winSize` was clamped by the display and the read-back differs, mark that viewport not verified instead of treating the screenshot as proof. Assert the content aspect and bounds numerically before judging appearance.
5. If image analysis is available, inspect each capture for stretched sprites/text, clipped critical HUD, centering, stable bars, safe-area content, and touch/mouse hits. If image analysis is not available, do not claim visual pass; report the captures and the deterministic geometry results separately, and list visual judgment as unverified.
6. Exercise the core loop (for example bet -> race -> settle -> restart), not only the first frame. A screenshot does not prove gameplay.
7. When measuring node bounds in test code, `Node.convertToWorldSpace` already includes the node anchor. Do not add the anchor offset a second time.
8. Restore `App.winSize` and `App.fullScreen` to the user's original values after testing. Do not commit `.agent/vision` artifacts into the repository. Do not silently lower the design resolution to make text fit; report that as a design decision.

If `execute_command` is unavailable, make the source changes and explicitly report "not run, not verified"; do not claim adaptation passed.

`references/acceptance.md` contains the matrix, rubric, and failure signatures. Score each rubric dimension and report the 0-14 total; below 10 is not fully adapted.

## Output

Report:

- chosen orientation, design size, and policy, or the defaults you assumed;
- files changed and the single place adaptation is applied;
- coordinate spaces used (`View.size`, `App.visualSize`, `App.safeArea`);
- viewports actually tested, how each was verified (visual vs geometry-only), and evidence paths;
- core-loop checks performed;
- the acceptance score and remaining limitations or unverified cases.
