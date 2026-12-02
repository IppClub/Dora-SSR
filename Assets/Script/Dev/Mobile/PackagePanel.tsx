import { MobileButton as PackageButton, MobilePanelSurface } from "Dev/Mobile/Controls";
import { goTheme } from "Dev/Mobile/Theme";
import { React, reference, toNode } from "DoraX";
import { App, Content, Director, HttpServer, Label, Node, Path, PlatformType, TextAlign, thread, wait } from "Dora";
import { attachGamepad } from "Dev/Mobile/Gamepad";
import { discardPackage, exportPackage, exportPlayable, inspectPackage, installPackage, type PackagePreview, type PlayableFormat } from "Dev/Mobile/Package";
import type { FeedEntry } from "Dev/Mobile/FeedModel";
import { updateSourcesForLocale, type UpdateSource } from "Script/Tools/SelfUpdater/UpdateSync";
import * as ScrollArea from "UI/Control/Basic/ScrollArea";

function DownloadProgress(props: { x: number; y: number; width: number; progress: number }) {
	const filled = props.width * math.max(0, math.min(1, props.progress));
	return <draw-node x={props.x} y={props.y}>
		<rect-shape centerX={props.width / 2} width={props.width} height={6} fillColor={goTheme.border} />
		{filled > 0 ? <rect-shape centerX={filled / 2} width={filled} height={6} fillColor={goTheme.brand} /> : undefined}
	</draw-node>;
}

export function startPackagePanel(options: {
	mode: "add" | "share" | "receive";
	entry?: Pick<FeedEntry, "title" | "workDir" | "fileName">;
	path?: string;
	pickOnOpen?: boolean;
	onNew?: (this: void) => void;
	onImported?: (this: void, entry: FeedEntry, play: boolean) => void;
	onClosed: (this: void) => void;
}) {
	const host = Node();
	host.tag = "mobile-package-panel";
	host.order = 20000;
	host.renderGroup = true;
	host.addTo(Director.systemUI);
	let active = true;
	let preparingShare = options.mode === "share" && options.entry !== undefined;
	let busy = false;
	let preview: PackagePreview | undefined;
	let exported: { path: string; bytes: number } | undefined;
	let playable: string | undefined;
	let template: {target: string; source?: UpdateSource; progress: number; canceled?: boolean; errorMessage?: string} | undefined;
	const detailRef = reference<Label.Type>();
	let failed = false;
	const zh = App.locale.toLowerCase().startsWith("zh");
	const shareHint = zh ? "接收者导入后可以试玩，也可以继续改编。" : "Recipients can import, play, and Remix this game.";
	const desktop = App.platform === PlatformType.Windows || App.platform === PlatformType.macOS || App.platform === PlatformType.Linux;
	let message = options.mode === "share" ? shareHint : "";
	const choosingSource = () => template !== undefined && template.source === undefined && !template.canceled;
	const enabled = () => active && host.parent !== undefined && host.visible && HttpServer.wsConnectionCount === 0 && !busy;
	const cancelTemplate = () => { if (choosingSource() && template) template.canceled = true; };
	const close = () => {
		if (choosingSource()) { cancelTemplate(); return; }
		if (busy || !active) return;
		if (playable) { playable = undefined; failed = false; message = shareHint; render(); return; }
		active = false;
		if (preview) discardPackage(preview);
		preview = undefined;
		host.removeFromParent(true);
		options.onClosed();
	};
	const receive = (path: string) => {
		if (!active) return;
		busy = true; failed = false;
		message = zh ? "正在检查作品包…" : "Checking game package…";
		render();
		thread(() => {
			try {
				const result = inspectPackage(path);
				if (!active || !host.parent) { discardPackage(result); return; }
				preview = result;
				message = zh ? "包含代码与素材，导入后可试玩和 Remix。" : "Includes code and assets. Import to play or Remix.";
			} catch (e) { failed = true; message = string.match(tostring(e), ":%d+: (.*)$")[0] ?? tostring(e); }
			finally {
				busy = false; render();
			}
		});
	};
	const pick = () => {
		if (!enabled()) return;
		busy = true; message = zh ? "请选择 ZIP 作品包" : "Choose a ZIP game package"; render();
		App.openFileDialog(false, path => {
			busy = false;
			if (!active || !host.parent) return;
			if (path !== "") receive(path);
			else { message = ""; render(); }
		}, "zip");
	};
	const install = (play: boolean) => {
		if (!enabled() || !preview) return;
		try {
			const entry = installPackage(preview);
			preview = undefined;
			close();
			options.onImported?.(entry, play);
		} catch (e) { failed = true; message = string.match(tostring(e), ":%d+: (.*)$")[0] ?? tostring(e); render(); }
	};
	const savePackage = () => {
		const file = playable ?? exported?.path;
		if (!enabled() || !file) return;
		if (desktop) {
			App.openFileDialog(true, folder => {
				if (folder === "" || !enabled()) return;
				const output = Path(folder, Path.getFilename(file));
				if (Content.exist(output)) {
					failed = true;
					message = zh ? "目标文件已存在，请选择其他目录。" : "This file already exists. Choose another folder.";
					render();
					return;
				}
				busy = true;
				thread(() => {
					const saved = Content.copyAsync(file, output);
					busy = false;
					failed = !saved;
					message = saved ? (zh ? "游戏包已保存。" : "Package saved.") : (zh ? "无法保存游戏包" : "Could not save the package");
					render();
				});
			});
		} else if (!App.saveFileDialog(file)) {
			failed = true;
			message = zh ? "无法打开保存面板" : "Could not open save dialog";
			render();
		}
	};
	const publish = (format: PlayableFormat) => {
		const {workDir, fileName, title} = options.entry ?? {};
		if (!enabled() || !workDir || !fileName || !title) return;
		busy = true;
		failed = false;
		message = zh ? "正在准备游戏文件…" : "Preparing game files…";
		render();
		thread(() => {
			// Honor the first tap while the share sheet finishes staging its source ZIP.
			if (preparingShare) wait(() => !preparingShare || !active);
			if (!active) return;
			let canceled = false;
			const [ok, result] = pcall(() => exportPlayable(format, workDir, fileName, title, {
				chooseSource: (target, errorMessage) => {
					const state = {target, errorMessage, progress: 0} as NonNullable<typeof template>;
					template = state;
					render();
					wait(() => state.source !== undefined || state.canceled === true || !active || HttpServer.wsConnectionCount > 0);
					canceled = state.source === undefined;
					return state.source;
				},
				onProgress: status => {
					if (!template) return;
					if (status.progress >= 1) { template = undefined; render(); return; }
					const percent = math.floor(status.progress * 100);
					if (percent === template.progress) return;
					template.progress = percent;
					render();
				},
			}));
			if (!active) return;
			busy = false;
			template = undefined;
			if (ok && typeof result === "string") playable = result;
			failed = !ok && !canceled;
			message = failed ? tostring(result) : playable ? (zh ? "游戏包已就绪。" : "Your game package is ready.") : shareHint;
			render();
		});
	};
	const render = () => {
		if (!active || !host.parent) return;
		host.removeAllChildren();
		host.scaleX = App.devicePixelRatio; host.scaleY = App.devicePixelRatio;
		const safe = App.safeArea;
		const width = math.min(template ? safe.width - 24 : safe.width, template ? 460 : 540);
		const templateTitle = template?.target === "android" ? "Android" : "Windows";
		const title = template ? (zh ? `下载 ${templateTitle} 导出模板` : `Download ${templateTitle} export template`)
			: playable ? (zh ? "导出完成" : "Export complete") : preview ? preview.title : options.mode === "share" ? (zh ? "分享作品" : "Share game") : (zh ? "添加作品" : "Add game");
		const detail = template ? `Dora ${App.version}${template.source ? ` · ${template.source === "AtomGit" ? "AtomGit (Git LFS)" : "GitHub (HTTP)"}` : ""}` : playable ? Path.getFilename(playable) : preview ? `${preview.author ? preview.author + " · " : ""}${string.format("%.1f MB", preview.bytes / 1048576)}`
			: options.mode === "share" ? `${options.entry?.title ?? ""} · ${exported ? string.format("%.1f MB", exported.bytes / 1048576) : (zh ? "打包中…" : "Packaging…")}` : "";
		const templateError = template?.errorMessage;
		const status = template ? (template.source
			? template.progress >= 95 ? (zh ? "正在解压模板…" : "Extracting template…")
				: template.progress >= 90 ? (zh ? "正在校验模板…" : "Verifying template…")
				: `${zh ? "正在下载模板…" : "Downloading template…"} ${template.progress}%`
			: templateError ? templateError + "\n" + (zh ? "请选择下载源重试。" : "Choose a source to retry.")
			: (zh ? "请选择模板下载源。" : "Choose a download source.")) : message;
		const textHeight = (text: string, fontSize: number, textWidth = width - 40) => {
			if (text === "") return 0;
			const label = Label(fontSize === 22 ? goTheme.headingFont : goTheme.font, fontSize, true)!;
			label.textWidth = textWidth;
			label.text = text;
			const height = math.max(fontSize, math.ceil(label.height));
			// Unparented nodes are automatically adopted by Director.entry next frame.
			label.cleanup();
			return height;
		};
		const titleTop = 20;
		const detailTop = titleTop + textHeight(title, 22) + 12;
		// Reserve the same detail row while packaging and once the size is known.
		const detailHeight = options.mode === "share" && !template && !playable
			? math.max(textHeight(`${options.entry?.title ?? ""} · ${zh ? "打包中…" : "Packaging…"}`, 14), textHeight(`${options.entry?.title ?? ""} · 256.0 MB`, 14))
			: textHeight(detail, 14);
		const messageTop = detail !== "" ? detailTop + detailHeight + 10 : detailTop;
		const statusHeight = textHeight(status, 14);
		const contentBottom = status !== "" ? messageTop + statusHeight + (template?.source ? 10 : 0)
			: detail !== "" ? detailTop + detailHeight : detailTop - 12;
		const hasActions = options.mode === "share" || !busy;
		const formats = options.mode === "share" && !playable && App.platform !== PlatformType.Web && options.entry?.workDir && options.entry.fileName;
		const buttonHeight = safe.height < 390 ? 36 : 48;
		const rowGap = safe.height < 390 ? 6 : 12;
		const closeY = 18;
		const actionY = closeY + buttonHeight + rowGap;
		const windowsY = actionY + buttonHeight + rowGap;
		const shareY = formats ? windowsY + buttonHeight + rowGap : actionY;
		const footerTop = (template ? (choosingSource() ? actionY : 0) : hasActions ? shareY : closeY) + buttonHeight;
		const height = math.min(safe.height - 16, contentBottom + 20 + footerTop);
		const statusRoom = math.max(1, height - messageTop - footerTop - 20);
		const actionWidth = (width - 52) / 2;
		const statusLabel = (x: number, y: number, textWidth: number) => <label tag="mobile-package-status" x={x} y={y} anchorX={0} anchorY={1} fontName={goTheme.font} fontSize={14} text={status} color3={(failed || templateError ? goTheme.danger : goTheme.muted) % 0x1000000} textWidth={textWidth} alignment={TextAlign.Left} />;
		const node = toNode(<node x={-App.visualSize.width / 2} y={-App.visualSize.height / 2} anchorX={0} anchorY={0} width={App.visualSize.width} height={App.visualSize.height} touchEnabled={true} swallowTouches={true}>
			<draw-node><rect-shape centerX={App.visualSize.width / 2} centerY={App.visualSize.height / 2} width={App.visualSize.width} height={App.visualSize.height} fillColor={0x502b3026} /></draw-node>
			<node tag="mobile-package-sheet" x={safe.left + (safe.width - width) / 2} y={safe.bottom + (template ? (safe.height - height) / 2 : 8)} width={width} height={height} anchorX={0} anchorY={0}>
				<MobilePanelSurface width={width} height={height} />
				<label x={20} y={height - titleTop} anchorX={0} anchorY={1} fontName={goTheme.headingFont} fontSize={22} color3={goTheme.text % 0x1000000} text={title} textWidth={width - 40} alignment={TextAlign.Left} />
				{detail === "" ? undefined : <label tag="mobile-package-detail" ref={detailRef} x={20} y={height - detailTop} anchorX={0} anchorY={1} fontName={goTheme.font} fontSize={14} text={detail} color3={goTheme.muted % 0x1000000} textWidth={width - 40} alignment={TextAlign.Left} />}
				{statusHeight > statusRoom ? <custom-node x={width / 2} y={height - messageTop - statusRoom / 2} onCreate={() => {
					const viewportWidth = width - 40;
					const textWidth = viewportWidth - 16;
					const area = ScrollArea({width: viewportWidth, height: statusRoom, viewWidth: viewportWidth, viewHeight: textHeight(status, 14, textWidth), paddingX: 0, paddingY: 0});
					toNode(statusLabel(0, statusRoom, textWidth))?.addTo(area.view);
					return area;
				}} /> : statusLabel(20, height - messageTop, width - 40)}
				{template ? <node>
					{choosingSource() ? updateSourcesForLocale(App.locale).map((source, index) => <PackageButton tag={`mobile-template-${source}`} x={20 + index * (actionWidth + 12)} y={actionY} width={actionWidth} height={buttonHeight} text={source === "AtomGit" ? "AtomGit (Git LFS)" : "GitHub (HTTP)"} fontSize={13} primary={index === 0} onTapped={() => {
						if (active && host.visible && choosingSource() && template) { template.source = source; template.errorMessage = undefined; render(); }
					}} />) : <DownloadProgress x={20} y={height - contentBottom} width={width - 40} progress={template.progress / 100} />}
				</node> : !busy && preview ? <node>
					<PackageButton tag="mobile-package-import-play" x={20} y={actionY} width={actionWidth} height={buttonHeight} text={zh ? "导入并试玩" : "Import & play"} fontSize={15} primary={true} onTapped={() => install(true)} />
					<PackageButton tag="mobile-package-import" x={32 + actionWidth} y={actionY} width={actionWidth} height={buttonHeight} text={zh ? "仅导入" : "Import"} fontSize={15} onTapped={() => install(false)} />
				</node> : options.mode === "share" ? <node>
					{!desktop ? <PackageButton tag="mobile-package-share" x={20} y={shareY} width={actionWidth} height={buttonHeight} text={playable ? (zh ? "分享游戏包" : "Share package") : (zh ? "分享作品" : "Share game")} fontSize={15} primary={true} onTapped={() => { const path = playable ?? exported?.path; if (enabled() && path && !App.shareFile(path)) { failed = true; message = zh ? "无法打开分享面板" : "Could not open share sheet"; render(); } }} /> : undefined}
					<PackageButton tag="mobile-package-save" x={desktop ? 20 : 32 + actionWidth} y={shareY} width={desktop ? width - 40 : actionWidth} height={buttonHeight} text={desktop ? (zh ? "保存到文件夹" : "Save to folder") : (zh ? "保存作品包" : "Save package")} fontSize={15} primary={desktop} onTapped={savePackage} />
					{formats ? <node>
						<PackageButton tag="mobile-package-windows" x={20} y={windowsY} width={App.platform === "Android" ? actionWidth : width - 40} height={buttonHeight} text={zh ? "导出 Windows ZIP" : "Export Windows ZIP"} fontSize={13} onTapped={() => publish("windows")} />
						{App.platform === "Android" ? <PackageButton tag="mobile-package-apk" x={32 + actionWidth} y={windowsY} width={actionWidth} height={buttonHeight} text={zh ? "导出 Android APK" : "Export Android APK"} fontSize={13} onTapped={() => publish("android")} /> : undefined}
						<PackageButton tag="mobile-package-html" x={20} y={actionY} width={actionWidth} height={buttonHeight} text={zh ? "导出 HTML" : "Export HTML"} fontSize={13} onTapped={() => publish("html")} />
						<PackageButton tag="mobile-package-http" x={32 + actionWidth} y={actionY} width={actionWidth} height={buttonHeight} text={zh ? "导出 Server 版 HTML" : "Export server HTML"} fontSize={13} onTapped={() => publish("http")} />
					</node> : undefined}
				</node> : !busy ? <node>
					{options.onNew ? <PackageButton tag="mobile-package-new" x={20} y={actionY} width={actionWidth} height={buttonHeight} text={zh ? "新建作品" : "New game"} fontSize={15} onTapped={() => { if (enabled()) { close(); options.onNew?.(); } }} /> : undefined}
					<PackageButton tag="mobile-package-pick" x={options.onNew ? 32 + actionWidth : 20} y={actionY} width={options.onNew ? actionWidth : width - 40} height={buttonHeight} text={zh ? "导入作品包" : "Import package"} fontSize={15} primary={true} onTapped={pick} />
				</node> : undefined}
				{!template || choosingSource() ? <PackageButton tag="mobile-package-close" x={20} y={closeY} width={width - 40} height={buttonHeight} text={template ? (zh ? "取消" : "Cancel") : playable ? (zh ? "返回" : "Back") : (zh ? "关闭" : "Close")} onTapped={close} /> : undefined}
			</node>
		</node>);
		if (node) host.addChild(node);
	};
	attachGamepad(host, { initialTag: "mobile-package-close", isEnabled: () => enabled() || (host.visible && choosingSource()), onBack: close });
	host.onAppChange(setting => { if (setting === "Size") render(); });
	host.onAppEvent(event => { if (event === "BackButton" && (enabled() || choosingSource())) close(); });
	host.onCleanup(() => { active = false; if (preview) discardPackage(preview); preview = undefined; });
	host.schedule(() => { host.visible = HttpServer.wsConnectionCount === 0; return false; });
	render();
	if (options.mode === "add" && options.pickOnOpen) pick();
	if (options.mode === "receive" && options.path) receive(options.path);
	if (options.mode === "share" && options.entry) {
		thread(() => {
			try {
				exported = exportPackage(options.entry!);
				// Keep the surface, controls, and their geometry from the first frame.
				if (active && host.parent && detailRef.current) {
					detailRef.current.text = `${options.entry!.title} · ${string.format("%.1f MB", exported.bytes / 1048576)}`;
				}
			} catch (e) {
				if (!busy) {
					failed = true;
					message = string.match(tostring(e), ":%d+: (.*)$")[0] ?? tostring(e);
					render();
				}
			} finally {
				preparingShare = false;
			}
		});
	}
	return host;
}
