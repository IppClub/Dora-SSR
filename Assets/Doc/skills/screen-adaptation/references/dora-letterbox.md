# Dora Letterbox and Coordinate Notes

These notes were verified against a real Dora SSR 1.10.2.7 Windows run on 2026-12-02. Re-measure if the engine or viewport semantics change.

## Coordinate spaces

| API | Meaning | What to use it for |
| --- | --- | --- |
| `View.size` | Game-facing view size used by the 2D camera. The engine rounds each framebuffer dimension down after dividing by `View.scale`. | Camera zoom, game-view content rect, `Touch.viewLocation`. |
| `App.bufferSize` | Actual framebuffer dimensions in pixels. `Director.ui` uses these dimensions with its origin at the center. | Screen-space bars and HUD under `Director.ui`. |
| `App.visualSize` | Logical window size after device-pixel-ratio conversion. | OS/logical coordinates, converting `App.safeArea`. |
| `App.winSize` | Size in SDL window units. On high-DPI desktops it can differ from buffer pixels. Settable on desktop; not on Android/iOS. | Window-level input, test harness resize. |
| `App.safeArea` | `Rect` in visual coordinates, bottom-left origin, already excluding system insets. Desktop returns the full visual rect. [source: `Source/Basic/Application.cpp`; the mobile inset sign is not device-verified] | HUD/button insets on mobile. |

Measured example: a 1024x768 desktop window reported `App.winSize = 1024x768`, `View.size = 1024x768`, `App.visualSize = 683x512`, and `App.safeArea = (0,0,683,512)`. `App.devicePixelRatio` was about 1.5. Do not assume `View.size == App.visualSize`.

After assigning `App.winSize`, wait at least one frame before reading sizes or capturing:

```lua
App.fullScreen = false
App.winSize = Size(1024, 768)
sleep(1)
```

## Contain math

```text
scale = min(View.size.width / DESIGN_W, View.size.height / DESIGN_H)
contentW = DESIGN_W * scale
contentH = DESIGN_H * scale
```

The content rect is centered at `(0, 0)` in game-view coordinates:

```text
left   = -View.size.width / 2
right  =  View.size.width / 2
bottom = -View.size.height / 2
top    =  View.size.height / 2
contentLeft   = -contentW / 2
contentRight  =  contentW / 2
contentBottom = -contentH / 2
contentTop    =  contentH / 2
```

For a 1920x1080 design:

| Window | Scale | Content rect | Bars |
| --- | --- | --- | --- |
| 1920x1080 | 1.0000 | 1920x1080 | none |
| 1024x768 | 0.5333 | 1024x576 | 96 px top/bottom |
| 1080x1920 | 0.5625 | 1080x607.5 | 656.25 px top/bottom |
| 1080x1080 | 0.5625 | 1080x607.5 | 236.25 px top/bottom |

These four cases were captured and visually checked; the content stayed centered and unstretched. [measured 1.10.2.7]

## Reflow vs bars

Contain + bars is the safe default, but it is not the only good answer. For a UI-heavy game, a responsive content width with one uniform scale can use a wide window without stretching: keep a minimum and maximum design width, reflow cards/panels, and keep sprites and text uniformly scaled. In the 2026-12-02 probe and a real horse-racing build, a responsive 720-1440 design width filled 4:3 and 1:1 windows better than a fixed 16:9 surface with large bars.

Choose reflow when containers can move without changing the game's composition. Choose contain + bars when the scene is a fixed composition, when gameplay coordinates must stay identical, or when reflow would make the game harder to read. Either way, do not scale X and Y independently.

## Stale resize and transform cases

A real 2400x1080 same-mode resize exposed two issues that first-frame captures miss:

- `Director.entry.onAppChange("Size")` can run before `View.size` reflects the new size. A cheap per-frame `ensureFit()` that compares `View.size` with the last applied size and returns immediately when unchanged is safer than an event-only fit.
- Scaling a content root can leave child world transforms stale after a same-mode resize in some engine versions. Prefer camera `zoom` for a scene-only game. If you keep a root scale, rebuild or refresh the affected transforms, and test 1600x900 -> 2400x1080 in addition to orientation changes.

When measuring node bounds in test code, `Node.convertToWorldSpace` already includes the node anchor. Do not add the anchor offset a second time.

If the project uses `AlignNode`/Yoga, adapt the root size and layout properties instead of scaling the whole tree; verify that the root does not extend over the letterbox area. If a full-screen background is drawn under the content root, put the bars above it in `Director.ui`.

## Camera

```ts
const camera = tolua.cast(Director.currentCamera, TypeName.Camera2D);
if (camera) {
	camera.zoom = Math.min(View.size.width / DESIGN_W, View.size.height / DESIGN_H);
}
```

`camera.zoom` changes scale only. It does not create visible bars and does not by itself fix centering.

- If the game's content is centered at the world origin and the camera position is free, set `camera.position = Vec2(0, 0)`.
- If gameplay uses the camera position (follow camera, shake, pan), do not overwrite it. Wrap the scene in a content root, offset that root by `-designCenter`, and leave the gameplay camera alone.
- If the world is laid out from a corner, translate the content root so the design center maps to the view center.

## Bars in screen space

`Director.ui` uses a centered framebuffer projection independent of the game camera's zoom. Multiply the centered content rect's X coordinates by `App.bufferSize.width / View.size.width` and its Y coordinates by `App.bufferSize.height / View.size.height`. Draw from those inner edges to the outer framebuffer bounds `±App.bufferSize.width / 2` and `±App.bufferSize.height / 2`. The measured ratios account for rounding in `View.size`. The minimal `DrawNode` pattern is in `SKILL.md`.

Do not put bars under a scaled content root, and do not let a full-screen background root cover them. Do not use the game clear color as the bar color without checking it.

## Safe area

`App.safeArea` is in visual coordinates with a bottom-left origin. The origin comes from the engine source; a desktop full-screen rect cannot distinguish bottom-left from top-left, so verify the sign on a notched device before relying on it. For a HUD under `Director.ui`, convert it to centered framebuffer coordinates:

```ts
const { width, height } = App.bufferSize;
const sx = width / App.visualSize.width;
const sy = height / App.visualSize.height;
const safeLeft = App.safeArea.x * sx - width / 2;
const safeBottom = App.safeArea.y * sy - height / 2;
const safeRight = (App.safeArea.x + App.safeArea.width) * sx - width / 2;
const safeTop = (App.safeArea.y + App.safeArea.height) * sy - height / 2;
```

For a HUD laid out in game-view coordinates, use `View.size` as the target size instead. On desktop these values span the full target rect. On mobile they exclude notches and system bars. Keep critical HUD inside this rect; do not inset the entire game content unless the design requires it.

## Input

- `Touch.location` is in the touched node's local coordinates. Node-local hit testing normally handles a scaled content root correctly.
- `Touch.viewLocation` uses `View.size` units with a bottom-left origin. Center it and compare it with the original game-view content bounds before the conversion used to draw the bars.
- If a full-window input node exists, reject touches outside the content rect when bars must not receive gameplay input:

```ts
const viewSize = View.size;
const p = touch.viewLocation;
const x = p.x - viewSize.width / 2;
const y = p.y - viewSize.height / 2;
if (x < contentLeft || x > contentRight || y < contentBottom || y > contentTop) {
	return;
}
```

- If you manually map screen coordinates, apply the inverse of the same scale and offset used for rendering. Do not mix `View.size` and `App.visualSize` in one conversion.
- Text input/IME uses window coordinates; do not assume a game-level scaled UI automatically moves the IME.

## Double adaptation

If a future engine content viewport makes `View.size` the cropped content area:

- Use `View.size` as the design area.
- Do not apply another camera fit inside it.
- Do not draw a second set of bars.
- Keep using `App.visualSize`/`App.winSize` only for full-window concerns such as system UI or window-level input.

## Common failures

See `acceptance.md` for the failure-signature table. The most common causes are independent X/Y scale, bars inside the scaled root, a full-screen background covering the bars, and mixing `View.size` with `App.visualSize` in manual input math.
