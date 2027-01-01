import { goTheme } from "Dev/Mobile/Theme";
import { GoIcon } from "Dev/Mobile/Visual";
import { pressFeedback } from "Dev/Mobile/Motion";
import { React, toNode } from "DoraX";
import { Color, Color3, DrawNode, Label, Node, Size, Vec2 } from "Dora";
import * as ScrollArea from "UI/Control/Basic/ScrollArea";
import { attachGamepad, selectGamepadNode } from "Dev/Mobile/Gamepad";
import { groupFeedProjects, type FeedEntry, type FeedProjectSortCache } from "Dev/Mobile/FeedModel";

const fontName = goTheme.font;

const railWidth = 48;
const groupHeight = 36;
const rowHeight = 48;
const rowBuffer = rowHeight * 3;
const filterTag = "mobile-filter";
const backTag = "mobile-project-index-back";
const refreshTag = "mobile-project-index-refresh";

// The feed rebuilds the index when editing filters or refreshing the catalog.
// Keep the logical row, not a node or a position in the old filtered list.
export interface ProjectIndexFocus {
	gamepad?: boolean;
	entryId?: string;
	action?: string;
}

type FilterControl = { id: string; x: number; y: number };

// Vertical moves always visit the adjacent row, including a short final row
// and the widely separated page controls. Horizontal moves stay in one row.
function nextFilterControl(rows: FilterControl[][], tag: string, direction: string) {
	for (let i = 0; i < rows.length; i++) {
		const row = rows[i];
		const col = row.findIndex(item => item.id === tag);
		if (col < 0) continue;
		let next: FilterControl | undefined;
		if (direction === "dpleft" || direction === "dpright") {
			next = row[col + (direction === "dpleft" ? -1 : 1)];
		} else {
			const adjacent = rows[i + (direction === "dpup" ? -1 : 1)];
			const x = row[col].x;
			if (adjacent !== undefined) {
				for (const item of adjacent) {
					if (!next || math.abs(item.x - x) < math.abs(next.x - x)) next = item;
				}
			}
		}
		return next?.id;
	}
}

type Scroll = ReturnType<typeof ScrollArea> & {
	offset: Vec2.Type;
	scrollTo(this: Scroll, offset: Vec2.Type): void;
	resetSize(this: Scroll, width: number, height: number, viewWidth: number, viewHeight: number): void;
};

function ellipsize(text: string, limit: number) {
	const length = utf8.len(text)[0] ?? 0;
	if (length <= limit) return text;
	const stop = utf8.offset(text, math.max(2, limit)) ?? text.length;
	return string.sub(text, 1, stop - 1) + "…";
}

function addLabel(parent: Node.Type, text: string, size: number, color: number, x: number, y: number, anchor = Vec2(0, 0.5)) {
	const label = Label(fontName, size, true)!;
	label.text = text; label.color3 = Color3(color); label.position = Vec2(x, y); label.anchor = anchor;
	label.renderOrder = math.max(15000, parent.renderOrder) + 2;
	label.addTo(parent);
	return label;
}

function roundedVerts(x: number, y: number, width: number, height: number, radius: number) {
	const verts: Vec2.Type[] = [];
	const r = math.max(0, math.min(radius, width / 2, height / 2));
	const corners = [
		{ x: x + width - r, y: y + r, start: -math.pi / 2 },
		{ x: x + width - r, y: y + height - r, start: 0 },
		{ x: x + r, y: y + height - r, start: math.pi / 2 },
		{ x: x + r, y: y + r, start: math.pi },
	];
	for (const corner of corners) {
		for (let step = 0; step <= 6; step++) {
			const angle = corner.start + step * math.pi / 12;
			verts.push(Vec2(corner.x + math.cos(angle) * r, corner.y + math.sin(angle) * r));
		}
	}
	return verts;
}

// Both entry points use the same funnel, count and touch target.
export function createFilterButton(tag: string, selected: string[], zh: boolean, compact: boolean, tap: () => void) {
	const count = selected.filter(value => value !== "mobile-feed").length;
	const active = count > 0;
	const width = compact ? 48 : 100;
	const node = Node();
	node.tag = tag;
	node.size = Size(width, 42);
	node.anchor = Vec2.zero;
	node.touchEnabled = true;
	node.swallowTouches = true;
	node.renderGroup = true;
	pressFeedback(node);
	node.onTapped(tap);
	const ink = active ? goTheme.brand : goTheme.buttonText;
	const bg = DrawNode();
	bg.drawPolygon(roundedVerts(0, 4, width, 34, goTheme.radius), Color(active ? goTheme.selected : goTheme.button),
		goTheme.borderWidth / 2, Color(active ? goTheme.selected : goTheme.buttonBorder));
	const x = compact ? 14 : 17;
	for (const [offset, half] of [[5, 8], [0, 5], [-5, 2]]) {
		bg.drawSegment(Vec2(x - half, 21 + offset), Vec2(x + half, 21 + offset), 0.9, Color(ink));
	}
	bg.addTo(node);
	if (!compact) addLabel(node, zh ? "筛选" : "Filter", 12, ink, 49, 21, Vec2(0.5, 0.5));
	const badgeX = width - (compact ? 13 : 16);
	bg.drawDot(Vec2(badgeX, 21), 10, Color(active ? goTheme.brand : goTheme.border));
	addLabel(node, active ? tostring(count) : (zh ? "全" : "All"), count > 99 ? 9 : 11,
		active ? goTheme.onAccent : goTheme.buttonText, badgeX, 21, Vec2(0.5, 0.5));
	return node;
}

export function ProjectIndex(props: {
	entries: FeedEntry[];
	sortCache?: FeedProjectSortCache;
	indexFocus?: ProjectIndexFocus;
	tags?: string[];
	selected: string[];
	draft?: string[];
	page: number;
	focus: string;
	gamepad: boolean;
	dialogOnly?: boolean;
	matches: number;
	onFilterFocus?(tag: string): void;
	onEdit(tags: string[] | undefined, page: number, focus: string, gamepad?: boolean): void;
	onApply(tags: string[]): void;
	kind?: "local" | "discover";
	current?: FeedEntry;
	x: number;
	y: number;
	width: number;
	height: number;
	zh: boolean;
	discoverEmptyTitle?: string;
	refreshing?: boolean;
	refreshStatus?: string;
	onRefresh?(): void;
	onStatusReady?(update: (message: string) => void): void;
	onClose(): void;
	onSelect(entry: FeedEntry): void;
}) {
	const onCreate = () => {
		const root = Node();
		root.tag = "mobile-project-index";
		root.anchor = Vec2.zero;
		root.size = Size(props.width, props.height);
		root.renderGroup = true;
		root.renderOrder = 15000;
		root.touchEnabled = true;
		root.swallowTouches = true;
		const discover = props.kind === "discover";
		const canRefresh = discover && props.onRefresh !== undefined;
		const tags = props.tags ?? [];
		const showTags = tags.length > 1;
		const indexFocus: ProjectIndexFocus = props.indexFocus ?? {};
		const headerHeight = showTags && props.width < 390 ? 110 : 72;
		const openFilter = (gamepad = false) => props.onEdit(props.selected.slice(), 0, "mobile-filter-0", gamepad);
		const focusRows: FilterControl[][] = [];
		const button = (parent: Node.Type, id: string, title: string, x: number, y: number, width: number,
			tap: () => void, style: "normal" | "selected" | "primary" | "toggle" = "normal", height = 40) => {
			const control = { id, x: x + width / 2, y };
			const row = focusRows[focusRows.length - 1];
			if (row === undefined || row[0].y !== y) focusRows.push([control]);
			else row.push(control);
			const node = Node();
			node.tag = id;
			node.anchor = Vec2.zero;
			node.position = Vec2(x, y - height / 2);
			node.size = Size(width, height);
			node.touchEnabled = true;
			node.swallowTouches = true;
			pressFeedback(node);
			node.onTapped(tap);
			node.renderOrder = parent.renderOrder;
			node.addTo(parent);
			const primary = style === "primary";
			const checked = style === "selected";
			const highlighted = checked || style === "toggle";
			const bg = DrawNode();
			bg.renderOrder = parent.renderOrder + 1;
			bg.drawPolygon(roundedVerts(0, 0, width, height, goTheme.radius),
				Color(primary ? goTheme.brand : highlighted ? goTheme.selected : goTheme.button),
				goTheme.borderWidth / 2, Color(primary ? goTheme.brand : highlighted ? goTheme.selected : goTheme.buttonBorder));
			if (checked) {
				const mid = height / 2;
				bg.drawSegment(Vec2(12, mid), Vec2(16, mid - 4), 1, Color(goTheme.brand));
				bg.drawSegment(Vec2(16, mid - 4), Vec2(23, mid + 4), 1, Color(goTheme.brand));
			}
			bg.addTo(node);
			const label = addLabel(node, title, 13, primary ? goTheme.onAccent : highlighted ? goTheme.brand : goTheme.buttonText,
				width / 2 + (checked ? 8 : 0), height / 2, Vec2(0.5, 0.5));
			const length = utf8.len(title)[0] ?? 0;
			for (let limit = length; limit > 3 && label.width > width - (checked ? 40 : 14); limit--) label.text = ellipsize(title, limit - 1);
			return label;
		};
		const showFilter = (draft: string[]) => {
			const zh = props.zh;
			const overlay = Node();
			overlay.tag = "mobile-tag-dialog";
			overlay.size = root.size;
			overlay.anchor = Vec2.zero;
			overlay.order = 16000;
			overlay.renderOrder = 16000;
			overlay.touchEnabled = true;
			overlay.swallowTouches = true;
			overlay.addTo(root);
			const width = math.min(560, props.width - 24);
			const padding = width < 360 ? 12 : 20;
			const inner = width - padding * 2;
			const gap = 10;
			const cols = math.max(1, math.floor((inner + gap) / 138));
			const cell = (inner + gap) / cols;
			const compact = props.height < 380;
			const top = compact ? 62 : 82;
			const bottom = compact ? 60 : 76;
			const step = compact ? 46 : 50;
			const available = props.height - 20 - top - bottom;
			const pages = tags.length > cols * math.max(1, math.floor(available / step));
			const selectedOnly = pages && props.page < 0;
			const visible = selectedOnly ? draft : tags;
			const pager = pages ? 44 : 0;
			const rows = math.min(math.ceil(tags.length / cols), math.max(1, math.floor((available - pager) / step)));
			const height = top + rows * step + pager + bottom;
			const perPage = cols * rows;
			const last = math.ceil(visible.length / perPage) - 1;
			const page = math.max(0, math.min(selectedOnly ? -props.page - 1 : props.page, last));
			const pageKey = (value: number) => selectedOnly ? -value - 1 : value;
			const pageTags = visible.slice(page * perPage, (page + 1) * perPage);
			const panel = Node();
			panel.anchor = Vec2.zero;
			panel.position = Vec2((props.width - width) / 2, (props.height - height) / 2);
			panel.size = Size(width, height);
			panel.renderOrder = overlay.renderOrder;
			panel.addTo(overlay);
			const surface = DrawNode();
			surface.renderOrder = panel.renderOrder;
			surface.drawPolygon(roundedVerts(-panel.x, -panel.y, props.width, props.height, 0), Color(goTheme.scrim), 0, Color(0));
			surface.drawPolygon(roundedVerts(0, 0, width, height, 16), Color(goTheme.panel), goTheme.borderWidth / 2, Color(goTheme.border));
			surface.addTo(panel);
			let usingPad = false;
			const edit = (values: string[], nextPage: number, focus: string) => props.onEdit(values, nextPage, focus, usingPad);
			const change = (delta: number, focus = "mobile-filter-0") => {
				if (last > 0) edit(draft, pageKey((page + last + 1 + delta) % (last + 1)), focus);
			};
			const cancel = () => props.onEdit(undefined, 0, "");
			const apply = () => props.onApply(draft);
			const reset = () => edit([tags[0]], 0, "mobile-filter-0");
			const labels: Record<string, string> = {
				"mobile-feed": zh ? "全部作品" : "All games",
				"ktr-2026": zh ? "KTR 掌机赛道" : "KTR 2026",
				"minigame-2026": zh ? "2026 社区小游戏" : "Minigames 2026",
				gamepad: zh ? "手柄" : "Gamepad",
				touch: zh ? "触屏" : "Touch",
				dora: "Dora", godot: "Godot", love2d: "LÖVE",
			};
			const titleY = height - (compact ? 20 : 28);
			addLabel(panel, zh ? "筛选作品" : "Filter games", 18, goTheme.text, padding, titleY);
			const count = zh ? `已选 ${draft.length} · 匹配 ${props.matches} 款` : `${draft.length} selected · ${props.matches} games`;
			const summary = inner >= 400 ? count + (zh ? "  ·  同时满足所选标签" : "  ·  Match all tags") : count;
			const status = addLabel(panel, summary, 12, props.matches === 0 ? goTheme.brand : goTheme.muted, padding, height - top + 17);
			if (pages) button(panel, "mobile-filter-selected", selectedOnly ? (zh ? "看全部" : "All tags") : (zh ? "看已选" : "Selected"),
				width - padding - 86, titleY, 86, () => edit(draft, selectedOnly ? 0 : -1, "mobile-filter-0"), selectedOnly ? "toggle" : "normal", 32);
			pageTags.forEach((tag, i) => {
				const active = draft.indexOf(tag) >= 0;
				const id = `mobile-filter-${i}`;
				button(panel, id, labels[tag] ?? tag, padding + i % cols * cell,
					height - top - (math.floor(i / cols) + 0.5) * step, cell - gap, () => {
						if (active && draft.length === 1) {
							status.text = zh ? "请至少保留一个标签" : "Keep at least one tag";
							status.color3 = Color3(goTheme.brand);
							let remaining = 1.4;
							status.schedule(dt => {
								remaining -= dt;
								if (remaining > 0) return false;
								status.text = summary;
								status.color3 = Color3(props.matches === 0 ? goTheme.brand : goTheme.muted);
								return true;
							});
							return;
						}
						const next = tag === "mobile-feed" ? [tag] : active ? draft.filter(value => value !== tag)
							: [...draft.filter(value => value !== "mobile-feed"), tag];
						const nextPage = selectedOnly ? math.min(page, math.floor((next.length - 1) / perPage)) : page;
						const nextIndex = selectedOnly ? math.min(i, next.length - nextPage * perPage - 1) : i;
						edit(next, pageKey(nextPage), `mobile-filter-${nextIndex}`);
					}, active ? "selected" : "normal", compact ? 36 : 40);
			});
			if (last > 0) {
				button(panel, "mobile-filter-prev", "‹ LB", padding, bottom + 20, 68, () => change(-1, "mobile-filter-prev"), "normal", 32);
				addLabel(panel, `${page + 1} / ${last + 1}`, 13, goTheme.muted, width / 2, bottom + 20, Vec2(0.5, 0.5));
				button(panel, "mobile-filter-next", "RB ›", width - padding - 68, bottom + 20, 68, () => change(1, "mobile-filter-next"), "normal", 32);
			}
			const w = (inner + gap) / 3;
			const footerY = bottom / 2;
			const cancelLabel = button(panel, "mobile-filter-cancel", zh ? "取消" : "Cancel", padding, footerY, w - gap, cancel);
			const resetLabel = button(panel, "mobile-filter-reset", zh ? "重置" : "Reset", padding + w, footerY, w - gap, reset);
			const applyLabel = button(panel, "mobile-filter-apply", zh ? "应用" : "Apply", padding + 2 * w, footerY, w - gap, apply, "primary");
			const hints = () => {
				cancelLabel.text = zh ? "B  取消" : "B Cancel";
				resetLabel.text = zh ? "X  重置" : "X Reset";
				applyLabel.text = zh ? "Start 应用" : "Start Apply";
				if (applyLabel.width > w - gap - 8) applyLabel.text = zh ? "应用" : "Apply";
			};
			if (props.gamepad) hints();
			const initialTag = focusRows.some(row => row.some(item => item.id === props.focus)) ? props.focus : "mobile-filter-0";
			attachGamepad(overlay, { initialTag, initiallyActive: props.gamepad, compactFocus: true,
				onActive: () => { indexFocus.gamepad = true; hints(); },
				onBack: cancel,
				onActivate: target => { usingPad = true; target.emit("Tapped"); usingPad = false; },
				onButton: (key, _id, selectedTag) => {
					if (key === "dpleft" || key === "dpright" || key === "dpup" || key === "dpdown") {
						const next = nextFilterControl(focusRows, selectedTag ?? initialTag, key);
						if (next !== undefined) {
							selectGamepadNode(overlay, next);
							props.onFilterFocus?.(next);
						}
						return true;
					}
					usingPad = true;
					if (key === "start") apply();
					else if (key === "x") reset();
					else if (key === "leftshoulder" || key === "rightshoulder") change(key === "leftshoulder" ? -1 : 1);
					else { usingPad = false; return false; }
					usingPad = false;
					return true;
				},
			});
		};
		// Register during construction. Enter is posted later, after any other
		// controller events in this frame. The router checks attachment on use.
		if (props.dialogOnly && props.draft) {
			showFilter(props.draft);
			return root;
		}
		if (showTags) {
			const filter = createFilterButton(filterTag, props.selected, props.zh, false, () => openFilter());
			filter.position = Vec2(headerHeight > 72 ? 14 : props.width - 202, props.height - (headerHeight > 72 ? 101 : 57));
			filter.addTo(root);
		}
		const footerHeight = canRefresh ? 64 : 36;
		addLabel(root, `${discover ? (props.zh ? "发现作品" : "DISCOVER") : (props.zh ? "本地作品" : "LOCAL")} · ${props.entries.length}`, 18, goTheme.text,
			16, props.height - 34);
		const back = Node(); back.tag = backTag; back.anchor = Vec2.zero;
		back.position = Vec2(props.width - 96, props.height - 62); back.size = Size(80, 44); back.touchEnabled = true; back.swallowTouches = true;
		const backIcon = toNode(GoIcon({name: "next", x: 68, y: 13, size: 18}));
		if (backIcon) back.addChild(backIcon);
		pressFeedback(back);
		back.onTapped(props.onClose); back.addTo(root);
		addLabel(back, props.zh ? "返回" : "Back", 14, goTheme.brand, 60, 22, Vec2(1, 0.5));

		const groups = groupFeedProjects(props.entries, props.sortCache);
		const listX = railWidth + 8;
		const listWidth = math.max(40, props.width - listX - 14);
		const listHeight = math.max(40, props.height - headerHeight - footerHeight);
		const scroll = ScrollArea({ width: listWidth, height: listHeight, paddingX: 0, paddingY: 28, scrollBar: false }) as Scroll;
		scroll.tag = "mobile-project-index-scroll"; scroll.position = Vec2(listX + listWidth / 2, footerHeight + listHeight / 2); scroll.addTo(root);
		const flat: { entry: FeedEntry; groupIndex: number; centerFromTop: number }[] = [];
		const groupOffsets: number[] = [];
		const groupFirstRows: number[] = [];
		const isCurrent = (entry: FeedEntry) => entry === props.current
			|| (entry.fileName !== undefined && entry.fileName === props.current?.fileName)
			|| (entry.workDir !== undefined && entry.workDir === props.current?.workDir);
		let total = 0;
		for (let groupIndex = 0; groupIndex < groups.length; groupIndex++) {
			const group = groups[groupIndex];
			groupOffsets.push(total);
			groupFirstRows.push(flat.length);
			const heading = Node(); heading.tag = `mobile-project-index-group-${group.key}`;
			heading.anchor = Vec2(0, 1); heading.position = Vec2(0, listHeight - total);
			heading.size = Size(listWidth, groupHeight); heading.addTo(scroll.view);
			const groupTitle = group.key === "#" ? (props.zh ? "其它" : "Other") : group.key;
			const headingBg = DrawNode();
			headingBg.drawSegment(Vec2(38, 18), Vec2(listWidth - 4, 18), 0.5, Color(goTheme.border));
			headingBg.addTo(heading);
			addLabel(heading, groupTitle, 12, goTheme.brand, 8, 18);
			total += groupHeight;
			for (const entry of group.entries) {
				flat.push({ entry, groupIndex, centerFromTop: total + rowHeight / 2 });
				total += rowHeight;
			}
		}
		const rowTag = (index: number) => `mobile-project-index-entry-${index}`;
		const titleLimit = math.max(6, math.floor((listWidth - (discover ? 108 : 54)) / 10));
		const mountRow = (index: number, offset: number) => {
			const { entry, centerFromTop } = flat[index];
			const top = listHeight + offset - centerFromTop + rowHeight / 2;
			const row = Node(); row.tag = rowTag(index); row.anchor = Vec2(0, 1);
			row.position = Vec2(0, top); row.size = Size(listWidth, rowHeight);
			row.visible = top >= 0 && top - rowHeight <= listHeight;
			pressFeedback(row); row.touchEnabled = true; row.swallowTouches = true;
			row.onTapped(() => props.onSelect(entry)); row.addTo(scroll.view);
			const selected = isCurrent(entry);
			const rowBg = DrawNode();
			rowBg.drawSegment(Vec2(8, 1), Vec2(listWidth - 8, 1), 0.5, Color(goTheme.border));
			if (selected) rowBg.drawSegment(Vec2(5, 13), Vec2(5, rowHeight - 13), 1.5, Color(goTheme.brand));
			rowBg.addTo(row);
			addLabel(row, ellipsize(entry.title, titleLimit), 14,
				selected ? goTheme.brand : goTheme.text, 16, rowHeight / 2);
			if (discover && entry.installed) addLabel(row, props.zh ? "已下载" : "Ready", 11, goTheme.brand, listWidth - 8, rowHeight / 2, Vec2(1, 0.5));
			return row;
		};
		const firstRowAtOrAfter = (y: number) => {
			let first = 0;
			let last = flat.length;
			while (first < last) {
				const middle = math.floor((first + last) / 2);
				if (flat[middle].centerFromTop < y) first = middle + 1;
				else last = middle;
			}
			return first;
		};
		const mountedRows: Record<number, Node.Type | undefined> = {};
		let mountedFirst = 0;
		let mountedEnd = 0;
		const updateRows = (offset: number) => {
			const first = firstRowAtOrAfter(offset - rowBuffer);
			const end = firstRowAtOrAfter(offset + listHeight + rowBuffer);
			if (first === mountedFirst && end === mountedEnd) return;
			for (let i = mountedFirst; i < mountedEnd; i++) {
				if (i >= first && i < end) continue;
				mountedRows[i]?.removeFromParent(true);
				mountedRows[i] = undefined;
			}
			for (let i = first; i < end; i++) {
				if (i < mountedFirst || i >= mountedEnd) mountedRows[i] = mountRow(i, offset);
			}
			mountedFirst = first;
			mountedEnd = end;
		};
		if (groups.length === 0) {
			addLabel(scroll.view, discover ? props.discoverEmptyTitle ?? (props.zh ? "暂无发现作品" : "No discovered games yet") : (props.zh ? "还没有本地作品" : "No local games yet"), 14, goTheme.muted,
				listWidth / 2, listHeight / 2, Vec2(0.5, 0.5));
		}
		scroll.resetSize(listWidth, listHeight, listWidth, total);
		const maxOffset = () => math.max(0, total - listHeight);
		const scrollToOffset = (offset: number) => {
			scroll.unschedule();
			scroll.scrollTo(Vec2(0, math.max(0, math.min(maxOffset(), offset))));
		};
		let selectedIndex = indexFocus.entryId === undefined ? -1 : flat.findIndex(item => item.entry.id === indexFocus.entryId);
		if (selectedIndex < 0) selectedIndex = math.max(0, flat.findIndex(item => isCurrent(item.entry)));
		const headerTag = showTags ? filterTag : backTag;
		// Keep a pending refresh under its initiating cursor. Otherwise a second
		// A could open the fallback game, filter, or Back while the catalog loads.
		const refreshFocusable = canRefresh && (!props.refreshing || indexFocus.action === refreshTag);
		const focus = (action?: string) => {
			indexFocus.entryId = flat[selectedIndex]?.entry.id;
			indexFocus.action = action;
			selectGamepadNode(root, action ?? rowTag(selectedIndex));
		};

		const popup = Node(); popup.visible = false; popup.position = Vec2(railWidth + 48, props.height / 2); popup.addTo(root);
		const popupShape = DrawNode();
		popupShape.drawPolygon(roundedVerts(-28, -28, 56, 56, 16), Color(goTheme.panel), goTheme.borderWidth / 2, Color(goTheme.border)); popupShape.addTo(popup);
		const popupLabel = addLabel(popup, "", 18, goTheme.brand, 0, 0, Vec2(0.5, 0.5));
		popupLabel.tag = "mobile-project-index-popup-label";
		const rail = Node(); rail.tag = "mobile-project-index-rail"; rail.anchor = Vec2.zero;
		rail.position = Vec2(0, footerHeight); rail.size = Size(railWidth, listHeight);
		rail.touchEnabled = groups.length > 0; rail.swallowTouches = true; rail.addTo(root);
		const railLabels: Label.Type[] = [];
		for (let i = 0; i < groups.length; i++) {
			const y = listHeight - (i + 0.5) * listHeight / groups.length;
			railLabels.push(addLabel(rail, groups[i].key, groups.length > 20 ? 9 : 11, goTheme.muted, railWidth / 2, y, Vec2(0.5, 0.5)));
		}
		let activeGroup = flat[selectedIndex]?.groupIndex ?? 0;
		const selectGroup = (groupIndex: number, showPopup: boolean) => {
			if (groups.length === 0) return;
			activeGroup = math.max(0, math.min(groups.length - 1, groupIndex));
			for (let i = 0; i < railLabels.length; i++) railLabels[i].color3 = Color3(i === activeGroup ? goTheme.brand : goTheme.muted);
			popupLabel.text = groups[activeGroup].key === "#" ? (props.zh ? "其它" : "Other") : groups[activeGroup].key;
			popup.visible = showPopup;
		};
		selectGroup(activeGroup, false);
		scroll.slot("Scrolled", () => {
			const offset = scroll.offset.y;
			updateRows(offset);
			const selected = flat[selectedIndex];
			if (selected === undefined || (selected.centerFromTop >= offset && selected.centerFromTop <= offset + listHeight)) return;
			const nearest = selected.centerFromTop < offset
				? firstRowAtOrAfter(offset)
				: firstRowAtOrAfter(offset + listHeight) - 1;
			selectedIndex = math.max(0, math.min(flat.length - 1, nearest));
			selectGroup(flat[selectedIndex].groupIndex, popup.visible);
			focus(indexFocus.action);
		});
		if (flat[selectedIndex] !== undefined) scrollToOffset(flat[selectedIndex].centerFromTop - listHeight / 2);
		const jumpToGroup = (worldLocation: Vec2.Type) => {
			if (groups.length === 0) return;
			const point = rail.convertToNodeSpace(worldLocation);
			if (point.x < 0 || point.x > railWidth || point.y < 0 || point.y > listHeight) {
				popup.visible = false;
				return;
			}
			popup.y = footerHeight + math.max(32, math.min(listHeight - 32, point.y));
			const groupIndex = math.min(groups.length - 1, math.floor((listHeight - point.y) / listHeight * groups.length));
			selectedIndex = groupFirstRows[groupIndex];
			selectGroup(groupIndex, true);
			scrollToOffset(groupOffsets[groupIndex]);
			focus();
		};
		rail.onTapBegan(touch => jumpToGroup(touch.worldLocation));
		// Captured motion continues after TapEnded fires at the rail boundary.
		rail.onTapMoved(touch => { if (popup.visible) jumpToGroup(touch.worldLocation); });
		rail.onTapEnded(() => { popup.visible = false; });
		root.onAppEvent(event => {
			if (event === "WindowFocusLost" || event === "WindowHidden"
				|| event === "WillEnterBackground" || event === "DidEnterBackground") popup.visible = false;
		});

		const hint = () => {
			if (!indexFocus.gamepad) return props.zh ? "拖动左侧刻度快速定位" : "Drag the index to jump";
			const filter = showTags ? (props.zh ? "Y 筛选 · " : "Y Filter · ") : "";
			const refresh = canRefresh ? (props.zh ? "X 刷新 · " : "X Refresh · ") : "";
			return filter + refresh + (props.zh ? "B 返回" : "B Back");
		};
		let showHint: () => void;
		if (canRefresh) {
			const refresh = Node(); refresh.tag = refreshTag;
			refresh.anchor = Vec2.zero; refresh.position = Vec2(16, 10); refresh.size = Size(76, 44);
			refresh.touchEnabled = refreshFocusable; refresh.swallowTouches = true;
			pressFeedback(refresh); refresh.onTapped(() => { if (!props.refreshing) props.onRefresh?.(); }); refresh.addTo(root);
			const border = DrawNode(); border.renderOrder = 15001;
			border.drawPolygon(roundedVerts(0, 6, 76, 32, 16), Color(0), goTheme.borderWidth / 2, Color(goTheme.border)); border.addTo(refresh);
			addLabel(refresh, props.refreshing ? (props.zh ? "刷新中…" : "Syncing…") : (props.zh ? "刷新" : "Refresh"), 12,
				props.refreshing ? goTheme.muted : goTheme.brand, 38, 22, Vec2(0.5, 0.5));
			const status = addLabel(root, "", 11, goTheme.muted, 104, 32);
			status.tag = "mobile-project-index-refresh-status";
			let currentStatus = props.refreshStatus ?? "";
			showHint = () => {
				if (currentStatus === "") { status.text = hint(); return; }
				const width = props.width - 120;
				const text = ellipsize(string.gsub(currentStatus, "[\r\n]+", " ")[0], math.max(4, math.floor(width / 11)));
				status.text = indexFocus.gamepad && !props.refreshing ? `${hint()}  ·  ${text}` : text;
				if (status.width > width) status.text = text;
			};
			props.onStatusReady?.(message => { currentStatus = message; showHint(); });
		} else {
			const status = addLabel(root, "", 11, goTheme.muted, props.width / 2, footerHeight / 2, Vec2(0.5, 0.5));
			showHint = () => { status.text = hint(); };
		}
		showHint();
		const moveSelection = (delta: number) => {
			if (flat.length === 0) return;
			selectedIndex = math.max(0, math.min(flat.length - 1, selectedIndex + delta));
			scrollToOffset(flat[selectedIndex].centerFromTop - listHeight / 2);
			selectGroup(flat[selectedIndex].groupIndex, false);
			focus();
		};
		const actions = [backTag];
		if (showTags) actions.push(filterTag);
		if (flat.length > 0) actions.push("list");
		if (refreshFocusable) actions.push(refreshTag);
		const initialTag = indexFocus.action !== undefined && actions.indexOf(indexFocus.action) >= 0
			? indexFocus.action : flat.length > 0 ? rowTag(selectedIndex) : headerTag;
		const gamepadOptions = {
			initialTag,
			initiallyActive: indexFocus.gamepad,
			onActive: () => { indexFocus.gamepad = true; showHint(); },
			onBack: () => props.onClose(),
			onScroll: (amount: number) => scrollToOffset(scroll.offset.y + amount),
			onButton: (button: string, _id: number, selectedTag?: string) => {
				const tag = selectedTag ?? initialTag;
				const header = tag === filterTag || tag === backTag;
				const list = !header && tag !== refreshTag;
				if (showTags && (button === "y" || (button === "a" && tag === filterTag))) {
					indexFocus.action = list ? undefined : tag;
					indexFocus.entryId = flat[selectedIndex]?.entry.id;
					openFilter(true);
					return true;
				}
				if (button === "x" && canRefresh) { if (!props.refreshing) props.onRefresh?.(); return true; }
				if (button === "leftshoulder" || button === "rightshoulder") {
					const pos = actions.indexOf(list ? "list" : tag);
					const next = actions[(pos + actions.length + (button === "leftshoulder" ? -1 : 1)) % actions.length];
					if (next === "list") moveSelection(0);
					else focus(next);
					return true;
				}
				if (button === "dpup") {
					if (!header) {
						if (flat.length === 0 || (list && selectedIndex === 0)) focus(headerTag);
						else moveSelection(list ? -1 : 0);
					}
					return true;
				}
				if (button === "dpdown") {
					if (header && flat.length > 0) moveSelection(0);
					else if (list && selectedIndex + 1 < flat.length) moveSelection(1);
					else if (refreshFocusable) focus(refreshTag);
					return true;
				}
				if (button === "dpleft" || button === "dpright") {
					if (header) focus(button === "dpleft" ? headerTag : backTag);
					else if (list) {
						const nextGroup = activeGroup + (button === "dpright" ? 1 : -1);
						if (nextGroup >= 0 && nextGroup < groups.length) { selectedIndex = groupFirstRows[nextGroup]; moveSelection(0); }
					}
					return true;
				}
				// Let the router activate the focused row or action via its own Tapped handler.
				return false;
			},
		};
		if (showTags && props.draft) showFilter(props.draft);
		else attachGamepad(root, gamepadOptions);
		return root;
	};
	return <custom-node tag="mobile-project-index-container" x={props.x} y={props.y} width={props.width} height={props.height}
		order={15000} renderOrder={15000} onCreate={onCreate} />;
}
