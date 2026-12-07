import { attachGamepad } from "Dev/Mobile/Gamepad";
import { build } from "Agent/Tool/Build";
import { GoIcon } from "Dev/Mobile/Visual";
import { pressFeedback } from "Dev/Mobile/Motion";
import { React, reference, toNode } from "DoraX";
import {
	App,
	Color,
	Color3,
	Content,
	DrawNode,
	HttpServer,
	Director,
	Ease,
	Label,
	Move,
	Node,
	Path,
	PlatformType,
	Rect,
	TextAlign,
	Vec2,
	sleep,
	thread,
	Spawn,
	Opacity,
} from "Dora";
import * as ScrollArea from "UI/Control/Basic/ScrollArea";
import type { AgentSessionDetailResult } from "Agent/Session";
import { applyFileChanges, createTask, reviewAppliedTaskChanges, restoreReviewedTaskChanges, setTaskStatus, type ReviewedTaskChanges } from "Agent/Tool/Checkpoint";
import { resolveWorkspaceFilePath } from "Agent/Tool/Workspace";
import { MobileButton, MobilePanelSurface } from "Dev/Mobile/Controls";
import { SceneSurface } from "Dev/Mobile/Visual";
import { createTextInput } from "Dev/Mobile/TextInput";
import { saveProjectDisplayName } from "Dev/Mobile/ProjectPresentation";
import { goTheme } from "Dev/Mobile/Theme";
import { buildWorkspaceDiff, type DiffHunk } from "Dev/Mobile/WorkspaceDiff";

export interface WorkspaceState {
	drafts: Record<string, string>;
	bases: Record<string, string>;
	manualTaskId: number;
	failedBuilds: Record<string, boolean>;
	agentTaskAtEdit: number;
}

function needsBuild(path: string) {
	const ext = Path.getExt(path);
	const declaration = (ext === "ts" || ext === "tsx") && Path.getExt(Path.getName(path)) === "d";
	return !declaration && ["ts", "tsx", "lua", "yue", "tl", "xml", "yarn"].indexOf(ext) >= 0;
}

// App.saveLog flushes the runtime logger and includes its rotated files.
function recentLogLines(): string[] | undefined {
	const folder = Path(Content.writablePath, ".download");
	Content.mkdir(folder);
	const file = Path(folder, "go-runtime-log.tmp");
	if (!App.saveLog(file)) return undefined;
	const raw = Content.load(file);
	Content.remove(file);
	let end = string.len(raw);
	if (string.sub(raw, end, end) === "\n") end--;
	const lines: string[] = [];
	let stop = end;
	for (let i = end; i >= 0 && lines.length < 100; i--) {
		if (i === 0 || string.byte(raw, i) === 10) {
			if (end > 0) lines.push(string.sub(raw, i + 1, string.sub(raw, stop, stop) === "\r" ? stop - 1 : stop));
			stop = i - 1;
		}
	}
	return lines.reverse();
}

type Panel = "files" | "changes" | "logs" | "settings" | "code" | "rename" | "rollback";
export function startWorkspacePanel(options: {
	state: WorkspaceState;
	panel: Panel;
	entry: { title: string; workDir?: string };
	getDetail(this: void): AgentSessionDetailResult;
	isBusy(this: void): boolean;
	onModel(this: void): void;
	canExport(this: void): boolean;
	onExport(this: void): void;
	onChanged(this: void, message?: string): void;
	onClose(this: void): void;
}) {
	const host = Node();
	host.tag = "go-workspace-panel";
	host.scaleX = App.devicePixelRatio;
	host.scaleY = App.devicePixelRatio;
	host.addTo(Director.systemUI, 2000);
	const zh = string.match(App.locale, "^zh")[0] !== undefined;
	let panel = options.panel,
		path = "",
		draft = options.panel === "rename" ? options.entry.title : "",
		notice = "",
		disposed = false,
		closing = false,
		saving = false,
		conflict = false;
	let scrollContent: ((this: void, amount: number) => void) | undefined;
	let reviewedChanges: ReviewedTaskChanges | undefined;
	let expandedChanges: Record<string, boolean> = {};
	let expandedTaskId = 0;
	const busy = () => saving || options.isBusy() || HttpServer.wsConnectionCount > 0;
	const { drafts, bases } = options.state;
	const makeEditor = () => createTextInput({
		fontSize: 13,
		fontName: panel === "rename" ? goTheme.font : goTheme.monoFont,
		singleLine: panel === "rename",
		getText: () => draft,
		setText: (text) => {
			draft = text;
			if (panel === "code") drafts[path] = text;
		},
		getPlaceholder: () => "",
		isEnabled: () => !disposed && !closing && !busy() && host.visible,
	});
	let editor = makeEditor();
	const close = () => {
		if (closing || disposed || saving) return;
		closing = true;
		editor.blur();
		host.stopAllActions();
		host.perform(
			Spawn(
				Opacity(0.18, host.opacity, 0),
				Move(App.reducedMotion ? 0 : 0.18, host.position, App.reducedMotion ? Vec2.zero : Vec2(0, -36), Ease.OutCubic),
			),
		);
		thread(() => {
			sleep(App.reducedMotion ? 0 : 0.18);
			if (!disposed) {
				host.removeFromParent(true);
				options.onClose();
			}
		});
	};
	const switchTo = (next: Panel) => {
		editor.blur();
		editor.unmount();
		panel = next;
		editor = makeEditor();
		notice = "";
		conflict = false;
		render();
	};
	const agentTaskId = () => {
		const detail = options.getDetail();
		return detail.success ? (detail.session.currentTaskId ?? 0) : 0;
	};
	const taskId = () =>
		options.state.manualTaskId > 0 && agentTaskId() === options.state.agentTaskAtEdit ? options.state.manualTaskId : agentTaskId();
	const workspace = options.entry.workDir ?? "";
	const checkBuild = async (target: string) => {
		let result: { success: boolean; message: string };
		try {
			result = await build({ workDir: workspace, path: target, isCancelled: () => disposed });
		} catch (e) {
			result = { success: false, message: tostring(e) };
		}
		if (!disposed) {
			if (!result.success) options.state.failedBuilds[target] = true;
			else if (target === ".") options.state.failedBuilds = {};
			else delete options.state.failedBuilds[target];
		}
		return result;
	};
	const save = async () => {
		if (busy() || editor.isComposing()) return;
		if (panel === "rename") {
			const title = string.match(string.gsub(draft, "[%c]+", " ")[0], "^%s*(.-)%s*$")[0] ?? "";
			if (title === "") {
				notice = zh ? "请输入项目名称" : "Enter a project name";
				render();
				return;
			}
			if (workspace === "" || saveProjectDisplayName(workspace, title)) {
				options.entry.title = title;
				options.onChanged();
				if (options.panel === "rename") close();
				else switchTo("settings");
			} else {
				notice = zh ? "保存名称失败" : "Could not save name";
				render();
			}
			return;
		}
		const fullPath = resolveWorkspaceFilePath(workspace, path);
		if (!fullPath) return;
		if (Content.load(fullPath) !== bases[path]) {
			conflict = true;
			notice = zh ? "磁盘文件已更新。保留草稿，或载入磁盘版本。" : "File changed. Keep this draft or reload from disk.";
			render();
			return;
		}
		const created = createTask(zh ? "手动编辑项目文件" : "Edit project file");
		if (!created.success) {
			notice = created.message;
			render();
			return;
		}
		const result = applyFileChanges(created.taskId, workspace, [{ path, op: "write", content: draft }], { summary: "Go editor" });
		setTaskStatus(created.taskId, result.success ? "DONE" : "FAILED");
		if (!result.success) {
			notice = result.message;
			render();
			return;
		}
		options.state.manualTaskId = created.taskId;
		options.state.agentTaskAtEdit = agentTaskId();
		bases[path] = draft;
		delete drafts[path];
		saving = true;
		notice = zh ? "正在检查并构建…" : "Checking and building…";
		render();
		const checked = needsBuild(path) ? await checkBuild(options.state.failedBuilds["."] ? "." : path) : { success: true, message: "" };
		saving = false;
		if (disposed) return;
		notice = checked.success ? (zh ? "已保存" : "Saved") : (zh ? "已保存，构建失败：" : "Saved; build failed: ") + checked.message;
		options.onChanged(checked.success ? undefined : notice);
		render();
	};
	const restoreChanges = async () => {
		if (busy()) return;
		const review = reviewedChanges;
		reviewedChanges = undefined;
		panel = "changes";
		if (!review || taskId() !== review.taskId) {
			notice = zh ? "当前任务已更改，请重新查看修改。" : "The current task changed. Review its changes again.";
			render();
			return;
		}
		const restored = restoreReviewedTaskChanges(review, workspace);
		if (!restored.success) {
			notice = zh && restored.changedFile ? `磁盘文件已更改，已取消回退：${restored.changedFile}` : restored.message;
			render();
			return;
		}
		notice = zh ? "已回退" : "Restored";
		let buildError: string | undefined;
		if (review.files.some(file => needsBuild(file.path))) {
			saving = true;
			render();
			const result = await checkBuild(".");
			saving = false;
			if (disposed) return;
			if (!result.success) {
				buildError = result.message;
				notice = buildError;
			}
		}
		options.onChanged(buildError);
		render();
	};
	const files = () => {
		const result: string[] = [];
		const visit = (folder: string, depth: number) => {
			if (depth > 8 || result.length >= 250) return;
			for (const file of Content.getFiles(Path(workspace, folder))) {
				if (result.length >= 250) break;
				if (["ts", "tsx", "lua", "yue", "json", "md", "txt", "tl", "xml", "wa"].indexOf(Path.getExt(file)) >= 0)
					result.push(folder === "" ? file : folder + "/" + file);
			}
			for (const dir of Content.getDirs(Path(workspace, folder)))
				if (dir.charAt(0) !== "." && dir !== "node_modules" && dir !== "build") visit(folder === "" ? dir : folder + "/" + dir, depth + 1);
		};
		if (workspace !== "" && Content.isdir(workspace)) visit("", 0);
		return result;
	};
	const render = () => {
		if (disposed) return;
		scrollContent = undefined;
		const focused = editor.isFocused();
		editor.unmount();
		host.removeAllChildren();
		const safe = App.safeArea,
			{ width, height } = App.visualSize,
			w = math.min(safe.width, 620),
			h = math.min(safe.height - 20, panel === "rename" ? 208 : panel === "settings" ? 260 : safe.height * 0.82);
		const left = safe.left + (safe.width - w) / 2,
			bottom = safe.bottom;
		const title =
			panel === "code"
				? path
				: zh
					? {
							files: "项目文件",
							changes: "修改记录",
							logs: "日志",
							settings: "项目设置",
							rename: "项目名称",
							rollback: "回退本轮修改",
						}[panel]
					: panel;
		const shell = toNode(
			<node x={-width / 2} y={-height / 2} width={width} height={height} anchorX={0} anchorY={0} touchEnabled={true} swallowTouches={true}>
				<node width={width} height={height} anchorX={0} anchorY={0} touchEnabled={true} swallowTouches={true} onTapped={close}>
					<draw-node x={width / 2} y={height / 2}>
						<rect-shape width={width} height={height} fillColor={goTheme.scrim} />
					</draw-node>
				</node>
				<node
					tag="workspace-sheet"
					x={left}
					y={bottom}
					width={w}
					height={h}
					anchorX={0}
					anchorY={0}
					touchEnabled={true}
					swallowTouches={true}
				>
					<MobilePanelSurface width={w} height={h} />
					<SceneSurface x={w / 2 - 17} y={h - 10} width={34} height={3} radius={1.5} fillColor={goTheme.border} />
					<label
						x={22}
						y={h - 36}
						anchorX={0}
						fontName={goTheme.font}
						fontSize={16}
						text={title}
						textWidth={w - 85}
						alignment={TextAlign.Left}
						color3={goTheme.text}
					/>
					<node
						tag="workspace-close"
						x={w - 54}
						y={h - 54}
						width={36}
						height={36}
						anchorX={0}
						anchorY={0}
						touchEnabled={true}
						swallowTouches={true}
						onMount={pressFeedback}
						onTapped={close}
					>
						<GoIcon name="close" x={9} y={9} size={18} />
					</node>
				</node>
			</node>,
		)!;
		host.addChild(shell);
		const sheet = shell.getChildByTag("workspace-sheet")!;
		const add = (node: Node.Type | undefined) => {
			if (node) sheet.addChild(node);
		};
		if (panel === "code" || panel === "rename") {
			const area = Node();
			area.tag = "workspace-editor";
			area.anchor = Vec2.zero;
			area.position = Vec2(20, 80);
			area.width = w - 40;
			area.height = panel === "rename" ? 48 : h - 155;
			sheet.addChild(area);
			editor.mount(area);
			add(
				toNode(
					<MobileButton
						tag="workspace-save"
						x={w - 110}
						y={24}
						width={90}
						height={36}
						text={saving ? (zh ? "构建中" : "Building") : zh ? "保存" : "Save"}
						primary={true}
						disabled={busy()}
						onTapped={() => {
							void save();
						}}
					/>,
				),
			);
			add(
				toNode(
					<MobileButton
						tag="workspace-editor-back"
						x={20}
						y={24}
						width={76}
						height={36}
						text={options.panel === "rename" ? (zh ? "取消" : "Cancel") : zh ? "返回" : "Back"}
						disabled={saving}
						onTapped={() => (options.panel === "rename" ? close() : switchTo(panel === "rename" ? "settings" : "files"))}
					/>,
				),
			);
		} else if (panel === "settings") {
			const labels = zh ? ["项目名称", "模型配置", "导出项目快照"] : ["Project name", "Model", "Export project"];
			labels.slice(0, workspace === "" || App.platform === PlatformType.Web || !options.canExport() ? 2 : 3).forEach((text, i) =>
				add(
					toNode(
						<node
							onMount={pressFeedback}
							tag={`workspace-setting-${i}`}
							x={20}
							y={h - 115 - i * 52}
							width={w - 40}
							height={44}
							anchorX={0}
							anchorY={0}
							touchEnabled={true}
							swallowTouches={true}
							onTapped={() => {
								if (i === 0) {
									draft = options.entry.title;
									switchTo("rename");
								} else {
									close();
									thread(() => {
										sleep(0.2);
										if (i === 1) options.onModel();
										else options.onExport();
									});
								}
							}}
						>
							<label
								x={0}
								y={22}
								anchorX={0}
								fontName={goTheme.font}
								fontSize={13}
								text={text}
								color3={goTheme.buttonText}
								alignment={TextAlign.Left}
							/>
						</node>,
					),
				),
			);
		} else if (panel === "rollback") {
			add(
				toNode(
					<label
						x={22}
						y={h - 98}
						anchorX={0}
						anchorY={1}
						fontName={goTheme.font}
						fontSize={14}
						text={zh ? "恢复本轮修改前的文件，对话记录会保留。" : "Restore files before this task. Chat history stays."}
						textWidth={w - 44}
						alignment={TextAlign.Left}
						color3={goTheme.buttonText}
					/>,
				),
			);
			add(
				toNode(
					<MobileButton
						tag="workspace-rollback-confirm"
						x={w - 140}
						y={30}
						width={120}
						text={zh ? "确认回退" : "Restore"}
						disabled={busy()}
						onTapped={() => { void restoreChanges(); }}
					/>,
				),
			);
		} else {
			const scroll = ScrollArea({ width: w - 40, height: h - 145, paddingX: 0, scrollBar: false }) as ReturnType<typeof ScrollArea> & { offset: Vec2.Type; resetSize(w: number, h: number, vw: number, vh: number): void };
			scroll.tag = "workspace-scroll";
			scroll.position = Vec2(w / 2, 70 + (h - 145) / 2);
			sheet.addChild(scroll);
			const viewWidth = w - 40;
			const viewHeight = h - 145;
			let y = viewHeight;
			let maxOffset = 0;
			scrollContent = amount => {
				scroll.offset = Vec2(0, math.max(0, math.min(maxOffset, scroll.offset.y + amount)));
				scroll.view.moveAndCullItems(Vec2.zero);
			};
			const resizeList = () => {
				maxOffset = math.max(0, -y);
				scroll.resetSize(viewWidth, viewHeight, viewWidth, viewHeight + maxOffset);
			};
			const text = (value: string, color = goTheme.buttonText, inset = 0) => {
				const label = Label(goTheme.font, 13, true);
				if (!label) return;
				label.anchor = Vec2(0, 1);
				label.position = Vec2(inset, y);
				label.textWidth = viewWidth - inset - 8;
				label.alignment = TextAlign.Left;
				label.color3 = Color3(color);
				label.text = value;
				scroll.view.addChild(label);
				y -= label.height + 14;
			};
			const renderDiff = (file: string, hunks: DiffHunk[] | undefined) => {
				if (!hunks || hunks.length === 0) {
					text(hunks ? (zh ? "没有文本行变更" : "No changed text lines")
						: (zh ? "请在 Web IDE 查看此文件的完整差异" : "View this file's full diff in Web IDE"), goTheme.muted, 26);
					return;
				}
				const block = Node();
				block.tag = `workspace-change-diff-${file}`;
				block.anchor = Vec2.zero;
				const contentNode = Node();
				block.addChild(contentNode);
				const background = DrawNode();
				background.order = -1;
				contentNode.addChild(background);
				const width = viewWidth - 30;
				let height = 0;
				const row = (value: string, tag: string, foreground: number, fill: number) => {
					const label = Label(goTheme.monoFont, 12, true);
					if (!label) return;
					label.tag = tag;
					label.anchor = Vec2(0, 1);
					label.position = Vec2(7, -height - 3);
					label.textWidth = width - 14;
					label.alignment = TextAlign.Left;
					label.color3 = Color3(foreground);
					label.text = value;
					const rowHeight = math.max(20, label.height + 6);
					background.drawRect(Rect(0, -height - rowHeight, width, rowHeight), Color(fill));
					contentNode.addChild(label);
					height += rowHeight;
				};
				let remaining = 200;
				for (const hunk of hunks) {
					row(`@@ -${hunk.oldStart},${hunk.oldCount} +${hunk.newStart},${hunk.newCount} @@`,
						"workspace-diff-hunk", goTheme.muted, goTheme.panelRaised);
					for (const line of hunk.lines) {
						if (remaining === 0) break;
						remaining--;
						let content = string.gsub(line.text, "\r?\n$", "")[0];
						const end = utf8.offset(content, 241);
						if (end !== undefined && end <= content.length) content = string.sub(content, 1, end - 1) + "…";
						else if (line.kind !== "context" && string.sub(line.text, -1) !== "\n") {
							content += zh ? "  [末尾无换行]" : "  [no final newline]";
						}
						if (line.kind === "add") row("+ " + content, "workspace-diff-add", 0xffa7d49b, 0xff243527);
						else if (line.kind === "delete") row("− " + content, "workspace-diff-delete", 0xfff4a29b, 0xff402826);
						else row("  " + content, "workspace-diff-context", goTheme.buttonText, goTheme.panel);
					}
					if (remaining === 0) break;
				}
				block.width = width;
				block.height = height;
				block.position = Vec2(26, y - height);
				contentNode.y = height;
				scroll.view.addChild(block);
				y -= height + 8;
				if (remaining === 0 && hunks.reduce((count, hunk) => count + hunk.lines.length, 0) > 200) {
					text(zh ? "其余差异可在 Web IDE 查看" : "View the rest of the diff in Web IDE", goTheme.muted, 26);
				}
			};
			const fileRow = (file: string, tag: string, onTapped: (this: void) => void, expanded?: boolean) => {
				const label = reference<Label.Type>();
				const chevron = reference<Node.Type>();
				const textX = expanded === undefined ? 4 : 26;
				const row = toNode(
					<node tag={tag} onMount={pressFeedback} width={viewWidth} anchorX={0} anchorY={0}
						touchEnabled={true} swallowTouches={true} onTapped={onTapped}>
						<label ref={label} x={textX} anchorX={0} fontName={goTheme.font} fontSize={12}
							text={file} textWidth={viewWidth - textX - 11} alignment={TextAlign.Left} color3={goTheme.buttonText} />
						{expanded === undefined ? undefined : <node ref={chevron} x={12} angle={expanded ? 0 : 90}>
							<GoIcon name="dropdown" x={-6} y={-6} size={12} color={expanded ? goTheme.brand : goTheme.muted} />
						</node>}
					</node>,
				);
				const rowHeight = math.max(40, (label.current?.height ?? 0) + 12);
				if (row) {
					row.height = rowHeight;
					row.y = y - rowHeight;
					if (label.current) label.current.y = rowHeight / 2;
					if (chevron.current) chevron.current.y = rowHeight / 2;
					scroll.view.addChild(row);
				}
				y -= rowHeight + 4;
			};
			if (panel === "files") {
				const list = files();
				if (list.length === 0) text(zh ? "还没有项目文件" : "No project files yet");
				list.forEach(file => fileRow(file, `workspace-file-${file}`, () => {
					const resolved = resolveWorkspaceFilePath(workspace, file);
					if (!resolved) return;
					const content = Content.load(resolved);
					if (content === undefined) {
						notice = zh ? "无法读取文件" : "Cannot read file";
						render();
						return;
					}
					if (content.length > 128000) {
						notice = zh ? "文件过大，请在 Web IDE 打开" : "Open large files in Web IDE";
						render();
						return;
					}
					path = file;
					if (drafts[file] === undefined) bases[file] = content;
					draft = drafts[file] ?? content;
					switchTo("code");
				}));
			} else if (panel === "changes") {
				const id = taskId();
				if (expandedTaskId !== id) {
					expandedTaskId = id;
					expandedChanges = {};
				}
				const review = id > 0 ? reviewAppliedTaskChanges(id) : undefined;
				if (review && review.files.length > 0) {
					const diffs: Record<string, DiffHunk[] | false> = {};
					const renderRows = () => {
						for (const file of review.files) {
							const expanded = expandedChanges[file.path] === true;
							fileRow(file.path, `workspace-change-file-${file.path}`, () => {
								expandedChanges[file.path] = !expanded;
								const offset = scroll.offset.y;
								scroll.unschedule();
								scroll.offset = Vec2.zero;
								scroll.view.removeAllChildren();
								y = viewHeight;
								renderRows();
								resizeList();
								scrollContent?.(offset);
							}, expanded);
							if (expanded) {
								if (diffs[file.path] === undefined) {
									diffs[file.path] = buildWorkspaceDiff(file.beforeContent, file.afterContent) ?? false;
								}
								const diff = diffs[file.path];
								renderDiff(file.path, diff || undefined);
							}
						}
					};
					renderRows();
					add(
						toNode(
							<MobileButton
								tag="workspace-rollback"
								x={20}
								y={20}
								width={150}
								height={36}
								text={zh ? "回退本轮修改" : "Restore task"}
								disabled={busy()}
								onTapped={() => {
									reviewedChanges = review;
									switchTo("rollback");
								}}
							/>,
						),
					);
				} else text(zh ? "当前没有待查看的修改" : "No changes to review");
			} else {
				const lines = recentLogLines();
				if (!lines) text(zh ? "无法读取日志" : "Could not read log");
				else if (lines.length === 0) text(zh ? "暂无日志" : "No logs yet");
				else for (const line of lines) text(line);
			}
			resizeList();
			if (panel === "logs") scrollContent(maxOffset);
		}
		if (conflict && panel === "code")
			add(
				toNode(
					<MobileButton
						tag="workspace-reload"
						x={110}
						y={24}
						width={90}
						height={36}
						text={zh ? "载入磁盘" : "Reload"}
						onTapped={() => {
							const full = resolveWorkspaceFilePath(workspace, path);
							if (!full) return;
							const content = Content.load(full);
							if (content === undefined) return;
							draft = content;
							bases[path] = content;
							delete drafts[path];
							conflict = false;
							notice = "";
							render();
						}}
					/>,
				),
			);
		if (focused && (panel === "code" || panel === "rename") && !busy()) editor.focus(false);
		if (notice !== "")
			add(
				toNode(
					<label
						x={20}
						y={64}
						anchorX={0}
						fontName={goTheme.font}
						fontSize={12}
						text={notice}
						textWidth={w - 40}
						color3={goTheme.danger}
						alignment={TextAlign.Left}
					/>,
				),
			);
	};
	const back = () => {
		if (editor.isFocused()) editor.blur();
		else if (!saving && panel === "code") switchTo("files");
		else if (!saving && panel === "rollback") switchTo("changes");
		else if (!saving && panel === "rename" && options.panel !== "rename") switchTo("settings");
		else close();
	};
	attachGamepad(host, {
		initialTag: "workspace-close",
		isEnabled: () => !closing && !disposed,
		onBack: back,
		onScroll: amount => scrollContent?.(amount),
		onActivate: target => {
			if (target.tag === "workspace-editor") target.emit("GamepadActivate");
			else if (editor.isComposing()) editor.blur();
			else {
				editor.blur();
				target.emit("Tapped");
			}
		},
	});
	host.slot("CloseWorkspace", back);
	host.slot("SuspendLocalUI", editor.blur);
	host.onAppEvent((event) => {
		if (event === "WillEnterBackground" || event === "DidEnterBackground") editor.blur();
	});
	host.onCleanup(() => {
		disposed = true;
		editor.unmount();
	});
	host.onAppChange((setting) => {
		if (setting === "Size") render();
	});
	render();
	host.position = Vec2(0, App.reducedMotion ? 0 : -24);
	host.perform(Spawn(Opacity(0.18, 0, 1), Move(App.reducedMotion ? 0 : 0.28, host.position, Vec2.zero, Ease.OutCubic)));
	return host;
}
