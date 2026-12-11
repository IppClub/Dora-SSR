# Input settings and menu validation

Use the engine's current checkout assets so its compiler declarations and runtime libraries include GameInput and GameMenu. Compile InputManager.tsx, GameInput.ts and GameMenu.ts under Assets/Script/Lib, then compile this directory with the running engine.

Run this directory as a project. `input-menu.result` under Content.writablePath contains `passed` and the checks, or `failed` and the assertion message. The test uses its own input-menu-test.json settings file. It exercises real engine nodes and event dispatch; injected controller events do not validate physical hardware.

Run demo.tsx for the production InputMenu template. Check keyboard navigation, mouse/touch activation, rebind capture and conflict rejection, pause/resume, reset confirmation, and saved settings after stopping and rerunning. On hardware, also check controller-only navigation and capture, controller removal/reconnection, and background/foreground transitions.

The setup module places the selected Content.assetPath libraries first when an installed IDE hosts tests for another checkout. It does not change the installed package files. For keyboard checks, leave the engine console unfocused and use a suitable input-method state. Keyboard-to-virtual-gamepad emulation, when enabled, suppresses ordinary keyboard events by design.
