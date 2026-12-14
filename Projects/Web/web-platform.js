/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE. */

(function installDoraWebPlatform(global) {
	"use strict";

	const module = global.Module = global.Module || {};
	const canvas = module.canvas || global.document?.getElementById("canvas");
	const listeners = [];
	const pressedKeys = new Map();
	const legacyKeyCodes = {
		8: "Backspace", 9: "Tab", 13: "Enter", 19: "Pause", 20: "CapsLock",
		27: "Escape", 32: "Space", 33: "PageUp", 34: "PageDown", 35: "End",
		36: "Home", 37: "ArrowLeft", 38: "ArrowUp", 39: "ArrowRight", 40: "ArrowDown",
		45: "Insert", 46: "Delete", 93: "ContextMenu", 106: "NumpadMultiply",
		107: "NumpadAdd", 109: "NumpadSubtract", 110: "NumpadDecimal", 111: "NumpadDivide",
		144: "NumLock", 145: "ScrollLock",
	};
	const numpadKeyCodes = {
		13: "NumpadEnter", 33: "Numpad9", 34: "Numpad3", 35: "Numpad1",
		36: "Numpad7", 37: "Numpad4", 38: "Numpad8", 39: "Numpad6", 40: "Numpad2",
		45: "Numpad0", 46: "NumpadDecimal",
	};
	const activePointers = new Map();
	const pressedMouse = new Map();
	const mouseButtonMasks = [1, 4, 2, 8, 16];
	const pendingInputs = new Set();
	let active = true;
	let engineReady = false;
	let suspended = false;
	let audioUnlocked = false;
	let imeInput = null;
	let imeWantsFocus = false;
	let imeComposing = false;
	let imeSkipCommit = "";
	const warnedFeatures = new Set();
	function warnOptional(feature, error) {
		if (warnedFeatures.has(feature)) return;
		warnedFeatures.add(feature);
		console.warn("[DoraWeb] Optional " + feature + " failed; continuing without this operation:", error);
	}

	function callEngine(name, resultType, argumentTypes = [], arguments_ = []) {
		if (!engineReady) return undefined;
		return module.ccall?.(name, resultType, argumentTypes, arguments_);
	}

	function sendIMEText(value) {
		if (!engineReady || !value) return false;
		const encoder = new TextEncoder();
		let chunk = "", sent = false;
		for (const character of value) {
			if (chunk && encoder.encode(chunk + character).length >= 32) {
				sent = Boolean(callEngine("dora_web_text_input", "number", ["string"], [chunk])) || sent;
				chunk = "";
			}
			if (encoder.encode(character).length >= 32) continue;
			chunk += character;
		}
		if (chunk) sent = Boolean(callEngine("dora_web_text_input", "number", ["string"], [chunk])) || sent;
		return sent;
	}

	function ensureIMEInput() {
		if (imeInput || !global.document?.body) return imeInput;
		imeInput = global.document.createElement("textarea");
		imeInput.id = "dora-ime-input";
		imeInput.disabled = true;
		imeInput.setAttribute("aria-label", "Game text input");
		imeInput.autocapitalize = "off"; imeInput.autocomplete = "off"; imeInput.spellcheck = false;
		Object.assign(imeInput.style, {position: "fixed", left: "0px", top: "0px", width: "1px", height: "1px", opacity: "0.01", padding: "0", border: "0", zIndex: "-1"});
		listen(imeInput, "compositionstart", () => { imeComposing = true; imeSkipCommit = ""; });
		listen(imeInput, "compositionupdate", event => {
			if (imeInput.disabled) return;
			const text = event.data || "";
			if (new TextEncoder().encode(text).length < 32)
				callEngine("dora_web_text_editing", "number", ["string", "number", "number"], [text, 0, Array.from(text).length]);
		});
		listen(imeInput, "compositionend", event => {
			imeComposing = false;
			if (imeInput.disabled) return;
			imeSkipCommit = event.data || ""; sendIMEText(imeSkipCommit); imeInput.value = "";
		});
		listen(imeInput, "input", event => {
			if (imeInput.disabled || imeComposing) return;
			const text = event.data || imeInput.value;
			if (imeSkipCommit && text === imeSkipCommit) imeSkipCommit = "";
			else sendIMEText(text);
			imeInput.value = "";
		});
		// SDL's keypress path would duplicate textarea input. Keep keydown/up for
		// shortcuts and modifier state while leaving the browser's default edit.
		listen(global, "keypress", event => { if (event.target === imeInput) event.stopImmediatePropagation(); }, true);
		global.document.body.appendChild(imeInput);
		return imeInput;
	}

	function setIMEActive(value, focus = true) {
		const input = ensureIMEInput();
		if (!input) return false;
		imeWantsFocus = value && focus;
		const hadFocus = global.document.activeElement === input;
		input.disabled = !value;
		if (!value) {
			imeComposing = false;
			imeSkipCommit = "";
			input.value = "";
		}
		if (imeWantsFocus) input.focus({preventScroll: true});
		else if (hadFocus) canvas?.focus?.({preventScroll: true});
		return true;
	}

	function setIMEPosition(x, y) {
		const input = ensureIMEInput(); if (!input) return false;
		input.style.left = `${Math.max(0, Number(x) || 0)}px`;
		input.style.top = `${Math.max(0, Number(y) || 0)}px`;
		return true;
	}
	// Browser blur/visibility events can occur while preRun is downloading assets.
	// Only enter native code after main has initialized the engine.
	const previousPostRun = module.postRun;
	module.postRun = [...(Array.isArray(previousPostRun) ? previousPostRun : previousPostRun ? [previousPostRun] : []), () => {
		if (!active) return;
		engineReady = true;
		if (suspended) callEngine("dora_web_set_suspended", "number", ["number"], [1]);
	}];

	function listen(target, type, handler, options) {
		if (!target?.addEventListener) return;
		target.addEventListener(type, handler, options);
		listeners.push(() => target.removeEventListener(type, handler, options));
	}

	function audioContext() {
		return module.doraLegacyAudio?.context || module.SDL2?.audioContext
			|| (module.doraAudio?.ready ? module.doraAudio.context : null);
	}

	function cancelAudioCallback() {
		if (module.doraLegacyAudio) { module.doraLegacyAudio.dispose(); return true; }
		const node = module.SDL2?.audio?.scriptProcessorNode;
		if (!node) return false;
		node.onaudioprocess = () => {};
		try {
			node.disconnect();
		} catch (_) {
			// The SDL close path may already have disconnected the node.
		}
		return true;
	}

	async function unlockAudio() {
		if (!active) return {supported: false, state: "disposed"};
		const context = audioContext();
		try {
			module.doraAudio?.resume();
			if (!context) return {supported: false, state: "unavailable"};
			if (context.state !== "running") await context.resume();
			audioUnlocked = context.state === "running";
			return {supported: true, state: context.state, unlocked: audioUnlocked};
		} catch (error) {
			warnOptional("audio resume", error);
			return {supported: true, state: context?.state || "unavailable", unlocked: false, error: String(error)};
		}
	}

	function restoreMissingKeyCode(event) {
		// The SDL Web backend requires a DOM code before it can send a key event.
		// Keep the original event so SDL can still cancel its browser action.
		if ((event.code && event.code !== "Unidentified") ||
			event.isComposing || event.keyCode === 229 || event.key === "Process") return;
		const keyCode = event.keyCode || event.which;
		const numpad = event.location === 3;
		let code = numpad ? numpadKeyCodes[keyCode] : undefined;
		code ||= legacyKeyCodes[keyCode];
		if (keyCode >= 65 && keyCode <= 90) code = "Key" + String.fromCharCode(keyCode);
		if (keyCode >= 48 && keyCode <= 57) code = (numpad ? "Numpad" : "Digit") + (keyCode - 48);
		if (keyCode >= 96 && keyCode <= 105) code = "Numpad" + (keyCode - 96);
		if (keyCode >= 112 && keyCode <= 123) code = "F" + (keyCode - 111);
		const modifier = {16: "Shift", 17: "Control", 18: "Alt", 91: "Meta", 92: "Meta"}[keyCode];
		if (modifier) code = modifier + (event.location === 2 || keyCode === 92 ? "Right" : "Left");
		if (code) Object.defineProperty(event, "code", {value: code, configurable: true});
	}

	function syntheticKeyUp(entry) {
		const event = new KeyboardEvent("keyup", {
			key: entry.key,
			code: entry.code,
			location: entry.location,
			bubbles: true,
			cancelable: true,
		});
		Object.defineProperty(event, "doraSyntheticRelease", {value: true});
		Object.defineProperty(event, "keyCode", {value: entry.keyCode || entry.which || 0});
		Object.defineProperty(event, "which", {value: entry.which || entry.keyCode || 0});
		(global.window || global).dispatchEvent(event);
	}

	function releaseMouseButtons(buttons = 0, position) {
		for (const [button, down] of pressedMouse) {
			if (buttons & mouseButtonMasks[button]) continue;
			pressedMouse.delete(button);
			const {clientX, clientY} = position || activePointers.get(down.pointerId) || down;
			const options = {button, buttons, clientX, clientY, cancelable: true};
			// SDL3 listens to PointerEvent, not its compatibility MouseEvent.
			const event = module.SDL3
				? new PointerEvent("pointerup", {...options, pointerType: "mouse", pointerId: down.pointerId})
				: new MouseEvent("mouseup", {...options, bubbles: true});
			Object.defineProperty(event, "doraSyntheticRelease", {value: true});
			canvas.dispatchEvent(event);
		}
	}

	function trackMousePointer(event) {
		const {button, buttons, clientX, clientY, pointerId} = event;
		const mask = mouseButtonMasks[button] || 0;
		const down = event.type === "pointerdown" || (buttons & mask) !== 0;
		// Chord changes arrive as pointermove. Recover a missed up before a
		// new press and let SDL handle real releases of the changed button.
		releaseMouseButtons(down ? buttons & ~mask : buttons | mask, event);
		if (!mask) return;
		if (down) pressedMouse.set(button, {clientX, clientY, pointerId});
		else pressedMouse.delete(button);
	}

	function releaseInput(reason = "blur", notifyEngine = true) {
		if (notifyEngine) for (const entry of pressedKeys.values()) syntheticKeyUp(entry);
		pressedKeys.clear();
		if (notifyEngine) releaseMouseButtons();
		pressedMouse.clear();
		for (const [pointerId, entry] of activePointers) {
			if (canvas?.hasPointerCapture?.(pointerId)) canvas.releasePointerCapture(pointerId);
			if (!notifyEngine) continue;
			const event = new PointerEvent("pointercancel", {
				pointerId,
				pointerType: entry.pointerType,
				clientX: entry.clientX,
				clientY: entry.clientY,
				bubbles: true,
				cancelable: true,
			});
			Object.defineProperty(event, "doraSyntheticRelease", {value: true});
			(canvas || global).dispatchEvent(event);
		}
		activePointers.clear();
		if (notifyEngine) callEngine("dora_web_release_input", null);
		if (global.document?.pointerLockElement === canvas) global.document.exitPointerLock?.();
		global.dispatchEvent?.(new CustomEvent("dora-inputrelease", {detail: {reason}}));
	}

	async function setSuspended(value, reason = "host") {
		if (!active) return {suspended: true, audioState: "disposed"};
		const next = Boolean(value);
		if (next === suspended) {
			const engineFrame = callEngine("dora_web_set_suspended", "number", ["number"], [next ? 1 : 0]);
			return {suspended, audioState: audioContext()?.state || "unavailable", engineFrame};
		}
		if (next) releaseInput(reason);
		suspended = next;
		module.doraAudio?.setSuspended(suspended);
		const engineFrame = callEngine("dora_web_set_suspended", "number", ["number"], [suspended ? 1 : 0]);
		const context = audioContext();
		const workletContext = module.doraAudio?.context;
		if (workletContext && workletContext.state !== "closed") {
			try {
				if (suspended && workletContext.state === "running") await workletContext.suspend();
				else if (!suspended && audioUnlocked) module.doraAudio.resume();
			} catch (_) { }
		}
		if (context) {
			try {
				if (suspended && context.state === "running") await context.suspend();
				else if (!suspended && audioUnlocked && context.state !== "running") await context.resume();
			} catch (_) {
				// The browser may reject audio state changes while the page is backgrounded.
			}
		}
		global.dispatchEvent?.(new CustomEvent("dora-visibilitychange", {
			detail: {suspended, reason, audioState: context?.state || "unavailable", engineFrame},
		}));
		return {suspended, audioState: context?.state || "unavailable", engineFrame};
	}

	function fallbackFileInput(options) {
		return new Promise((resolve) => {
			const input = global.document.createElement("input");
			input.type = "file";
			input.accept = options.accept || "";
			input.multiple = Boolean(options.multiple);
			input.hidden = true;
			let settled = false;
			const finish = (files) => {
				if (settled) return;
				settled = true;
				pendingInputs.delete(cancel);
				input.remove();
				resolve(files);
			};
			const cancel = () => finish([]);
			input.addEventListener("change", () => finish(Array.from(input.files || [])), {once: true});
			input.addEventListener("cancel", cancel, {once: true});
			pendingInputs.add(cancel);
			global.document.body.appendChild(input);
			input.click();
		});
	}

	async function pickFiles(options = {}) {
		if (!active) return [];
		if (options.preferNative !== false && typeof global.showOpenFilePicker === "function") {
			try {
				const handles = await global.showOpenFilePicker({
					multiple: Boolean(options.multiple),
					types: options.types,
					excludeAcceptAllOption: Boolean(options.excludeAcceptAllOption),
				});
				return Promise.all(handles.map((handle) => handle.getFile()));
			} catch (error) {
				if (error?.name === "AbortError") return [];
				if (options.fallback === false) throw error;
			}
		}
		return fallbackFileInput(options);
	}

	async function writeClipboard(text) {
		try {
			if (!global.navigator?.clipboard?.writeText) throw new Error("clipboard write is unsupported");
			await global.navigator.clipboard.writeText(String(text));
		} catch (error) { warnOptional("clipboard write", error); throw error; }
	}

	async function readClipboard() {
		try {
			if (!global.navigator?.clipboard?.readText) throw new Error("clipboard read is unsupported");
			return await global.navigator.clipboard.readText();
		} catch (error) { warnOptional("clipboard read", error); throw error; }
	}

	async function requestPointerLock(options) {
		if (!canvas?.requestPointerLock) { warnOptional("pointer lock", new Error("unsupported")); return false; }
		try {
			await canvas.requestPointerLock(options);
			return global.document.pointerLockElement === canvas;
		} catch (error) { warnOptional("pointer lock", error); throw error; }
	}

	function dispose({notifyEngine = true} = {}) {
		if (!active) return false;
		active = false;
		releaseInput("dispose", notifyEngine);
		engineReady = false;
		for (const remove of listeners.splice(0)) remove();
		imeInput?.remove(); imeInput = null;
		for (const cancel of [...pendingInputs]) cancel();
		cancelAudioCallback();
		module.doraAudio?.dispose();
		const context = audioContext();
		if (context?.state === "running") context.suspend().catch(() => {});
		return true;
	}

	listen(global, "keydown", (event) => {
		restoreMissingKeyCode(event);
		if (!event.doraSyntheticRelease) pressedKeys.set(event.code || event.key, {
			key: event.key,
			code: event.code,
			location: event.location,
			keyCode: event.keyCode,
			which: event.which,
		});
		void unlockAudio();
	}, true);
	listen(global, "keyup", (event) => {
		restoreMissingKeyCode(event);
		pressedKeys.delete(event.code || event.key);
	}, true);
	// Capture keeps pointer-up in this document even across the iframe edge.
	listen(canvas, "pointerdown", (event) => {
		if (event.pointerType === "mouse") {
			if (module.SDL3) trackMousePointer(event);
			if (global.document.pointerLockElement !== canvas) {
				try { canvas.setPointerCapture(event.pointerId); } catch (_) { }
			}
		}
		activePointers.set(event.pointerId, {
			pointerType: event.pointerType,
			clientX: event.clientX,
			clientY: event.clientY,
		});
		void unlockAudio();
	}, true);
	listen(canvas, "pointermove", (event) => {
		if (event.pointerType === "mouse" && module.SDL3) trackMousePointer(event);
		if (activePointers.has(event.pointerId)) activePointers.set(event.pointerId, {
			pointerType: event.pointerType,
			clientX: event.clientX,
			clientY: event.clientY,
		});
	}, true);
	listen(global, "pointerup", (event) => {
		if (event.doraSyntheticRelease || event.pointerType !== "mouse" || !module.SDL3) return;
		trackMousePointer(event);
		activePointers.delete(event.pointerId);
	}, true);
	listen(canvas, "pointerup", (event) => {
		if (event.doraSyntheticRelease) return;
		activePointers.delete(event.pointerId);
		if (imeWantsFocus) {
			imeInput.focus({preventScroll: true});
		} else if (event.pointerType === "touch") {
			// SDL cancels the default touch action, including click-to-focus in an iframe.
			canvas.focus({preventScroll: true});
		}
	}, true);
	listen(canvas, "mousedown", (event) => {
		if (module.SDL3 || !mouseButtonMasks[event.button]) return;
		// Recover before SDL sees the next down if a browser dropped the up.
		releaseMouseButtons(event.buttons & ~mouseButtonMasks[event.button], event);
		pressedMouse.set(event.button, {clientX: event.clientX, clientY: event.clientY});
	}, true);
	listen(global, "mouseup", (event) => {
		if (!module.SDL3) pressedMouse.delete(event.button);
	}, true);
	listen(canvas, "mousemove", (event) => {
		if (!module.SDL3) releaseMouseButtons(event.buttons, event);
	}, true);
	listen(canvas, "pointercancel", (event) => {
		if (event.pointerType === "mouse") releaseMouseButtons(0, event);
		activePointers.delete(event.pointerId);
	}, true);
	listen(canvas, "lostpointercapture", (event) => {
		if (event.pointerType === "mouse" && global.document.pointerLockElement !== canvas &&
			activePointers.has(event.pointerId)) {
			releaseMouseButtons();
			activePointers.delete(event.pointerId);
		}
	}, true);
	listen(global, "blur", () => releaseInput("blur"));
	listen(global.document, "visibilitychange", () => void setSuspended(global.document.hidden, "visibility"));
	// Fault notifications can arrive while the runtime is aborted or its worker
	// is synchronously waiting on this page. Cleanup must not re-enter Wasm.
	listen(global, "dora-statechange", (event) => {
		if (event.detail?.state === "faulted" || event.detail?.state === "stopped") {
			dispose({notifyEngine: false});
		}
	});

	const probe = global.document?.createElement("audio");
	const capabilities = Object.freeze({
		keyboard: true,
		mouse: true,
		touch: "PointerEvent" in global,
		gamepad: typeof global.navigator?.getGamepads === "function",
		fileSystemAccess: typeof global.showOpenFilePicker === "function",
		fileInput: Boolean(global.document?.createElement),
		clipboardRead: Boolean(global.navigator?.clipboard?.readText),
		clipboardWrite: Boolean(global.navigator?.clipboard?.writeText),
		pointerLock: Boolean(canvas?.requestPointerLock),
		virtualKeyboard: Boolean(global.navigator?.virtualKeyboard),
		ime: "CompositionEvent" in global,
		wav: Boolean(probe?.canPlayType?.("audio/wav")),
		ogg: Boolean(probe?.canPlayType?.('audio/ogg; codecs="vorbis"')),
	});

	const api = Object.freeze({
		capabilities,
		features: global.DoraWebFeatures,
		unlockAudio,
		setSuspended,
		releaseInput,
		pickFiles,
		writeClipboard,
		readClipboard,
		requestPointerLock,
		setIMEActive,
		setIMEPosition,
		cancelAudioCallback,
		dispose,
		get state() {
			return Object.freeze({
				active,
				suspended,
				audioUnlocked,
				audioState: audioContext()?.state || "unavailable",
				workletAudio: module.doraAudio?.state,
				pressedKeys: pressedKeys.size,
				activePointers: activePointers.size,
			});
		},
	});
	global.DoraWebPlatform = api;
	module.doraWebPlatform = api;
})(globalThis);
