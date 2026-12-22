import { App, HttpServer, emit, thread } from "Dora";
import * as ImGui from "ImGui";

export function backToTools(zh: boolean) {
	if (!App.webIDEEnabled || HttpServer.wsConnectionCount === 0) return;
	if (ImGui.Button(zh ? "返回工具" : "Back to tools")) {
		thread(() => {
			require("Script.Dev.Entry").stop();
			emit("AppWebView", "/ide/show", true);
		});
	}
}
