# Screen Adaptation Acceptance

Use this after the implementation builds. The point is to separate build success from adaptation success.

## Matrix

For a 1920x1080 landscape design:

| Viewport | View.size | Expected content | Expected bars | Evidence |
| --- | --- | --- | --- | --- |
| 16:9 | 1920x1080 | 1920x1080 | none | geometry + optional capture |
| 4:3 | 1024x768 | 1024x576 | 96 px top/bottom | geometry + optional capture |
| 9:16 | 1080x1920 | 1080x607.5 | 656.25 px top/bottom | geometry + optional capture |
| 1:1 | 1080x1080 | 1080x607.5 | 236.25 px top/bottom | geometry + optional capture |
| tall phone | 1080x2340 | 1080x607.5 | ~866 px top/bottom | geometry + optional capture |

For a 1080x1920 portrait design, swap the design dimensions and recompute. Do not copy the landscape numbers blindly.

Also test two resize transitions that first-frame captures miss:

- same-mode: 1600x900 -> 2400x1080;
- orientation change: 1080x1920 -> 1920x1080.

Perform both transitions without restarting the entry. Use a test-only in-game resize harness or resize the running window and instrument the live game. Wait for the requested size to settle and check applied scale, centering, bars, widget positions, and retained gameplay state. Record clamped targets as unverified and record any different sizes that actually ran.

## Commands

Build and stop any manually running game before previewing that entry. Use an Agent Lua command for each selected fixed-window visual check. Set the command's `timeoutSeconds` to at least 50:

```lua
local oldSize, oldFullScreen = App.winSize, App.fullScreen
App.winSize = Size(1024, 768) -- Also exits full screen.
sleep(1)
if App.winSize.width == 1024 and App.winSize.height == 768 then
	local r = previewGame({entry = "init.ts", captureAtSeconds = {1}})
	print(r.success, r.message or "", r.files and table.concat(r.files, ",") or "")
else
	print("Requested viewport unverified", App.winSize.width, App.winSize.height)
end
App.winSize = oldSize
App.fullScreen = oldFullScreen
```

Run this on a desktop Dora runtime where the command and preview share the same window. Studio can run previews in a separate Player, so changing the command host's window does not select the Player viewport. Use a Player-side resize harness or run the check directly in the target runtime in that case. Check the source dimensions in `r.frames` against the actual buffer size. On high-DPI displays, `App.winSize` can use window units while the frame metadata uses buffer pixels. The saved PNG may be downscaled. Compare its aspect ratio with the source frame and verify `View.size` inside the entry when `View.scale` differs from 1.

`previewGame` starts the entry for each call. The capture times are 1–3 strictly increasing values from 0 through 10 seconds within that run. Normally use one or two batches, with the third reserved for a failed attempt or a high-confidence blocker. The task limit is 3 batches / 6 frames. Use one frame per chosen fixed viewport unless you need more gameplay coverage. Use geometry checks for the remaining viewports and both resize transitions. A transition capture is meaningful only if the same running entry resized between frames. Do not mix `previewGame` and `enterEntryAsync` in the same command.

Keep the bars in the captured frame. A capture can show the layout and bars. Test input by actually exercising the controls and checking the result.

## Rubric

Score each dimension 0-2. A score of 2 requires direct evidence, not inference.

| Dimension | 0 | 1 | 2 |
| --- | --- | --- | --- |
| Aspect ratio | Obvious stretch or squash | Minor distortion or one axis wrong | Content keeps design aspect at every tested viewport |
| Centering/bars | Content off-center or bars missing/wrong | Roughly centered, one bar/edge defect | Centered, stable, correctly placed bars |
| HUD/readability | Critical UI clipped or overflowing | Some crowding or overlap | Critical UI readable and inside safe/content bounds |
| Input | Clicks miss or bars trigger gameplay | One known offset or unverified area | Tested controls hit correctly, bar clicks rejected |
| Core loop | Missing states | Some states work but not connected | Primary loop start -> progress -> result -> restart exercised |
| Resize stability | Same-mode or orientation resize leaves stale scale/position | One transition unverified | Both same-mode and orientation transitions verified |
| Evidence | "Looks fine" claim only | Some screenshots but incomplete | Build + multiple viewport captures + runtime checks reported |

Total 14. A game that scores below 10 should not be called fully adapted. Record unverified items explicitly.

## Failure signatures

| Observation | Check |
| --- | --- |
| Circles become ovals | `scaleX != scaleY`, or X/Y use different formulas. |
| Content is small in the middle with scene showing around it | Camera zoom applied but bars not drawn, or bars drawn behind the scene. |
| Bars are inside the play area | Bars are under the scaled content root instead of `Director.ui`. |
| Content moves when the window resizes | The adapter recomputes scale but not position, or the camera position is being used for gameplay. |
| Buttons are visible but not clickable | Input node does not cover the content rect, or a bar/overlay intercepts touches. |
| Buttons click in the wrong place | Manual touch mapping mixes `View.size` and `App.visualSize`, or the inverse scale is missing. |
| HUD disappears on a phone | `App.safeArea` is ignored, or the HUD is outside the letterboxed content. |
| Everything is scaled twice | Engine content viewport plus a game-level fit/bars. Remove one layer. |
| First frame is fine, resized frame is wrong | `AppChange("Size")` ran before `View.size` updated, or a scaled root kept stale child transforms. Use a per-frame size check and/or camera zoom; retest 1600x900 -> 2400x1080. |
| Text is tiny on a phone | The design size is too large for the physical screen; test at the real device size and increase HUD size or use responsive layout. |

## Core loop checks

Confirm the game's actual main loop, not just its first screen. A generic checklist:

1. The player can trigger the primary action and see the state change.
2. Progress/feedback updates while the action runs.
3. The action reaches a result and updates persistent state.
4. A new round can start without reloading the project.
5. Restart/reset works after success, failure, and an invalid/insufficient-resource state.

A screenshot of the first screen is not proof of steps 2-5. If input simulation is unavailable, state that the loop was inspected but not fully exercised, and do not claim otherwise. The earlier betting/racing example (bet -> race -> settle -> restart) is one instance of this checklist.

## Reporting

Use a compact table in the final answer:

```text
viewport | capture | verified by | result | notes
16:9     | .agent/vision/...png | visual/geometry | pass | ...
4:3      | .agent/vision/...png | visual/geometry | pass | bars 96 px
9:16     | .agent/vision/...png | visual/geometry | pass | bars ~656 px
1:1      | .agent/vision/...png | visual/geometry | pass | bars ~236 px
tall     | .agent/vision/...png | visual/geometry | pass | bars ~866 px
```

If image analysis is unavailable, use `geometry` for every row and add a sentence that visual judgment is unverified. If the entry cannot be run, report which runtime checks remain unverified.

Also report the build result, the acceptance score, and any runtime or input limitation. "Build passed" is not adaptation evidence. Do not commit `.agent/vision` artifacts. Do not silently reduce the design resolution to make text fit; report that as a design decision.
