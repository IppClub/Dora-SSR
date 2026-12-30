import { App, HttpServer, emit, thread } from "Dora";
import * as ImGui from "ImGui";

export function backToTools(zh: boolean) {
	if (!App.webIDEEnabled) return;
	const entry = require("Script.Dev.Entry");
	const fromWorkbench = entry.isWorkbenchTool();
	if (!fromWorkbench && HttpServer.wsConnectionCount === 0) return;
	if (ImGui.Button(zh ? "返回工具" : "Back to tools")) {
		thread(() => {
			entry.stop();
			if (!fromWorkbench) emit("AppWebView", "/ide/show", true);
		});
	}
}
