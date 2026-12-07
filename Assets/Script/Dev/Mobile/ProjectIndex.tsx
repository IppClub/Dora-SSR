import { goTheme } from "Dev/Mobile/Theme";
import { GoIcon } from "Dev/Mobile/Visual";
import { pressFeedback } from "Dev/Mobile/Motion";
import { React, toNode } from "DoraX";
import { Color, Color3, DrawNode, Label, Node, Size, Vec2 } from "Dora";
import * as ScrollArea from "UI/Control/Basic/ScrollArea";
import { attachGamepad, selectGamepadNode } from "Dev/Mobile/Gamepad";
import { groupFeedProjects, type FeedEntry, type FeedProjectSortCache } from "Dev/Mobile/FeedModel";

const fontName = goTheme.font;
const headerHeight = 72;
const railWidth = 48;
const groupHeight = 36;
const rowHeight = 48;
const rowBuffer = rowHeight * 3;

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
	label.renderOrder = 15002;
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

export function ProjectIndex(props: {
	entries: FeedEntry[];
	sortCache?: FeedProjectSortCache;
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
		const footerHeight = canRefresh ? 64 : 36;
		addLabel(root, `${discover ? (props.zh ? "发现作品" : "DISCOVER") : (props.zh ? "本地作品" : "LOCAL")} · ${props.entries.length}`, 18, goTheme.text,
			16, props.height - 34);
		const back = Node(); back.tag = "mobile-project-index-back"; back.anchor = Vec2.zero;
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
		const titleLimit = math.max(8, math.floor((listWidth - 54) / 9));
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
		let selectedIndex = math.max(0, flat.findIndex(item => isCurrent(item.entry)));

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
			selectGamepadNode(root, rowTag(selectedIndex));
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
			selectGamepadNode(root, rowTag(selectedIndex));
		};
		rail.onTapBegan(touch => jumpToGroup(touch.worldLocation));
		// Captured motion continues after TapEnded fires at the rail boundary.
		rail.onTapMoved(touch => { if (popup.visible) jumpToGroup(touch.worldLocation); });
		rail.onTapEnded(() => { popup.visible = false; });
		root.onAppEvent(event => {
			if (event === "WindowFocusLost" || event === "WindowHidden"
				|| event === "WillEnterBackground" || event === "DidEnterBackground") popup.visible = false;
		});

		const hint = props.zh ? "拖动左侧刻度快速定位" : "Drag the index to jump";
		if (canRefresh) {
			const refresh = Node(); refresh.tag = "mobile-project-index-refresh";
			refresh.anchor = Vec2.zero; refresh.position = Vec2(16, 10); refresh.size = Size(76, 44);
			refresh.touchEnabled = !props.refreshing; refresh.swallowTouches = true;
			pressFeedback(refresh); refresh.onTapped(() => { if (!props.refreshing) props.onRefresh?.(); }); refresh.addTo(root);
			const border = DrawNode(); border.renderOrder = 15001;
			border.drawPolygon(roundedVerts(0, 6, 76, 32, 16), Color(0), goTheme.borderWidth / 2, Color(goTheme.border)); border.addTo(refresh);
			addLabel(refresh, props.refreshing ? (props.zh ? "刷新中…" : "Syncing…") : (props.zh ? "刷新" : "Refresh"), 12,
				props.refreshing ? goTheme.muted : goTheme.brand, 38, 22, Vec2(0.5, 0.5));
			const status = addLabel(root, "", 11, goTheme.muted, 104, 32);
			status.tag = "mobile-project-index-refresh-status";
			const update = (message: string) => { status.text = ellipsize(string.gsub(message !== "" ? message : hint, "[\r\n]+", " ")[0], math.max(4, math.floor((props.width - 120) / 11))); };
			update(props.refreshStatus ?? ""); props.onStatusReady?.(update);
		} else addLabel(root, hint, 9, goTheme.muted, props.width / 2, footerHeight / 2, Vec2(0.5, 0.5));
		const moveSelection = (delta: number) => {
			if (flat.length === 0) return;
			selectedIndex = math.max(0, math.min(flat.length - 1, selectedIndex + delta));
			scrollToOffset(flat[selectedIndex].centerFromTop - listHeight / 2);
			selectGroup(flat[selectedIndex].groupIndex, false);
			selectGamepadNode(root, rowTag(selectedIndex));
		};
		const gamepadOptions = {
			initialTag: flat.length > 0 ? rowTag(selectedIndex) : "mobile-project-index-back",
			onBack: () => props.onClose(),
			onScroll: (amount: number) => scrollToOffset(scroll.offset.y + amount),
			onButton: (button: string) => {
				if (button === "x" && canRefresh) { if (!props.refreshing) props.onRefresh?.(); return true; }
				if (button === "dpup") { moveSelection(-1); return true; }
				if (button === "dpdown") { moveSelection(1); return true; }
				if (button === "dpleft" || button === "dpright") {
					const nextGroup = math.max(0, math.min(groups.length - 1, activeGroup + (button === "dpright" ? 1 : -1)));
					if (groups.length > 0) { selectedIndex = groupFirstRows[nextGroup]; moveSelection(0); }
					return true;
				}
				if (button === "a" && flat[selectedIndex]) { props.onSelect(flat[selectedIndex].entry); return true; }
				return false;
			},
		};
		// A custom-node is parented after onCreate returns. Defer registration so
		// the gamepad router does not discard this screen as detached.
		root.schedule(() => { attachGamepad(root, gamepadOptions); return true; });
		return root;
	};
	return <custom-node tag="mobile-project-index-container" x={props.x} y={props.y} width={props.width} height={props.height}
		order={15000} renderOrder={15000} onCreate={onCreate} />;
}
