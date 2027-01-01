import { React } from "DoraX";
import { Color3, Label, Node, TextAlign, Vec2 } from "Dora";
import * as ScrollArea from "UI/Control/Basic/ScrollArea";
import { type FeedEntry, type FeedTab } from "Dev/Mobile/FeedModel";
import { DoraMascot } from "Dev/Mobile/Mascot";
import { pressFeedback } from "Dev/Mobile/Motion";
import { goTheme as theme } from "Dev/Mobile/Theme";
import { inputLength, inputSlice } from "Dev/Mobile/TextInput";
import { GoIcon, RoundedStencil, SceneSurface as Surface } from "Dev/Mobile/Visual";

const font = theme.font;

interface Viewport {
	width: number;
	height: number;
	zh: boolean;
}

// The check marks the saved layout. The controller ring can preview either option.
export function LayoutDialog(props: Viewport & {
	handheld: boolean;
	onChoose(this: void, handheld: boolean): void;
	onCancel(this: void): void;
}) {
	const { width, height, zh } = props;
	const w = math.min(452, width - 24), h = math.min(268, height - 20);
	const cell = (w - 52) / 2, tile = h - 108;
	return <node tag="mobile-layout-dialog" order={3000} renderGroup={true} renderOrder={3000}
		width={width} height={height} anchorX={0} anchorY={0} touchEnabled={true} swallowTouches={true} onTapped={props.onCancel}>
		<draw-node><rect-shape centerX={width / 2} centerY={height / 2} width={width} height={height} fillColor={theme.scrim} /></draw-node>
		<node x={(width - w) / 2} y={(height - h) / 2} width={w} height={h} anchorX={0} anchorY={0}
			touchEnabled={true} swallowTouches={true}>
			<Surface width={w} height={h} radius={18} fillColor={theme.panel} borderWidth={1} borderColor={theme.border} renderOrder={1} />
			<label x={20} y={h - 29} anchorX={0} fontName={font} fontSize={19}
				text={zh ? "界面布局" : "Go layout"} color3={theme.text} renderOrder={3} />
			<node x={w - 52} y={h - 49} anchorX={0} anchorY={0} width={40} height={40}
				touchEnabled={true} swallowTouches={true} onTapped={props.onCancel} renderOrder={3}>
				<GoIcon name="close" x={11} y={11} size={18} />
			</node>
			{[false, true].map((pad, i) => {
				const selected = props.handheld === pad;
				const ink = selected ? theme.brand : theme.buttonText;
				const scale = math.min(1, (tile - 44) / 86, cell / 150);
				return <node tag={pad ? "mobile-layout-handheld" : "mobile-layout-touch"}
					x={18 + i * (cell + 16)} y={50} width={cell} height={tile} anchorX={0} anchorY={0}
					touchEnabled={true} swallowTouches={true} onTapped={() => props.onChoose(pad)} onMount={pressFeedback}>
					<Surface width={cell} height={tile} radius={14} fillColor={selected ? theme.selected : theme.button}
						borderWidth={1} borderColor={selected ? theme.brand : theme.border} renderOrder={2} />
					{selected ? <node renderOrder={4}><GoIcon name="check" x={cell - 26} y={tile - 26} size={17} color={ink} /></node> : undefined}
					<node x={cell / 2} y={tile / 2 + 16} scaleX={scale} scaleY={scale} renderOrder={3}>
						<Surface x={pad ? -62 : -24} y={pad ? -29 : -40} width={pad ? 124 : 48} height={pad ? 58 : 80}
							radius={pad ? 20 : 9} fillColor={theme.panel} borderWidth={2} borderColor={ink} />
						{pad ? <node>
							<Surface x={-31} y={-20} width={62} height={40} radius={4} fillColor={theme.panelRaised} />
							<draw-node>
								<rect-shape centerX={-46} width={16} height={5} fillColor={ink} />
								<rect-shape centerX={-46} width={5} height={16} fillColor={ink} />
								{[0, 1, 2, 3].map(j => <dot-shape x={46 + 7 * math.cos(j * math.pi / 2)} y={7 * math.sin(j * math.pi / 2)} radius={2.6} color={ink} />)}
							</draw-node>
						</node> : <node>
							<Surface x={-18} y={-28} width={36} height={56} radius={4} fillColor={theme.panelRaised} />
							<Surface x={-7} y={-35} width={14} height={2} radius={1} fillColor={ink} />
						</node>}
						<DoraMascot x={0} y={0} size={30} state="idle" />
					</node>
					<label x={cell / 2} y={24} fontName={font} fontSize={16} renderOrder={4}
						text={pad ? (zh ? "掌机模式" : "Handheld") : (zh ? "移动模式" : "Mobile")} color3={ink} />
				</node>;
			})}
			<label x={w / 2} y={23} fontName={font} fontSize={13} color3={theme.muted}
				text={zh ? "← → 选择      A 确认      B 取消" : "← → Select     A Confirm     B Cancel"} renderOrder={3} />
		</node>
	</node>;
}

// Only mount one page and one full-size banner, even for large catalogs.
export function handheldLayout(width: number, height: number) {
	const compact = width < 520 || height < 380;
	const stacked = width < 520 && height > width;
	const gap = compact ? 12 : 20;
	const bar = compact ? 48 : 62;
	const body = height - bar * 2 - gap;
	const listHeight = stacked ? math.floor(body * 0.46) : body;
	const rows = math.max(1, math.min(12, math.floor(listHeight / (compact ? 37 : 48))));
	const listWidth = stacked ? width - gap * 2 : math.floor((width - gap * 3) * 0.41);
	return { compact, stacked, gap, bar, body, listHeight, listWidth, rows };
}

// DoraX assigns <label> text after onMount. Measure the native label here
// so long and mixed-script titles are clipped before their first frame.
function Line(props: { tag?: string; x: number; y: number; width: number; size: number; color: number; text: string }) {
	return <custom-node tag={props.tag} x={props.x} y={props.y} anchorX={0} anchorY={0.5} onCreate={() => {
		const label = Label(font, props.size, true)!;
		const text = string.gsub(props.text, "[\r\n]+", " ")[0];
		label.color3 = Color3(props.color);
		label.text = text;
		if (label.width > props.width) {
			let low = 0, high = inputLength(text);
			while (low < high) {
				const mid = math.floor((low + high + 1) / 2);
				label.text = inputSlice(text, 0, mid) + "…";
				if (label.width <= props.width) low = mid;
				else high = mid - 1;
			}
			label.text = inputSlice(text, 0, low) + "…";
		}
		return label;
	}} />;
}

function Summary(props: { text: string; width: number; height: number; size: number }) {
	return <custom-node tag="mobile-feed-description" width={props.width} height={props.height} onCreate={() => {
		const { text, width, size } = props;
		const label = Label(font, size, true)!;
		label.textWidth = width;
		label.alignment = TextAlign.Left;
		label.lineGap = 3;
		label.color3 = Color3(theme.muted);
		label.text = "M";
		const line = label.height;
		label.text = "M\nM";
		const step = label.height - line;
		const height = line + math.max(0, math.floor((props.height - line) / step)) * step;
		label.text = text;
		label.anchor = Vec2(0, 1);
		label.position = Vec2(0, props.height);
		const root = Node();
		root.anchor = Vec2.zero;
		const limit = label.height - height;
		if (limit <= 0) root.addChild(label);
		else {
			const scroll = ScrollArea({ width, height, viewHeight: label.height, paddingX: 0, paddingY: 0, scrollBar: false }) as ReturnType<typeof ScrollArea> & { offset: Vec2.Type };
			label.position = Vec2(0, height);
			scroll.position = Vec2(width / 2, props.height - height / 2);
			scroll.tag = "mobile-feed-description-scroll";
			scroll.view.addChild(label);
			root.addChild(scroll);
			root.slot("GamepadScroll", (amount: number) => {
				scroll.offset = Vec2(0, math.max(0, math.min(limit, scroll.offset.y + amount)));
			});
		}
		return root;
	}} />;
}

function Shortcut(props: {
	tag: string; x: number; y: number; width: number; keyName: string; text: string;
	primary?: boolean; compact: boolean; disabled?: boolean; onTap(this: void): void;
}) {
	const { width, primary, compact, keyName, text } = props;
	const size = compact ? 18 : 22;
	const keyWidth = keyName.length === 1 ? size : keyName.length * 6 + 10;
	const x = text === "" ? (width - keyWidth) / 2 : compact ? 5 : 10;
	return <node tag={props.tag} x={props.x} y={props.y - 19} width={width} height={38} anchorX={0} anchorY={0}
		touchEnabled={!props.disabled} opacity={props.disabled ? 0.45 : 1} swallowTouches={true} onMount={pressFeedback} onTapped={props.onTap}>
		{primary ? <Surface width={width} height={38} radius={11} fillColor={theme.brand} /> : undefined}
		<Surface x={x} y={19 - size / 2} width={keyWidth} height={size} radius={keyName.length === 1 ? size / 2 : 5}
			fillColor={primary ? theme.onAccent : theme.button} borderWidth={primary ? 0 : 1} borderColor={theme.border} />
		<label x={x + keyWidth / 2} y={19} fontName={font} fontSize={keyName.length > 1 ? 10 : 13}
			text={keyName} color3={primary ? theme.brand : theme.text} />
		{text !== "" ? <label x={x + keyWidth + (compact ? 4 : 7)} y={19} anchorX={0} fontName={font} fontSize={compact ? 12 : 14}
			text={text} color3={primary ? theme.onAccent : theme.text} /> : undefined}
	</node>;
}

export function HandheldLibrary(props: Viewport & {
	entries: FeedEntry[];
	index: number;
	tab: FeedTab;
	emptyTitle: string;
	status: string;
	filterCount?: number;
	importOnly?: boolean;
	onSelect(this: void, index: number): void;
	onPage(this: void, delta: number): void;
	onTab(this: void, tab: FeedTab): void;
	onSettings(this: void): void;
	onIndex(this: void): void;
	onPlay(this: void): void;
	onRemix(this: void): void;
	onFilter(this: void): void;
	onEmpty(this: void): void;
	onCreate?(this: void): void;
	onManage?(this: void): void;
}) {
	const { width, height, zh, entries, index, tab } = props;
	const { compact, stacked, gap, bar, body, listHeight, listWidth, rows } = handheldLayout(width, height);
	const item = entries[index] as FeedEntry | undefined;
	const first = math.floor(index / rows) * rows;
	const step = listHeight / rows, rowHeight = math.floor(step - 8);
	const bottom = bar + gap / 2;
	const infoX = stacked ? gap : listWidth + gap * 2;
	const infoY = stacked ? bottom + listHeight + gap : bottom;
	const infoWidth = width - infoX - gap;
	const infoHeight = stacked ? body - listHeight - gap : body;
	const titleSize = compact ? 17 : 22;
	const details = math.min(math.floor(infoHeight * 0.48), compact ? 96 : 130);
	const artHeight = infoHeight - details;
	const small = width < 460;
	const installed = item?.installed && tab === "discover";
	const author = item?.author ?? "";
	const metadata = props.status !== "" ? props.status : author + (installed
		? (author !== "" ? "  ·  " : "") + (zh ? "已安装" : "Installed") : "");
	const summaryHeight = details - titleSize * 2 - (metadata !== "" ? 24 : 0);
	const emptyHeight = math.min(164, body - 8);
	const hasFilters = props.filterCount !== undefined;
	const canEdit = item && !props.importOnly && (!item.webPlayUrl || item.sourceUrl !== undefined);
	const single = entries.length <= rows;
	const keyWidth = compact ? (zh ? 65 : 78) : (zh ? 84 : 100);
	const tabWidth = small ? (zh ? 74 : 88) : zh ? 96 : 112;
	const pageWidth = small ? (single ? 0 : 68) : math.min(compact ? 112 : 142, listWidth);
	const headerY = height - bar / 2;
	const footerY = bar / 2;
	const shortcuts = [
		...(props.onManage ? [{ tag: "mobile-feed-manage", key: "L3", text: zh ? "管理" : "Manage", run: props.onManage }] : []),
		...(hasFilters && !item ? [] : hasFilters ? [{ tag: "mobile-feed-filter", key: "Y", text: (zh ? "筛选" : "Filter") +
			(props.filterCount !== undefined && props.filterCount > 0 ? " " + props.filterCount : ""), run: props.onFilter }]
			: props.onCreate ? [{ tag: "mobile-feed-create", key: "Y", text: zh ? "新建" : "New", run: props.onCreate }] : []),
		...(canEdit ? [{ tag: "mobile-feed-remix", key: "X", text: item.webPlayUrl ? (zh ? "源码" : "Source")
			: tab === "local" ? (zh ? "开发" : "Edit") : "Remix", run: props.onRemix }] : []),
	];
	const playText = !item ? (tab === "local" ? (zh ? "导入" : "Import") : hasFilters ? (zh ? "筛选" : "Filter") : (zh ? "打开" : "Open"))
		: props.importOnly ? item.installed
		? (zh ? "已下载" : "Saved") : (zh ? "下载" : "Get") : (zh ? "试玩" : "Play");
	const playWidth = keyWidth + (compact ? 4 : 14);
	const actionWidth = math.min(keyWidth + (hasFilters ? 20 : 0),
		math.floor((width - gap * 2 - playWidth - pageWidth) / math.max(1, shortcuts.length)));
	return <node tag="mobile-handheld-library">
		<Surface x={gap} y={height - bar} width={width - gap * 2} height={1} radius={0} fillColor={theme.border} />
		{(["discover", "local"] as const).map((kind, i) => {
			const active = tab === kind;
			const ink = active ? theme.brand : theme.muted;
			return <node x={gap + i * tabWidth} y={headerY - 20} width={tabWidth} height={40} anchorX={0} anchorY={0}
				touchEnabled={true} swallowTouches={true} onTapped={() => props.onTab(kind)}>
				<Surface y={10} width={26} height={20} radius={5} fillColor={active ? theme.selected : theme.button}
					borderWidth={1} borderColor={active ? theme.brand : theme.border} />
				<label x={13} y={20} fontName={font} fontSize={11} text={i === 0 ? "LB" : "RB"} color3={ink} />
				<label x={33} y={20} anchorX={0} fontName={font} fontSize={small ? 13 : 16}
					text={kind === "local" ? (zh ? "本地" : "Local") : (zh ? "发现" : "Discover")} color3={ink} />
				{active ? <Surface y={19 - bar / 2} width={tabWidth - 12} height={3} radius={1} fillColor={theme.brand} /> : undefined}
			</node>;
		})}
		{[false, true].map((settings, i) => {
			const w = small ? 58 : zh ? 100 : 122;
			return <Shortcut tag={settings ? "mobile-feed-settings" : "mobile-feed-index"} x={width - gap - w * (2 - i)}
				y={headerY} width={w} compact={compact} keyName={settings ? "SELECT" : "START"}
				text={small ? "" : settings ? (zh ? "设置" : "Settings") : (zh ? "目录" : "Index")}
				onTap={settings ? props.onSettings : props.onIndex} />;
		})}
		{item ? <node tag={`mobile-feed-card-${item.id}`}>
			{entries.slice(first, first + rows).map((entry, i) => {
				const active = first + i === index;
				const indent = listWidth < 190 ? 10 : 44;
				return <node tag={active ? "mobile-handheld-current" : undefined} x={gap} y={bottom + listHeight - (i + 0.5) * step}
					width={listWidth} height={rowHeight} anchorX={0} anchorY={0.5} touchEnabled={true} swallowTouches={true}
					onTapped={() => active ? props.onPlay() : props.onSelect(first + i)}>
					{active ? <Surface width={listWidth} height={rowHeight} radius={11} fillColor={theme.selected} /> : undefined}
					{indent > 10 ? <label x={12} y={rowHeight / 2} anchorX={0} fontName={font} fontSize={12}
						text={string.format("%02d", first + i + 1)} color3={active ? theme.brand : theme.muted} /> : undefined}
					<Line x={indent} y={rowHeight / 2} width={listWidth - indent - 27} size={compact ? 14 : 16}
						text={entry.title} color={active ? theme.brand : theme.text} />
					{active ? <GoIcon name="next" x={listWidth - 25} y={rowHeight / 2 - 8} size={16} color={theme.brand} /> : undefined}
				</node>;
			})}
			<node x={infoX} y={infoY}>
				<clip-node width={infoWidth} height={artHeight} anchorX={0} anchorY={0} y={details}
					stencil={<RoundedStencil width={infoWidth} height={artHeight} radius={12} />}>
					<Surface width={infoWidth} height={artHeight} radius={12} topColor={0xff37342d} bottomColor={theme.panelRaised} />
					{item.bannerFile ? <sprite file={item.bannerFile} x={infoWidth / 2} y={artHeight / 2} onMount={s => {
						s.scaleX = s.scaleY = math.min(infoWidth / s.width, artHeight / s.height);
					}} /> : <DoraMascot state="idle" x={infoWidth / 2} y={artHeight / 2} size={math.min(110, artHeight * 0.74)} />}
				</clip-node>
				<Line tag="mobile-feed-current-title" x={0} y={details - titleSize - 1} width={infoWidth} size={titleSize}
					text={item.title} color={theme.text} />
				{metadata !== "" ? <Line x={0} y={details - 2 * titleSize - 7} width={infoWidth} size={compact ? 12 : 14}
					text={metadata} color={theme.brand} /> : undefined}
				{summaryHeight >= 18 ? <Summary text={item.description ?? ""} width={infoWidth} height={summaryHeight} size={compact ? 13 : 15} /> : undefined}
			</node>
		</node> : <node tag="mobile-handheld-current" x={width / 2} y={height / 2} width={width - 2 * gap} height={emptyHeight}
			touchEnabled={true} swallowTouches={true} onTapped={props.onEmpty}>
			<DoraMascot state="idle" x={(width - 2 * gap) / 2} y={emptyHeight * 0.65} size={math.min(78, body * 0.42)} />
			<label x={(width - 2 * gap) / 2} y={24} fontName={font} fontSize={compact ? 14 : 17}
				text={props.emptyTitle} textWidth={width - 4 * gap} color3={theme.text} />
		</node>}
		<Surface x={gap} y={bar} width={width - gap * 2} height={1} radius={0} fillColor={theme.border} />
		{item ? <node x={gap} y={footerY}>
			{!small ? <label x={pageWidth / 2} fontName={font} fontSize={13}
				text={`${index + 1} / ${entries.length}`} color3={theme.muted} /> : undefined}
			{!single ? [-1, 1].map(delta => <node tag={delta < 0 ? "mobile-handheld-prev" : "mobile-handheld-next"}
				x={delta < 0 ? 17 : pageWidth - 17} width={34} height={38}
				touchEnabled={true} swallowTouches={true} onTapped={() => props.onPage(delta)}>
				<GoIcon name={delta < 0 ? "back" : "next"} size={16} x={9} y={11} />
			</node>) : undefined}
		</node> : undefined}
		{shortcuts.map((action, i) => <Shortcut tag={action.tag} x={width - gap - playWidth - (shortcuts.length - i) * actionWidth}
			y={footerY} width={actionWidth} compact={compact} keyName={action.key}
			text={actionWidth < 62 && action.key === "L3" ? "" : action.text} onTap={action.run} />)}
		<Shortcut tag={item ? "mobile-feed-play" : hasFilters ? "mobile-feed-filter" : "mobile-feed-empty-index"} x={width - gap - playWidth} y={footerY} width={playWidth}
			compact={compact} primary={true} keyName="A" text={playText} disabled={props.importOnly && item?.installed}
			onTap={item ? props.onPlay : props.onEmpty} />
	</node>;
}
