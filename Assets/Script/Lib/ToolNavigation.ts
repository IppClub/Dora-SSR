import * as ImGui from "ImGui";

export function toolReturnTarget(): "workbench" | "editor" | undefined {
	return require("Script.Dev.Entry").useToolNavigation();
}

export function finishTool() {
	require("Script.Dev.Entry").finishTool();
}

export function backToTools(zh: boolean, target = toolReturnTarget()) {
	if (!target) return;
	if (ImGui.Button(zh ? "返回工具" : "Back to tools")) {
		finishTool();
	}
}
