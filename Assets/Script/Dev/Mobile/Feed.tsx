import { Description } from "Dev/Mobile/Description";
import { startMobileLLMManager, isMobileLLMOpen, getMobileLLMSelection } from "Dev/Mobile/LLMSetup";
import { createGestureGuide } from "Dev/Mobile/GestureGuide";
import { projectDisplayName } from "Dev/Mobile/ProjectPresentation";
import { Cartridge, CartridgeSlot } from "Dev/Mobile/Cartridge";
import { goTheme } from "Dev/Mobile/Theme";
import { pressFeedback } from "Dev/Mobile/Motion";
import { Color, Label, Spawn, Scale, Angle, Opacity, Sequence } from "Dora";
import { React, reference, toNode } from "DoraX";
import { App, AxisName, Director, Ease, HttpServer, Move, Node, PlatformType, sleep, TextAlign, thread, Vec2 } from "Dora";
import { DoraMascot } from "Dev/Mobile/Mascot";
import { HandheldLibrary, LayoutDialog, handheldLayout } from "Dev/Mobile/Handheld";
import { attachGamepad, findGamepadNode, selectGamepadNode } from "Dev/Mobile/Gamepad";
import { mobileFontScale } from "Dev/Mobile/Accessibility";
import {
	filterDiscoverGames,
	nextFeedIndex,
	visibleFeedPages,
	normalizeFeedIndex,
	resolveDiscoverRefreshTab,
	resolveFeedGesture,
	resolveFeedLocation,
	type FeedAction,
	type FeedEntry as ModelFeedEntry,
	type FeedProjectSortCache,
	type FeedTab,
} from "Dev/Mobile/FeedModel";
import { createTextInput } from "Dev/Mobile/TextInput";
import { MobileButton, MobileChoiceButton, MobileNewButton, MobilePanelSurface } from "Dev/Mobile/Controls";
import { GoIcon, roundedRectVerts, RoundedStencil, SceneSurface as RoundedSurface, VerticalGradient } from "Dev/Mobile/Visual";
import { startPackagePanel } from "Dev/Mobile/PackagePanel";
import { ProjectIndex, createFilterButton, type ProjectIndexFocus } from "Dev/Mobile/ProjectIndex";
import { normalizeMobileProjectName, type MobileProjectLanguage } from "Dev/Mobile/ProjectCreate";
import type { ResourceInfo } from "Tools/ResourceDownloader/Catalog";
import * as Updater from "Tools/SelfUpdater/Service";
import { createGoUpdaterPanel } from "Tools/SelfUpdater/GoPanel";

interface FeedEntry extends ModelFeedEntry {
	resource?: ResourceInfo;
	catalogCommit?: string;
	launchError?: string;
	importOnly?: boolean;
}

interface MobileFeedOptions {
	initialHandheld?: boolean;
	onHandheldChanged?: (this: void, enabled: boolean) => void;
	initialEntry?: FeedEntry;
	initialEntries?: { local?: FeedEntry; discover?: FeedEntry };
	getLocalEntries: (this: void, dirtyProjectPath?: string) => FeedEntry[];
	takeReceivedFile?: (this: void) => string;
	getDefaultTag?: (this: void) => string | undefined;
	getDiscoverEntries: (this: void) => FeedEntry[];
	syncDiscover?: (
		this: void,
		onProgress: (this: void, message: string) => void,
		onDone: (this: void, success: boolean, message?: string) => void,
		force?: boolean,
	) => void;
	onPlay: (this: void, entry: FeedEntry) => void;
	onRemix: (
		this: void,
		entry: FeedEntry,
		createProject?: (this: void) => { success: true; entry: FeedEntry } | { success: false; error: string },
	) => void;
	onCurrentEntryChanged?: (this: void, entry: FeedEntry) => void;
	createProject?: (
		this: void,
		name: string,
		language: MobileProjectLanguage,
	) => { success: true; entry: FeedEntry } | { success: false; error: string };
	onSwitchMode?: (this: void) => void;
	onShutdown?: (this: void) => void;
	deleteProject?: (this: void, entry: FeedEntry) => boolean;
	onOpenWebIDE?: (this: void) => void;
	prepare: (this: void, entry: FeedEntry, repairIncomplete: boolean, onProgress: (this: void, progress: number, message: string, transferredBytes?: number) => void, onDone: (this: void, success: boolean, ready?: { fileName: string; workDir: string }, message?: string, repairable?: boolean) => void, isCanceled: (this: void) => boolean) => void;
	sync?: (this: void, entry: FeedEntry, force: boolean, onProgress: (this: void, progress: number, message: string, transferredBytes?: number) => void, onDone: (this: void, success: boolean, ready?: { workDir: string }, message?: string, forceable?: boolean) => void, isCanceled: (this: void) => boolean) => void;
}

const colors = goTheme;

const fontName = goTheme.font;
const createSheetHeight = 304;
const createInputHeight = 44;
const createInputTop = 140;

// Overlay controls share a render group with Sprite text. Native surfaces keep
// their opaque backgrounds above the card while following MobileButton styling.
function OverlayActionButton(props: { key?: string; tag: string; x: number; y?: number; width: number; text: string; fontSize?: number; danger?: boolean; onTapped(): void }) {
	return <node key={props.key} tag={props.tag} x={props.x} y={props.y ?? 20} width={props.width} height={48} anchorX={0} anchorY={0}
		touchEnabled={true} swallowTouches={true} onTapped={props.onTapped}>
		<draw-node renderOrder={2}><polygon-shape verts={roundedRectVerts(props.width, 48, 14)}
			fillColor={props.danger ? goTheme.danger : goTheme.button} borderWidth={goTheme.borderWidth / 2} borderColor={props.danger ? goTheme.danger : colors.border} /></draw-node>
		<label x={props.width / 2} y={24} fontName={fontName} fontSize={props.fontSize ?? 17} text={props.text} color3={props.danger ? 0xffffff : goTheme.buttonText} renderOrder={3} />
	</node>;
}

function conciseDescription(text: string, limit: number) {
	const length = utf8.len(text)[0] ?? 0;
	if (length <= limit) return text;
	const stop = utf8.offset(text, limit + 1) ?? text.length + 1;
	return string.sub(text, 1, stop - 1) + "…";
}

function formatTransferBytes(bytes: number) {
	if (bytes < 1024) return `${math.floor(bytes)} B`;
	let value = bytes;
	const units = ["KiB", "MiB", "GiB", "TiB"];
	for (const unit of units) {
		value /= 1024;
		if (value < 1024 || unit === "TiB") return `${string.format("%.1f", value)} ${unit}`;
	}
	return `${math.floor(bytes)} B`;
}

// Git progress may contain multiple lines. Keep the percent and byte count
// visible while fitting the status above the cancel button.
function fitDownloadProgress(text: string, width: number) {
	const singleLine = string.gsub(text, "[\r\n\t]+", " ")[0];
	const label = Label(fontName, 12, true)!;
	label.textWidth = -1;
	let low = 0;
	let high = utf8.len(singleLine)[0] ?? 0;
	label.text = singleLine;
	if (label.width > width) {
		while (low < high) {
			const mid = math.floor((low + high + 1) / 2);
			label.text = conciseDescription(singleLine, mid);
			if (label.width <= width) low = mid;
			else high = mid - 1;
		}
		label.text = conciseDescription(singleLine, low);
	}
	const result = label.text;
	label.cleanup();
	return result;
}

export function startMobileFeed(options: MobileFeedOptions) {
	const getLocalEntries = (dirtyProjectPath?: string) =>
		options.getLocalEntries(dirtyProjectPath).map((entry) => ({ ...entry, title: projectDisplayName(entry.workDir, entry.title) }));
	let filterTags = options.initialEntries?.discover?.filterTags ?? [];
	let draft: string[] | undefined;
	// Negative values address pages of the selected tags only (-1 is the first).
	let tagPage = 0;
	let tagFocus = "";
	let tagGamepad = false;
	let catalogEntries: FeedEntry[] = [];
	let filters: string[] = [];
	const byTag = new Map<string, FeedEntry[]>();
	const matching = (tags: string[]) => {
		// Each bucket retains feed order. Only intersect the smallest bucket.
		let candidates = catalogEntries;
		for (const tag of tags) {
			const bucket = byTag.get(tag);
			if (!bucket) return [];
			if (bucket.length <= candidates.length) candidates = bucket;
		}
		return tags.length <= 1 ? candidates : filterDiscoverGames(candidates, tags);
	};
	const getDiscoverEntries = () => {
		catalogEntries = options.getDiscoverEntries();
		byTag.clear();
		filters = [];
		for (const entry of catalogEntries) {
			for (const tag of entry.tags ?? []) {
				let bucket = byTag.get(tag);
				if (!bucket) {
					bucket = [];
					byTag.set(tag, bucket);
					filters.push(tag);
				}
				bucket.push(entry);
			}
		}
		if (draft && filters.length < 2) dismissFilters();
		if (filters.length === 0) return catalogEntries;
		const recommended = options.getDefaultTag?.() ?? "";
		const priority = ["mobile-feed", recommended, "gamepad", "touch"];
		filters = priority.filter((tag, i) => byTag.has(tag) && priority.indexOf(tag) === i)
			.concat(filters.filter(tag => priority.indexOf(tag) < 0).sort());
		filterTags = filterTags.filter(tag => byTag.has(tag));
		if (filterTags.length === 0) filterTags = [byTag.has(recommended) ? recommended : filters[0]];
		if (draft) {
			draft = draft.filter(tag => filters.indexOf(tag) >= 0);
			if (draft.length === 0) draft = filterTags.slice();
		}
		return matching(filterTags);
	};
	const onPlay = options.onPlay;
	const onRemix = options.onRemix;
	const prepare = options.prepare;
	const syncDiscover = options.syncDiscover;
	const canShare = App.platform !== PlatformType.Web;
	const canShutdown = App.platform === PlatformType.Linux || App.platform === PlatformType.Windows || App.platform === PlatformType.macOS;
	let zh = string.match(App.locale, "^zh")[0] !== undefined;
	let tab: FeedTab = "local";
	let index = 0;
	let drag = Vec2.zero;
	let dragAxis: "none" | "horizontal" | "vertical" = "none";
	let discoverError = "";
	let preparing = false;
	let transitioning: false | "browse" | "play" | "remix" = false;
	let prepareStatus = "";
	let prepareProgress = 0;
	let prepareTransferredBytes = 0;
	let prepareCanceled = false;
	let synchronizing = false;
	let syncConfirmation: FeedEntry | undefined;
	let syncFailure = "";
	let managementOpen = false;
	let deleteConfirmation: FeedEntry | undefined;
	let deleteFailed = false;
	let catalogSyncing = false;
	let catalogStatus = "";
	let catalogStatusView: ((message: string) => void) | undefined;
	let repairResourceId = "";
	let userSelectedTab = false;
	let active = true;
	let leaving = false;
	let packagePanel: Node.Type | undefined;
	let handheld = options.initialHandheld === true;
	let layoutOpen = false;
	let settingsOpen = false;
	let createOpen = false;
	let projectIndexOpen = false;
	let indexFocus: ProjectIndexFocus = {};
	let quickFilter = false;
	const indexSortCaches: Record<FeedTab, FeedProjectSortCache> = { local: {}, discover: {} };
	let createName = "";
	let createLanguage: MobileProjectLanguage = "typescript";
	let dismissedCreateComposition = false;
	let createError = "";
	let gamepadUsed = handheld;
	let returnEntry = options.initialEntry;
	const rememberedEntries: { local?: FeedEntry; discover?: FeedEntry } = {
		local: options.initialEntries?.local,
		discover: options.initialEntries?.discover,
	};
	let cardRef = reference<Node.Type>();
	let neighborPages: Node.Type[] = [];
	const showNeighbors = (visible: boolean) => {
		for (const page of neighborPages) page.visible = visible;
	};
	let mouthMask = reference<Node.Type>();
	let launchRef = reference<Node.Type>();
	let cableRef = reference<Node.Type>();
	let slotRef = reference<Node.Type>();
	let lastTouchTime = App.runningTime;
	let guideShown = false;
	let lastTapTime = -1;
	let transitionRevision = 0;
	let guidePlayed = false;
	const cancelGuide = () => {
		lastTouchTime = App.runningTime;
		guideShown = false;
		host.getChildByTag("go-gesture-guide")?.removeFromParent(true);
	};
	let indexRef = reference<Node.Type>();
	let infoRef = reference<Node.Type>();
	const headerRef = reference<Node.Type>();
	const menuRef = reference<Node.Type>();
	const swapRef = reference<Node.Type>();
	const gearRef = reference<Node.Type>();
	let dragStartX = 0,
		dragStartY = 0;
	let dragSampleTime = 0,
		dragVelocityX = 0;
	let createInputRef = reference<Node.Type>();
	let discover = getDiscoverEntries();
	let local = getLocalEntries();

	const initialLocation = returnEntry?.kind === "discover" && discover.length === 0 && catalogEntries.length > 0
		? { tab: "discover" as const, index: 0 } : resolveFeedLocation(local, discover, returnEntry);
	tab = initialLocation.tab;
	index = initialLocation.index;

	const host = Node();
	host.tag = "mobile-feed";
	host.scaleX = App.devicePixelRatio;
	host.scaleY = App.devicePixelRatio;
	host.addTo(Director.systemUI);
	// Cleanup is posted for a later frame; detachment must invalidate callbacks now.
	const isActive = () => active && !leaving && host.parent !== undefined;

	let settingsOverlay: Node.Type | undefined;
	let mountSettings: (() => void) | undefined;
	const openSettings = () => {
		if (!canBrowse()) return;
		cancelGuide();
		settingsOverlay?.removeFromParent(true);
		settingsOpen = true;
		mountSettings?.();
	};
	const closeSettings = (immediate = false) => {
		if (!settingsOpen) return;
		settingsOpen = false;
		if (gearRef.current) gearRef.current.perform(Angle(App.reducedMotion ? 0 : 0.24, gearRef.current.angle, 0, Ease.OutCubic));
		const menu = menuRef.current;
		const overlay = settingsOverlay;
		if (!menu || immediate || App.reducedMotion) {
			overlay?.removeFromParent(true);
			return;
		}
		menu.tag = "mobile-feed-settings-closing";
		menu.perform(
			Spawn(
				Opacity(0.16, menu.opacity, 0),
				Scale(0.16, menu.scaleX, 0.92, Ease.OutCubic),
				Move(0.16, menu.position, Vec2(menu.x, menu.y + 6), Ease.InQuad),
			),
		);
		thread(() => {
			sleep(0.16);
			if (overlay?.parent) overlay.removeFromParent(true);
		});
	};
	const showLayouts = () => {
		layoutOpen = true;
		render();
		selectGamepadNode(host, handheld ? "mobile-layout-handheld" : "mobile-layout-touch");
	};
	const cancelLayout = () => {
		layoutOpen = false;
		settingsOpen = true;
		render();
		selectGamepadNode(host, "mobile-feed-layout");
	};
	const chooseLayout = (next: boolean) => {
		layoutOpen = false;
		if (next !== handheld) {
			handheld = next;
			options.onHandheldChanged?.(next);
		}
		render();
		selectGamepadNode(host, handheld ? "mobile-handheld-current" : "mobile-feed-play");
	};
	const entries = () => (tab === "discover" ? discover : local);
	const current = () => entries()[normalizeFeedIndex(index, entries().length)];
	let rememberedEntryKey = "";
	const rememberCurrent = () => {
		// A valid intersection can be empty. Persist its tags without changing the last card.
		const item = current() ?? (tab === "discover" && catalogEntries.length > 0
			? { ...(rememberedEntries.discover ?? catalogEntries[0]) } : undefined);
		if (item === undefined) return;
		item.filterTags = tab === "discover" ? filterTags : undefined;
		const key = `${item.filterTags?.join(",") ?? ""}\n${item.kind}\n${item.id}\n${item.workDir ?? ""}\n${item.fileName ?? ""}`;
		if (key === rememberedEntryKey) return;
		rememberedEntryKey = key;
		rememberedEntries[item.kind] = item;
		options.onCurrentEntryChanged?.(item);
	};
	const canEditCreate = () => createOpen && isActive() && host.visible && HttpServer.wsConnectionCount === 0;
	const createInput = createTextInput({
		fontSize: math.floor(16 * mobileFontScale),
		singleLine: true,
		background: colors.background,
		getText: () => createName,
		setText: (text) => {
			createName = text;
		},
		getPlaceholder: () => (zh ? "例如：星际花园" : "For example: Star Garden"),
		isEnabled: canEditCreate,
		onReturn: () => {
			submitCreate();
			return true;
		},
	});
	const blurCreateInput = createInput.blur;
	const closeCreate = () => {
		blurCreateInput();
		createOpen = false;
		createName = "";
		createError = "";
		render();
	};
	const openCreate = () => {
		if (!options.createProject || preparing || transitioning || createOpen || syncConfirmation || managementOpen || HttpServer.wsConnectionCount > 0) return;
		projectIndexOpen = false;
		createOpen = true;
		createLanguage = "typescript";
		createName = "";
		dismissedCreateComposition = false;
		createError = "";
		render();
		createInput.deferFocus();
	};
	const dismissFilters = () => {
		draft = undefined;
		if (quickFilter) projectIndexOpen = false;
		quickFilter = false;
	};
	const openProjectIndex = (quick = false, gamepad = gamepadUsed) => {
		if (preparing || transitioning || createOpen || syncConfirmation || managementOpen || HttpServer.wsConnectionCount > 0) return;
		if (tab === "local") local = getLocalEntries();
		indexFocus = { gamepad };
		quickFilter = quick && tab === "discover" && filters.length > 1;
		draft = quickFilter ? filterTags.slice() : undefined;
		tagPage = 0;
		tagFocus = "mobile-filter-0";
		tagGamepad = gamepad;
		cancelGuide();
		projectIndexOpen = true;
		render();
	};
	const submitCreate = () => {
		if (!options.createProject || !createOpen || !isActive() || !host.visible || HttpServer.wsConnectionCount > 0) return;
		if (createInput.isComposing()) return;
		const name = normalizeMobileProjectName(createName);
		if (!name) {
			createError = zh ? "请输入不含路径分隔符的项目名称" : "Enter a project name without path separators";
			render();
			return;
		}
		const language = createLanguage;
		const draftEntry: FeedEntry = { id: "new-project", title: name, kind: "local", description: "" };
		blurCreateInput();
		createOpen = false;
		createName = "";
		render();
		onRemix(draftEntry, () => options.createProject!(draftEntry.title, language));
	};

	const openPackage = (mode: "add" | "share" | "receive", path?: string, pickOnOpen = false) => {
		if (
			!isActive() ||
			!host.visible ||
			packagePanel ||
			isMobileLLMOpen() ||
			updatePanel ||
			preparing ||
			transitioning ||
			createOpen ||
			HttpServer.wsConnectionCount > 0
		)
			return;
		projectIndexOpen = false;
		settingsOpen = false;
		render();
		packagePanel = startPackagePanel({
			mode,
			path,
			pickOnOpen,
			entry: current(),
			onNew: openCreate,
			onClosed: () => {
				packagePanel = undefined;
			},
			onImported: (entry, play) => {
				if (!isActive()) return;
				local = getLocalEntries(entry.workDir);
				const imported = local.find((item) => item.workDir === entry.workDir) ?? entry;
				returnEntry = imported;
				const location = resolveFeedLocation(local, discover, imported);
				tab = "local";
				index = location.index;
				render();
				if (play) onPlay(imported);
			},
		});
	};
	let updatePanel: Node.Type | undefined;
	let updateAvailable = Updater.getState().available;
	const openUpdate = () => {
		if (updatePanel || preparing || createOpen || packagePanel || transitioning || syncConfirmation || managementOpen) return;
		if (!Updater.getState().available) Updater.checkForUpdates();
		updatePanel = createGoUpdaterPanel(() => { updatePanel = undefined; });
		updatePanel.addTo(Director.systemUI);
	};
	let receiveElapsed = 0;
	host.schedule((dt) => {
		receiveElapsed += dt;
		if (receiveElapsed < 0.5) return false;
		receiveElapsed = 0;
		const available = Updater.getState().available;
		if (available !== updateAvailable && !createOpen && !preparing && !transitioning) {
			updateAvailable = available;
			render();
		}
		if (
			!updatePanel &&
			!isMobileLLMOpen() &&
			!managementOpen &&
			!syncConfirmation &&
			isActive() &&
			host.visible &&
			!packagePanel &&
			!createOpen &&
			!layoutOpen &&
			!projectIndexOpen &&
			!preparing &&
			!transitioning &&
			HttpServer.wsConnectionCount === 0
		) {
			if (
				!settingsOpen &&
				!handheld &&
				!gamepadUsed &&
				entries().length > 0 &&
				!guideShown &&
				!App.reducedMotion &&
				App.runningTime - lastTouchTime > (guidePlayed ? 30 : 2.5)
			) {
				const guide = createGestureGuide(zh);
				guide.order = 500;
				guide.position = Vec2(0, App.safeArea.height * 0.08);
				host.addChild(guide);
				guideShown = true;
				guidePlayed = true;
			}
			const path = options.takeReceivedFile ? options.takeReceivedFile() : App.takeReceivedFile();
			if (path !== "") openPackage("receive", path);
		}
		return false;
	});

	const setTab = (next: FeedTab) => {
		if (!isActive() || !host.visible || HttpServer.wsConnectionCount > 0 || preparing || transitioning || syncConfirmation || managementOpen) return;
		userSelectedTab = true;
		returnEntry = undefined;
		if (tab === next) return;
		if (createOpen) {
			blurCreateInput();
			createOpen = false;
			createName = "";
			createError = "";
		}
		prepareStatus = "";
		const direction = next === "discover" ? 1 : -1;
		const outgoing = handheld || App.reducedMotion ? undefined : cardRef.current;
		outgoing?.removeFromParent(false);
		tab = next;
		const target = rememberedEntries[next];
		const location = target === undefined ? undefined : resolveFeedLocation(local, discover, target);
		index = location?.tab === next ? location.index : 0;
		render();
		if (!handheld && !App.reducedMotion) {
			const incoming = launchRef.current;
			if (incoming)
				incoming.perform(
					Spawn(
						Opacity(0.24, 0, 1),
						Move(0.43, Vec2(incoming.x + direction * 52, incoming.y), incoming.position, Ease.OutBack),
						Scale(0.43, 0.93, 1, Ease.OutBack),
						Angle(0.43, direction * 1.5, 0, Ease.OutCubic),
					),
				);
			infoRef.current?.perform(Spawn(Opacity(0.31, 0, 1), Move(0.31, Vec2(0, -16), Vec2.zero, Ease.OutCubic)));
			swapRef.current?.perform(Angle(0.43, -180, 0, Ease.OutCubic));
			if (outgoing) {
				const ghost = Node();
				ghost.position = Vec2(-App.visualSize.width / 2, -App.visualSize.height / 2);
				const disable = (node: Node.Type) => {
					node.touchEnabled = false;
					node.eachChild((child) => {
						disable(child);
						return false;
					});
				};
				disable(outgoing);
				ghost.addChild(outgoing);
				host.addChild(ghost);
				outgoing.perform(Spawn(Opacity(0.19, outgoing.opacity, 0), Move(0.19, outgoing.position, Vec2(-direction * 48, 0), Ease.OutCubic)));
				thread(() => {
					sleep(0.2);
					if (ghost.parent) ghost.removeFromParent(true);
				});
			}
		}
	};
	const activate = (action: "play" | "remix", item: FeedEntry | undefined) => {
		if (!isActive() || !host.visible || HttpServer.wsConnectionCount > 0 || item === undefined || preparing || transitioning || syncConfirmation || managementOpen || updatePanel) return;
		if (item.importOnly && (action !== "play" || item.installed)) return;
		if (item.webPlayUrl) {
			render();
			const url = action === "play" ? item.webPlayUrl : item.sourceUrl;
			if (url) App.openURL(url);
			return;
		}
		item.launchError = undefined;
		const done = () => {
			if (item.importOnly) { render(); return; }
			returnEntry = item;
			return action === "play" ? onPlay(item) : onRemix(item);
		};
		if (item.kind === "local" || item.installed) {
			done();
			return;
		}
		preparing = true;
		prepareProgress = 0;
		prepareTransferredBytes = 0;
		prepareCanceled = false;
		prepareStatus = zh ? "准备安装…" : "Preparing install…";
		render();
		const repairIncomplete = repairResourceId === item.id;
		repairResourceId = "";
		prepare(item, repairIncomplete, (progress, message, transferredBytes) => {
			if (!isActive()) return;
			prepareProgress = math.max(0, math.min(1, progress));
			if (transferredBytes !== undefined) prepareTransferredBytes = math.max(prepareTransferredBytes, transferredBytes);
			prepareStatus = message;
			render();
		}, (success, ready, message, repairable) => {
			if (!isActive()) return;
			preparing = false;
			if (!success || !ready) {
				repairResourceId = repairable ? item.id : "";
				prepareStatus = message ?? (zh ? "安装失败，点击按钮重试" : "Install failed; tap to retry");
				render();
				return;
			}
			item.fileName = ready.fileName;
			item.workDir = ready.workDir;
			item.installed = true;
			prepareStatus = "";
			if (HttpServer.wsConnectionCount === 0 && host.visible) done();
			else render();
		}, () => prepareCanceled || !isActive());
	};
	const cancelPrepare = () => {
		if (!preparing || prepareCanceled) return;
		prepareCanceled = true;
		prepareStatus = zh ? "正在中断下载…" : "Canceling download…";
		render();
	};
	const closeManagement = () => {
		managementOpen = false;
		deleteConfirmation = undefined;
		deleteFailed = false;
		render();
	};
	const cancelDelete = () => {
		deleteConfirmation = undefined;
		deleteFailed = false;
		render();
	};
	const confirmDelete = () => {
		const target = deleteConfirmation;
		if (!target || !managementOpen || !isActive() || !host.visible || HttpServer.wsConnectionCount > 0) return;
		if (!options.deleteProject?.(target)) {
			deleteFailed = true;
			render();
			return;
		}
		deleteConfirmation = undefined;
		deleteFailed = false;
		managementOpen = false;
		returnEntry = undefined;
		rememberedEntries.local = undefined;
		rememberedEntryKey = "";
		local = getLocalEntries();
		discover = getDiscoverEntries();
		index = math.min(index, math.max(0, local.length - 1));
		render();
	};
	const openManagement = () => {
		const item = current();
		if (!isActive() || !host.visible || HttpServer.wsConnectionCount > 0 || item === undefined || item.kind !== "local"
			|| preparing || transitioning || createOpen || packagePanel || syncConfirmation) return;
		managementOpen = !managementOpen;
		render();
	};
	const dismissSyncConfirmation = () => { syncConfirmation = undefined; render(); };
	const synchronize = (item: FeedEntry, force: boolean) => {
		if (!options.sync || !item.resource || item.kind !== "local" || preparing || !isActive()
			|| !host.visible || HttpServer.wsConnectionCount > 0) return;
		syncConfirmation = undefined;
		managementOpen = false;
		preparing = true;
		synchronizing = true;
		prepareProgress = 0;
		prepareTransferredBytes = 0;
		prepareCanceled = false;
		prepareStatus = zh ? "正在同步…" : "Synchronizing…";
		render();
		options.sync(item, force, (progress, message, transferredBytes) => {
			if (!isActive()) return;
			prepareProgress = math.max(0, math.min(1, progress));
			prepareTransferredBytes = transferredBytes ?? prepareTransferredBytes;
			prepareStatus = message;
			render();
		}, (success, ready, message, forceable) => {
			if (!isActive()) return;
			preparing = false;
			synchronizing = false;
			if (success && ready) {
				local = getLocalEntries(ready.workDir);
				discover = getDiscoverEntries();
				const sameEntry = local.findIndex(entry => entry.fileName === item.fileName);
				const sameResource = local.findIndex(entry => entry.resource?.id === item.resource?.id);
				index = normalizeFeedIndex(sameEntry >= 0 ? sameEntry : sameResource >= 0 ? sameResource : index, local.length);
				prepareStatus = message ?? (zh ? "同步完成" : "Synchronized");
			} else {
				prepareStatus = message ?? (zh ? "同步失败" : "Synchronization failed");
				if (!force && forceable && !prepareCanceled) {
					syncFailure = prepareStatus;
					syncConfirmation = item;
				}
			}
			render();
		}, () => prepareCanceled || !isActive());
	};

	const canBrowse = () => !preparing && !createOpen && !syncConfirmation && !managementOpen
		&& !projectIndexOpen && !settingsOpen && !layoutOpen && !transitioning;
	const selectGame = (next: number) => {
		if (!isActive() || !host.visible || HttpServer.wsConnectionCount > 0 || !canBrowse()) return;
		const target = normalizeFeedIndex(next, entries().length);
		if (index === target) return;
		returnEntry = undefined;
		index = target;
		prepareStatus = "";
		render();
	};
	const changePage = (delta: number) => {
		const { rows } = handheldLayout(App.safeArea.width, App.safeArea.height);
		const page = math.floor(index / rows) + delta;
		if (page >= 0 && page * rows < entries().length) selectGame(page * rows + index % rows);
	};
	const commit = (action: FeedAction) => {
		if (!isActive() || !host.visible || HttpServer.wsConnectionCount > 0 || preparing || transitioning || syncConfirmation || managementOpen || updatePanel) return;
		if (action === "play" || action === "remix") {
			const card = cardRef.current;
			if (card) card.position = Vec2.zero;
		}
		switch (action) {
			case "previous":
			case "next": {
				returnEntry = undefined;
				const target = nextFeedIndex(index + (action === "next" ? 1 : -1), entries().length, tab);
				if (target === index) {
					const card = cardRef.current;
					if (card) card.position = Vec2.zero;
					showNeighbors(false);
					return;
				}
				const revision = ++transitionRevision;
				const duration = App.reducedMotion ? 0 : 0.32;
				const finish = () => {
					if (!isActive() || revision !== transitionRevision || !host.visible) return;
					index = target;
					transitioning = false;
					App.vibrate(0.012);
					render();
				};
				const card = cardRef.current;
				if (duration > 0 && card) {
					transitioning = "browse";
					showNeighbors(true);
					card.perform(Move(duration, card.position, Vec2(0, (action === "next" ? 1 : -1) * App.safeArea.height), Ease.OutCubic));
					thread(() => {
						sleep(duration);
						finish();
					});
				} else finish();
				return;
			}
			case "play": {
				const item = current();
				const cartridge = launchRef.current,
					slot = slotRef.current;
				if (!cartridge || App.reducedMotion || item?.webPlayUrl || item?.importOnly) {
					activate("play", item);
					return;
				}
				transitioning = "play";
				const revision = ++transitionRevision;
				for (const ref of [infoRef, headerRef, indexRef]) {
					const node = ref.current;
					if (node) node.perform(Opacity(0.16, node.opacity, 0));
				}
				const slotX = App.safeArea.left - 30;
				const mouthX = slotX + 143.5;
				const fit = math.min(1, 216 / cartridge.height);
				const halfWidth = cartridge.width * fit / 2;
				const aligned = Vec2(mouthX + halfWidth, cartridge.y);
				const seated = Vec2(mouthX + 18 - halfWidth, cartridge.y);
				if (slot) {
					slot.stopAllActions();
					slot.perform(Spawn(Opacity(0.22, slot.opacity, 1), Move(0.22, slot.position, Vec2(slotX, cartridge.y - 140), Ease.OutCubic)));
				}
				if (mouthMask.current) {
					mouthMask.current.perform(Move(0.22, mouthMask.current.position, Vec2(mouthX, 0), Ease.OutCubic));
				}
				cartridge.stopAllActions();
				cartridge.perform(Sequence(
					Spawn(
						Move(0.28, cartridge.position, aligned, Ease.OutCubic),
						Scale(0.28, cartridge.scaleX, fit, Ease.OutCubic),
						Angle(0.28, cartridge.angle, 0, Ease.OutCubic),
					),
					Move(0.28, aligned, seated, Ease.InOutCubic),
				));
				thread(() => {
					sleep(0.74);
					if (!isActive() || revision !== transitionRevision || !host.visible) return;
					transitioning = false;
					activate("play", item);
				});
				return;
			}
			case "remix":
				activate("remix", current());
				return;
			default:
				return;
		}
	};

	const openAgentConfig = () => {
		settingsOpen = false;
		render();
		startMobileLLMManager({
			coveredNode: host,
			selectedId: getMobileLLMSelection(),
			onSelected: () => {},
			onClose: () => {
				if (isActive()) render();
			},
		});
	};
	const switchMode = () => {
		if (!isActive() || !host.visible || HttpServer.wsConnectionCount > 0 || preparing || createOpen || packagePanel || transitioning || syncConfirmation || managementOpen || updatePanel || !options.onSwitchMode) return;
		leaving = true;
		options.onSwitchMode();
	};
	host.slot("SwitchUIMode", switchMode);
	const render = (forResize = false) => {
		if (!isActive()) return;
		// Resizing replaces the animated nodes, but the accepted launch still owns input until handoff.
		if (!forResize || transitioning !== "play" && transitioning !== "remix") {
			transitionRevision++;
			transitioning = false;
		}
		catalogStatusView = undefined;
		settingsOverlay = undefined;
		cardRef = reference<Node.Type>();
		neighborPages = [];
		mouthMask = reference<Node.Type>();
		launchRef = reference<Node.Type>();
		cableRef = reference<Node.Type>();
		slotRef = reference<Node.Type>();
		infoRef = reference<Node.Type>();
		indexRef = reference<Node.Type>();
		// Catalog updates must not replace an active IME target or discard its preedit.
		const safeContentWidth = App.safeArea.width - 40;
		const shortLandscapeInputWidth = safeContentWidth - 12 - math.min(300, math.floor(safeContentWidth * 0.42));
		const expectedInputWidth = App.safeArea.width >= 760 && App.safeArea.height < 500 ? shortLandscapeInputWidth : safeContentWidth;
		const keptInput = createOpen && createInputRef.current?.width === expectedInputWidth ? createInputRef.current : undefined;
		const restoreFocus = createInput.isFocused();
		keptInput?.removeFromParent(false);
		if (!keptInput) {
			createInput.unmount();
			createInputRef = reference<Node.Type>();
		}
		const createPanelRef = reference<Node.Type>();
		host.removeAllChildren();
		host.scaleX = App.devicePixelRatio;
		host.scaleY = App.devicePixelRatio;
		const { width, height } = App.visualSize;
		const safe = App.safeArea;
		const left = safe.left;
		const bottom = safe.bottom;
		const usableWidth = safe.width;
		const showFilter = tab === "discover" && filters.length > 1;
		const compactFilter = usableWidth < (zh ? 410 : 446);
		const compactCreate = showFilter && usableWidth < (zh ? 348 : 390);
		const usableHeight = safe.height;
		const wide = usableWidth >= 760;
		const compact = !wide && usableHeight < 700;
		const shortLandscape = wide && usableHeight < 500;

		const data = entries();
		index = normalizeFeedIndex(index, data.length);
		const item = current();
		const discoverEmptyTitle = catalogSyncing ? (zh ? "正在获取作品…" : "Loading games…")
			: discoverError !== "" ? (zh ? "作品目录加载失败" : "Could not load games")
			: catalogEntries.length > 0 ? (zh ? "没有匹配的作品，请调整筛选" : "No matches. Change filters.")
			: (zh ? "暂无移动作品" : "No mobile games yet");
		rememberCurrent();
		const horizontal = usableWidth > usableHeight && usableHeight < 600;
		const infoWidth = horizontal ? usableWidth * 0.48 - 32 : math.min(usableWidth - 52, 520);
		const infoHeight = 132;
		const bottomSpace = horizontal ? 28 : math.max(48, math.min(80, usableHeight * 0.09));
		const actionsY = bottom + bottomSpace;
		const infoX = horizontal ? left + usableWidth * 0.52 : left + (usableWidth - infoWidth) / 2;
		const infoTop = horizontal ? bottom + usableHeight / 2 + 38 : actionsY + infoHeight - 24;
		const descriptionY = infoTop - 24;
		// Landscape has a separate column for the description and actions.
		// Center the cartridge and its index together below the fixed header.
		const headerHeight = 76;
		const indexSpace = 26;
		const availableHeight = horizontal
			? math.max(1, usableHeight - headerHeight - indexSpace)
			: bottom + usableHeight - 66 - (infoTop + 24);
		const coverScale = horizontal
			? math.min(1.278, math.max(1, usableWidth * 0.48 - 48) / 236, math.max(1, availableHeight - 24) / 308)
			: math.max(0.4, math.min(1.278, (usableWidth - 52) * 0.9 / 236, ((availableHeight - 48) * 0.9) / 308));
		const coverWidth = 236 * coverScale,
			coverHeight = 308 * coverScale;
		const coverX = horizontal ? left + (usableWidth * 0.48 - coverWidth) / 2 : left + (usableWidth - coverWidth) / 2;
		const coverY = (horizontal ? bottom + indexSpace : infoTop + 24) + (availableHeight - coverHeight) / 2;
		let restCoverY = coverY + coverHeight / 2;
		const gestureHintY = bottom + 18;

		const canSync = item?.kind === "local" && item.resource !== undefined && options.sync !== undefined;
		const canDelete = item?.kind === "local" && !!item.workDir && !!item.fileName && options.deleteProject !== undefined;
		const canManage = item?.kind === "local" && (canShare || canSync || canDelete);
		const actionHeight = 44;
		const actionFontSize = math.floor(15 * mobileFontScale);
		const actionGap = 6;
		const actionWidth = math.min(106, math.floor((infoWidth - actionGap * (canManage ? 2 : 1)) / (canManage ? 3 : 2)));
		const pages = visibleFeedPages(index, data.length, tab);
		const headerRenderOrder = 1000;
		const settingsActions: {tag: string; icon: Parameters<typeof GoIcon>[0]["name"]; text: string; run: (this: void) => void}[] = [
			{ tag: "mobile-feed-layout", icon: "swap", text: zh ? "界面布局" : "Go layout", run: showLayouts },
			...(handheld && canManage ? [{ tag: "mobile-feed-manage", icon: "more" as const, text: zh ? "管理作品" : "Manage game", run: openManagement }] : []),
			{ tag: "mobile-agent-config", icon: "settings" as const, text: zh ? "Agent 配置" : "Agent settings", run: openAgentConfig },
			...(options.onOpenWebIDE ? [{ tag: "mobile-web-ide", icon: "code" as const, text: "Web IDE", run: options.onOpenWebIDE }] : []),
			{ tag: "mobile-feed-index-menu", icon: "files" as const, text: zh ? "作品目录" : "Game index", run: () => openProjectIndex() },
			{ tag: "mobile-feed-import", icon: "plus" as const, text: zh ? "导入作品包" : "Import package", run: () => openPackage("add", undefined, true) },
			{ tag: "mobile-engine-update", icon: "up" as const, text: updateAvailable ? (zh ? "引擎更新" : "Engine update") : (zh ? "检查更新" : "Check for updates"), run: openUpdate },
			...(options.onSwitchMode ? [{ tag: "mobile-ui-mode-switch", icon: "exit" as const, text: zh ? "退出 Go 模式" : "Exit Go mode", run: switchMode }] : []),
		];
		const onShutdown = options.onShutdown;
		if (canShutdown && onShutdown) settingsActions.push({
			tag: "mobile-engine-shutdown", icon: "close", text: zh ? "关闭引擎" : "Quit engine", run: () => {
				if (isActive() && host.visible && HttpServer.wsConnectionCount === 0) onShutdown();
			},
		});
		const settingsTop = handheld && usableHeight < 380 ? 44 : 64;
		const settingsRowHeight = math.max(20, math.min(48, math.floor((usableHeight - settingsTop - 18) / settingsActions.length)));
		const settingsHeight = 12 + settingsActions.length * settingsRowHeight;


		const feedInputBlocked = () => isMobileLLMOpen() || updatePanel !== undefined || packagePanel !== undefined || !canBrowse();

		const scene = toNode(
			<node
				tag="mobile-feed-scene"
				x={-width / 2}
				y={-height / 2}
				width={width}
				height={height}
				anchorX={0}
				anchorY={0}
				touchEnabled={true}
				onTapBegan={() => {
					if (handheld || feedInputBlocked()) return;
					cancelGuide();
					drag = Vec2.zero;
					dragAxis = "none";
					dragSampleTime = App.runningTime;
					dragVelocityX = 0;
					cardRef.current?.stopAllActions();
					launchRef.current?.stopAllActions();
					slotRef.current?.stopAllActions();
					cableRef.current?.stopAllActions();
					dragStartX = (launchRef.current?.x ?? coverX + coverWidth / 2) - coverX - coverWidth / 2;
					dragStartY = cardRef.current?.y ?? 0;
					if (indexRef.current) indexRef.current.opacity = 1;
				}}
				onTapMoved={(touch) => {
					if (handheld || feedInputBlocked()) return;
					drag = drag.add(touch.delta);
					const elapsed = App.runningTime - dragSampleTime;
					if (elapsed > 0) dragVelocityX = touch.delta.x / (elapsed * 1000);
					dragSampleTime = App.runningTime;
					if (dragAxis === "none" && math.max(math.abs(drag.x), math.abs(drag.y)) >= 12) {
						dragAxis = math.abs(drag.x) > math.abs(drag.y) * 1.2 ? "horizontal" : "vertical";
						if (dragAxis === "vertical") showNeighbors(true);
						if (dragAxis === "horizontal" && infoRef.current) infoRef.current.perform(Opacity(0.16, infoRef.current.opacity, 0.45));
					}
					if (!preparing && !transitioning && cardRef.current) {
						const offset = dragAxis === "vertical" ? Vec2(0, drag.y + dragStartY) : Vec2.zero;
						if (dragAxis === "horizontal" && slotRef.current) {
							const distance = drag.x + dragStartX / 0.3;
							const progress = math.max(0, math.min(1, -distance / 115));
							slotRef.current.opacity = math.min(1, progress * 2);
							slotRef.current.x = left - 220 + progress * 190;
							if (launchRef.current) {
								launchRef.current.x = coverX + coverWidth / 2 + (distance <= 0 ? -math.min(-distance * 0.3, 42) : math.min(distance * 0.3, 42, math.max(0, width - 70 - coverX - coverWidth)));
								launchRef.current.angle = App.reducedMotion ? 0 : progress * 2;
								launchRef.current.scaleX = launchRef.current.scaleY = App.reducedMotion ? 1 : 1 - progress * 0.075;
								slotRef.current.y = launchRef.current.y - 140;
								const cable = cableRef.current;
								if (cable) {
									const reach = math.max(0, math.min(1, distance / 115));
									const edge = launchRef.current.x + launchRef.current.width / 2;
									cable.opacity = reach;
									cable.position = Vec2(edge + 8 + (width - edge) * (1 - reach), launchRef.current.y);
								}
							}
						}
						cardRef.current.position = offset;
					}
				}}
				onTapEnded={() => {
					if (handheld || feedInputBlocked()) return;
					const isTap = math.abs(drag.x) < 12 && math.abs(drag.y) < 12;
					if (isTap && App.runningTime - lastTapTime < 0.3) {
						lastTapTime = -1;
						commit("remix");
						return;
					}
					lastTapTime = isTap ? App.runningTime : -1;
					const action = resolveFeedGesture(
						dragAxis === "horizontal" ? drag.x : 0,
						dragAxis === "vertical" ? drag.y : 0,
						usableWidth,
						usableHeight,
						false,
						App.runningTime - dragSampleTime < 0.08 ? dragVelocityX : 0,
					);
					drag = Vec2.zero;
					dragAxis = "none";
					if (indexRef.current) indexRef.current.opacity = 1;
					if (action === "remix") {
						const cable = cableRef.current, card = launchRef.current, item = current();
						if (cable && card && item && !item.webPlayUrl && !App.reducedMotion) {
							transitioning = "remix";
							const revision = ++transitionRevision;
							const socket = Vec2(card.x + card.width / 2 - 4, card.y);
							cable.perform(Spawn(Move(0.24, cable.position, socket, Ease.OutCubic), Opacity(0.12, cable.opacity, 1)));
							thread(() => {
								sleep(0.24);
								if (!isActive() || !host.visible || transitionRevision !== revision) return;
								App.vibrate(0.012);
								sleep(0.12);
								if (!isActive() || !host.visible || transitionRevision !== revision) return;
								transitioning = false;
								render();
								activate("remix", item);
							});
							return;
						}
					}
					if (action !== "play") {
						const duration = App.reducedMotion ? 0 : 0.23;
						const slot = slotRef.current,
							launch = launchRef.current,
							info = infoRef.current;
						const cable = cableRef.current;
						if (cable) cable.perform(Spawn(Opacity(duration, cable.opacity, 0), Move(duration, cable.position, Vec2(width + 8, cable.y), Ease.OutCubic)));
						if (slot)
							slot.perform(
								Spawn(Opacity(duration, slot.opacity, 0), Move(duration, slot.position, Vec2(left - 220, slot.y), Ease.OutCubic)),
							);
						if (launch)
							launch.perform(
								Spawn(
									Move(duration, launch.position, Vec2(coverX + coverWidth / 2, restCoverY), Ease.OutCubic),
									Angle(duration, launch.angle, 0, Ease.OutCubic),
									Scale(duration, launch.scaleX, 1, Ease.OutCubic),
								),
							);
						if (info) info.perform(Opacity(duration, info.opacity, 1));
					}
					if (action === "none" && cardRef.current) {
						const card = cardRef.current;
						showNeighbors(false);
						if (card.y !== 0) card.perform(Move(App.reducedMotion ? 0 : 0.16, card.position, Vec2.zero, Ease.OutQuad));
					}
					commit(action);
				}}
				onMouseWheel={(delta) => {
					if (feedInputBlocked()) return;
					cancelGuide();
					if (handheld) { selectGame(index + (delta.y > 0 ? -1 : 1)); return; }
					commit(delta.y > 0 ? "previous" : "next");
				}}
			>
				<VerticalGradient width={width} height={height} topColor={goTheme.backgroundTop} bottomColor={goTheme.background} />
				{!handheld ? <>
				<node order={1} tag="mobile-feed-slot" ref={slotRef} x={left - 220} y={coverY + (coverHeight - 280) / 2} opacity={0}>
					<CartridgeSlot x={0} y={0} />
				</node>
				<node tag="mobile-feed-remix-cable" ref={cableRef} x={width + 8} y={coverY + coverHeight / 2} opacity={0} order={3}>
					<RoundedSurface x={0} y={-32} width={16} height={64} radius={3} fillColor={0xff263c37} borderWidth={goTheme.borderWidth} borderColor={0xff759484} />
					<draw-node onMount={board => {
						for (let pin = 0; pin < 8; pin++) {
							const lane = pin - 3.5;
							const y = lane * 7;
							const endY = lane * 14;
							const bend = 18 + (3.5 - math.abs(lane)) * 4;
							const copper = Color(pin % 3 === 0 ? goTheme.brand : 0xff8bd5b0);
							board.drawPolyline([Vec2(10, y), Vec2(bend, y), Vec2(bend + math.abs(endY - y), endY), Vec2(width + 8, endY)], 1.15, copper, false);
							board.drawSegment(Vec2(-2, y), Vec2(8, y), 1.9, Color(goTheme.brand));
							const via = Vec2(bend + math.abs(endY - y), endY);
							board.drawDot(via, 2.6, copper);
							board.drawDot(via, 1.1, Color(goTheme.panel));
						}
					}} />
				</node>
				</> : undefined}
				<node visible={!projectIndexOpen || quickFilter} order={2}>
					{handheld ? <>
						<node x={left} y={bottom}>
							<HandheldLibrary width={usableWidth} height={usableHeight} zh={zh}
								entries={data} index={index} tab={tab}
								emptyTitle={tab === "discover" ? discoverEmptyTitle : (zh ? "没有可运行的本地作品" : "No runnable local games")}
								status={item?.launchError ?? prepareStatus} importOnly={item?.importOnly}
								filterCount={showFilter ? filterTags.filter(tag => tag !== "mobile-feed").length : undefined}
								onSelect={selectGame} onPage={changePage} onTab={setTab}
								onIndex={() => openProjectIndex()} onSettings={openSettings}
								onPlay={() => commit("play")} onRemix={() => commit("remix")}
								onFilter={() => openProjectIndex(true)} onCreate={options.createProject ? openCreate : undefined}
								onManage={canManage ? openManagement : undefined}
								onEmpty={() => {
									if (tab === "local") openPackage("add", undefined, true);
									else if (showFilter) openProjectIndex(true);
									else if (discoverError !== "") refreshDiscover(true);
									else openProjectIndex();
								}} />
						</node>
						<node tag="mobile-feed-header" ref={headerRef} order={headerRenderOrder} />
					</> : <>
					<node
						order={100}
						width={width}
						height={height}
						anchorX={0}
						anchorY={0}
						touchEnabled={true}
						swallowTouches={false}
						onTapFilter={(touch) => {
							touch.enabled = false;
							cancelGuide();
						}}
					/>
					{createOpen ? undefined : item !== undefined ? (
						<clip-node
							width={width}
							height={height}
							anchorX={0}
							anchorY={0}
						stencil={<RoundedStencil width={width} height={bottom + usableHeight - headerHeight} radius={0} />}
						>
							<node tag={`mobile-feed-card-${item.id}`} ref={cardRef} key={`${tab}-${item.id}`}>
								{pages.map((page) => {
									const entry = data[page.index],
										activePage = page.offset === 0;
									if (!activePage) return (
										<node y={-page.offset * usableHeight} visible={false} onMount={node => { neighborPages.push(node); }}>
											<Cartridge entry={entry} x={coverX} y={coverY} width={coverWidth} height={coverHeight} />
										</node>
									);
									const displayTitle = projectDisplayName(entry.workDir, entry.title);
									const authorRef = reference<Node.Type>();
									return (
										<node>
											<clip-node stencil={<node ref={activePage ? mouthMask : undefined}><RoundedStencil width={width} height={height} radius={0} /></node>}>
												<node
													tag={activePage ? "mobile-feed-cartridge" : undefined}
													ref={activePage ? launchRef : undefined}
													x={coverX + coverWidth / 2}
													y={coverY + coverHeight / 2}
													width={coverWidth}
													height={coverHeight}
													anchorX={0.5}
													anchorY={0.5}
												>
													<Cartridge entry={entry} x={0} y={0} width={coverWidth} height={coverHeight} />
												</node>
											</clip-node>
											{data.length > 0 ? (
												<node
													tag={activePage ? "mobile-feed-index" : undefined}
													ref={activePage ? indexRef : undefined}
													x={coverX + coverWidth / 2 - 40}
													y={horizontal ? coverY - indexSpace : infoTop + 28}
													width={80}
													height={24}
													anchorX={0}
													anchorY={0}
													touchEnabled={activePage}
													swallowTouches={true}
													onMount={pressFeedback}
													onTapped={() => openProjectIndex()}
												>
													<label
														x={40}
														y={12}
														fontName={fontName}
														fontSize={10}
														text={`${page.index + 1 < 10 ? "0" : ""}${page.index + 1}  /  ${data.length < 10 ? "0" : ""}${data.length}`}
														color3={goTheme.muted}
													/>
												</node>
											) : undefined}
											<node ref={activePage ? infoRef : undefined}>
												<label
													tag={activePage ? "mobile-feed-current-title" : undefined}
													x={infoX}
													y={infoTop}
													anchorX={0}
													fontName={goTheme.headingFont}
													fontSize={math.floor((compact ? 22 : 25) * mobileFontScale)}
													text={conciseDescription(displayTitle, math.floor(infoWidth / 24))}
													textWidth={-1}
													color3={goTheme.text}
													alignment={TextAlign.Left}
												/>
												<Description
													text={entry.description ?? ""}
													x={infoX}
													y={descriptionY}
													width={infoWidth}
													active={activePage}
													onExpand={(expanded, extraHeight) => {
														if (!activePage) return;
														const offset = expanded ? extraHeight : 0,
															duration = App.reducedMotion ? 0 : 0.26;
														const info = infoRef.current,
															author = authorRef.current,
															count = indexRef.current,
															cart = launchRef.current;
														if (info) info.perform(Move(duration, info.position, Vec2(0, offset), Ease.OutCubic));
														if (author)
															author.perform(
																Move(
																	duration,
																	author.position,
																	Vec2(infoX, (horizontal ? infoTop - 110 : actionsY) - offset),
																	Ease.OutCubic,
																),
															);
														if (!horizontal) {
															restCoverY = coverY + coverHeight / 2 + offset;
															if (cart) cart.perform(Move(duration, cart.position, Vec2(cart.x, restCoverY), Ease.OutCubic));
															if (count) count.perform(Move(duration, count.position, Vec2(count.x, infoTop + 28 + offset), Ease.OutCubic));
														}
													}}
												/>
												<node ref={authorRef} x={infoX} y={horizontal ? infoTop - 110 : actionsY}>
													{!canManage && infoWidth - actionWidth * 2 >= 62 && (entry.kind === "local" || entry.author !== undefined) ? (
														<node>
															<draw-node x={13} y={22}>
																<dot-shape radius={13} color={entry.kind === "local" ? 0xff42a79e : 0xffdfaa70} />
															</draw-node>
															<label x={13} y={22} fontName={fontName} fontSize={13}
																text={entry.kind === "local" ? (zh ? "我" : "Me") : "D"} color3={0xffffff} />
															<label x={36} y={22} anchorX={0} fontName={fontName} fontSize={14}
																text={conciseDescription(entry.author ?? (entry.kind === "local" ? (zh ? "我" : "Me") : ""), math.floor((infoWidth - actionWidth * 2 - 48) / 10))}
																color3={goTheme.text} alignment={TextAlign.Left} />
														</node>
													) : undefined}
													{activePage && canManage ? (
														<MobileButton tag="mobile-feed-manage" x={infoWidth - 3 * actionWidth - 2 * actionGap} y={0}
															width={actionWidth} height={actionHeight} fontSize={actionFontSize} text={zh ? "管理" : "Manage"}
															disabled={preparing || transitioning !== false} onTapped={openManagement} />
													) : undefined}
													{!entry.importOnly && (!entry.webPlayUrl || entry.sourceUrl) ? (
														<MobileButton
															tag={activePage ? "mobile-feed-remix" : undefined}
															x={infoWidth - 2 * actionWidth - actionGap}
															y={0}
															width={actionWidth}
															height={actionHeight}
															fontSize={actionFontSize}
															text={entry.webPlayUrl ? (zh ? "源码" : "Source") : entry.kind === "local" ? (zh ? "开发" : "Edit") : "Remix"}
															disabled={!activePage || preparing || transitioning !== false}
															onTapped={() => commit("remix")}
														/>
													) : undefined}
													<MobileButton
														tag={activePage ? "mobile-feed-play" : undefined}
														x={infoWidth - actionWidth}
														y={0}
														width={actionWidth}
														height={actionHeight}
														fontSize={actionFontSize}
														text={entry.importOnly
															? (entry.installed ? (zh ? "已下载" : "Downloaded") : (zh ? "下载" : "Download"))
															: entry.webPlayUrl ? (zh ? "在线试玩" : actionWidth < 95 ? "Play" : "Play online") : (zh ? "试玩" : "Play")}
														primary={true}
														disabled={!activePage || preparing || transitioning !== false || (entry.importOnly === true && entry.installed === true)}
														onTapped={() => commit("play")}
													/>
												</node>
											</node>
										</node>
									);
								})}
								{prepareStatus !== "" || item.launchError || gamepadUsed ? (
									<label
										x={infoX}
										y={gestureHintY}
										anchorX={0}
										fontName={fontName}
										fontSize={11}
										text={
											item.launchError ??
											(prepareStatus !== ""
												? prepareStatus
												: zh
												? (showFilter ? "Y 筛选 · L2/R2 翻卡" : "方向键选择 · L2/R2 翻卡")
												: (showFilter ? "Y: Filter · L2/R2: Browse" : "D-pad: Select · L2/R2: Browse"))
										}
										textWidth={infoWidth}
										alignment={TextAlign.Left}
										color3={goTheme.muted}
									/>
								) : undefined}
							</node>
						</clip-node>
					) : (
						<node>
							<label
								x={left + usableWidth / 2}
								y={bottom + usableHeight / 2 + 20}
								fontName={fontName}
								fontSize={22}
								text={tab === "discover" ? discoverEmptyTitle : (zh ? "没有可运行的本地作品" : "No runnable local games")}
								color3={goTheme.text}
							/>
							<label
								x={left + usableWidth / 2}
								y={bottom + usableHeight / 2 - 28}
								fontName={fontName}
								fontSize={14}
								text={tab === "discover" && discoverError !== "" ? discoverError : zh ? "切换标签或稍后重试" : "Switch tabs or retry later"}
								textWidth={usableWidth - 48}
								color3={tab === "discover" && discoverError !== "" ? goTheme.danger : goTheme.muted}
							/>
						</node>
					)}
					{!createOpen && item === undefined && tab === "local" ? (
						<node>
							<MobileButton
								tag="mobile-empty-new"
								x={left + 20}
								y={bottom + 24}
								width={(usableWidth - 52) / 2}
								text={zh ? "新建作品" : "New game"}
								onTapped={openCreate}
							/>
							<MobileButton
								tag="mobile-empty-import"
								x={left + 32 + (usableWidth - 52) / 2}
								y={bottom + 24}
								width={(usableWidth - 52) / 2}
								text={zh ? "导入作品包" : "Import package"}
								fontSize={15}
								primary={true}
								onTapped={() => openPackage("add", undefined, true)}
							/>
						</node>
					) : undefined}
					{item === undefined && tab === "discover" && syncDiscover ? (
						<MobileButton
							tag="mobile-feed-empty-index"
							x={left + (usableWidth - 160) / 2}
							y={bottom + 24}
							width={160}
							text={discoverError !== "" ? (zh ? "重试" : "Retry") : (zh ? "作品目录" : "Game index")}
							onTapped={() => { if (discoverError !== "") refreshDiscover(true); else openProjectIndex(); }}
						/>
					) : undefined}
					<node tag="mobile-feed-header" ref={headerRef} order={headerRenderOrder}>
						<RoundedSurface
							x={0}
							y={bottom + usableHeight - headerHeight}
							width={width}
							height={height - bottom - usableHeight + headerHeight}
							radius={0}
							fillColor={goTheme.backgroundTop}
						/>
						<node
							tag="mobile-feed-scene-toggle"
							x={left + 20}
							y={bottom + usableHeight - 58}
							width={showFilter ? (zh ? 108 : 140) : 140}
							height={40}
							anchorX={0}
							anchorY={0}
							touchEnabled={!preparing && !transitioning}
							swallowTouches={true}
							onMount={pressFeedback}
							onTapped={() => {
								local = getLocalEntries();
								setTab(tab === "local" ? "discover" : "local");
							}}
						>
							<node ref={swapRef} x={8} y={20}>
								<GoIcon name="swap" x={-8} y={-8} size={16} color={goTheme.brand} />
							</node>
							<label
								x={27}
								y={20}
								anchorX={0}
								fontName={goTheme.headingFont}
								fontSize={17}
								text={tab === "local" ? (zh ? "本地" : "Local") : zh ? "发现" : "Discover"}
								color3={goTheme.text}
								alignment={TextAlign.Left}
							/>
							<label
								x={zh ? 76 : 104}
								y={20}
								anchorX={0}
								fontName={fontName}
								fontSize={11}
								text={tab === "local" ? (zh ? "发现" : "Discover") : zh ? "本地" : "Local"}
								color3={goTheme.muted}
								alignment={TextAlign.Left}
							/>
						</node>
						{showFilter ? (
							<custom-node tag="mobile-feed-filter"
								x={left + usableWidth - 64 - (options.createProject ? (compactCreate ? 48 : 86) : 0) - (compactFilter ? 48 : 100)}
								y={bottom + usableHeight - 59} width={compactFilter ? 48 : 100} height={42}
								onCreate={() => createFilterButton("mobile-feed-filter", filterTags, zh, compactFilter, () => openProjectIndex(true))} />
						) : undefined}
						{options.createProject && compactCreate ? (
							<MobileButton tag="mobile-feed-create" x={left + usableWidth - 102} y={bottom + usableHeight - 54}
								width={38} height={32} icon="plus" text="" onTapped={openCreate} />
						) : options.createProject ? (
							<MobileNewButton
								tag="mobile-feed-create"
								x={left + usableWidth - 140}
								y={bottom + usableHeight - 54}
								text={zh ? "制造" : "Create"}
								onTapped={openCreate}
							/>
						) : undefined}
						<node
							onMount={pressFeedback}
							tag="mobile-feed-settings"
							x={left + usableWidth - 52}
							y={bottom + usableHeight - 56}
							width={36}
							height={36}
							anchorX={0}
							anchorY={0}
							touchEnabled={!preparing && !transitioning}
							swallowTouches={true}
							onTapped={() => {
								cancelGuide();
								if (settingsOpen) closeSettings();
								else openSettings();
							}}
						>
							<node
								ref={gearRef}
								x={18}
								y={18}
							>
								<GoIcon name="settings" x={-10} y={-10} size={20} />
							</node>
						</node>
					</node>
					</>}
					{layoutOpen ? <node x={left} y={bottom} order={3000}>
						<LayoutDialog width={usableWidth} height={usableHeight} zh={zh} handheld={handheld}
							onChoose={chooseLayout} onCancel={cancelLayout} />
					</node> : undefined}
					{managementOpen && !deleteConfirmation && canManage && item ? (() => {
						const menuWidth = math.min(208, infoWidth);
						const actions = [
							...(canShare ? [{ tag: "mobile-feed-share", text: zh ? "分享作品" : "Share game", action: () => { closeManagement(); openPackage("share"); } }] : []),
							...(canSync ? [{ tag: "mobile-feed-sync", text: zh ? "同步上游" : "Sync upstream", action: () => { managementOpen = false; synchronize(item, false); } }] : []),
						];
						if (canDelete) actions.push({tag: "mobile-feed-delete", text: zh ? "删除作品" : "Delete game",
							action: () => { deleteConfirmation = item; render(); }});
						const menuPadding = 12;
						const actionGap = 8;
						const menuHeight = menuPadding * 2 + actions.length * 48 + (actions.length - 1) * actionGap;
						return <node tag="mobile-feed-management-menu" order={1500} renderOrder={1500} renderGroup={true}
							width={width} height={height} anchorX={0} anchorY={0} touchEnabled={true} swallowTouches={true} onTapped={closeManagement}>
							<draw-node x={width / 2} y={height / 2}><rect-shape width={width} height={height} fillColor={0x33000000} /></draw-node>
							<node x={infoX + infoWidth - menuWidth} y={math.max(bottom + 16, infoTop - 26 - menuHeight)}
								width={menuWidth} height={menuHeight} anchorX={0} anchorY={0} touchEnabled={true} swallowTouches={true}>
								<draw-node renderOrder={1}><polygon-shape verts={roundedRectVerts(menuWidth, menuHeight, 16)} fillColor={colors.panelRaised} borderWidth={goTheme.borderWidth / 2} borderColor={colors.border} /></draw-node>
								{actions.map((action, i) => <OverlayActionButton key={action.tag} tag={action.tag} x={menuPadding}
									y={menuHeight - menuPadding - 48 - i * (48 + actionGap)} width={menuWidth - menuPadding * 2}
									text={action.text} fontSize={15} danger={action.tag === "mobile-feed-delete"} onTapped={action.action} />)}
							</node>
						</node>;
					})() : undefined}
					{deleteConfirmation && managementOpen ? (() => {
						const panelWidth = math.min(400, usableWidth - 24);
						const panelHeight = 166;
						const buttonWidth = (panelWidth - 52) / 2;
						return <node tag="mobile-feed-delete-confirmation" order={2000} renderOrder={2000} renderGroup={true}
							width={width} height={height} anchorX={0} anchorY={0} touchEnabled={true} swallowTouches={true} onTapped={() => {}}>
							<draw-node><rect-shape centerX={width / 2} centerY={height / 2} width={width} height={height} fillColor={0xd00a0a0b} /></draw-node>
							<node x={left + (usableWidth - panelWidth) / 2} y={bottom + (usableHeight - panelHeight) / 2} anchorX={0} anchorY={0}>
								<RoundedSurface width={panelWidth} height={panelHeight} radius={16} fillColor={goTheme.panel} renderOrder={1} />
								<label x={20} y={128} anchorX={0} fontName={fontName} fontSize={19} color3={goTheme.text}
									text={zh ? "删除本地作品？" : "Delete local game?"} renderOrder={2} />
								<label x={20} y={94} anchorX={0} fontName={fontName} fontSize={14} textWidth={panelWidth - 40}
									color3={deleteFailed ? goTheme.danger : goTheme.muted}
									text={deleteFailed ? (zh ? "删除失败，请重试。" : "Could not delete the game. Try again.") : conciseDescription(deleteConfirmation.title, 48)} renderOrder={2} />
								<OverlayActionButton tag="mobile-feed-delete-cancel" x={20} width={buttonWidth}
									text={zh ? "取消" : "Cancel"} onTapped={cancelDelete} />
								<OverlayActionButton tag="mobile-feed-delete-accept" x={32 + buttonWidth} width={buttonWidth}
									text={zh ? "删除" : "Delete"} danger={true} onTapped={confirmDelete} />
							</node>
						</node>;
					})() : undefined}
					{syncConfirmation ? <node tag="mobile-feed-sync-confirmation" order={2000} renderOrder={2000} renderGroup={true}
						width={width} height={height} anchorX={0} anchorY={0} touchEnabled={true} swallowTouches={true} onTapped={() => {}}>
						<draw-node><rect-shape centerX={width / 2} centerY={height / 2} width={width} height={height} fillColor={0xd00a0a0b} /></draw-node>
						<node x={left + (usableWidth - math.min(440, usableWidth - 24)) / 2} y={bottom + (usableHeight - math.min(310, usableHeight - 24)) / 2}
							width={math.min(440, usableWidth - 24)} height={math.min(310, usableHeight - 24)} anchorX={0} anchorY={0}>
							<draw-node renderOrder={1}><polygon-shape verts={roundedRectVerts(math.min(440, usableWidth - 24), math.min(310, usableHeight - 24), 24)}
								fillColor={goTheme.panel} borderWidth={goTheme.borderWidth / 2} borderColor={goTheme.border} /></draw-node>
							<label x={20} y={math.min(310, usableHeight - 24) - 32} anchorX={0} fontName={fontName} fontSize={20} color3={goTheme.text}
								text={zh ? "同步失败，是否强制同步？" : "Sync failed. Force sync?"} textWidth={math.min(440, usableWidth - 24) - 40} alignment={TextAlign.Left} renderOrder={2} />
							<label x={20} y={math.min(310, usableHeight - 24) - 82} anchorX={0} fontName={fontName} fontSize={13} color3={goTheme.muted}
								text={conciseDescription(syncFailure, 90)} textWidth={math.min(440, usableWidth - 24) - 40} alignment={TextAlign.Left} renderOrder={2} />
							<label x={20} y={math.min(310, usableHeight - 24) - 158} anchorX={0} fontName={fontName} fontSize={14} color3={goTheme.danger}
								text={zh ? "将放弃本地所有修改、提交和新增文件，用当前 Catalog 的工程替换。此操作无法撤销。" : "Discard all local edits, commits and added files, replacing this project from the current Catalog. This cannot be undone."}
								textWidth={math.min(440, usableWidth - 24) - 40} alignment={TextAlign.Left} renderOrder={2} />
							<OverlayActionButton tag="mobile-feed-sync-cancel" x={20} width={(math.min(440, usableWidth - 24) - 52) / 2}
								text={zh ? "保留本地" : "Keep local"} onTapped={dismissSyncConfirmation} />
							<OverlayActionButton tag="mobile-feed-sync-force" x={32 + (math.min(440, usableWidth - 24) - 52) / 2} width={(math.min(440, usableWidth - 24) - 52) / 2}
								text={zh ? "强制同步" : "Force sync"} danger={true} onTapped={() => { if (syncConfirmation) synchronize(syncConfirmation, true); }} />
						</node>
					</node> : undefined}
					{preparing ? (
						<node
							tag="mobile-feed-download"
							order={2000}
							width={width}
							height={height}
							anchorX={0}
							anchorY={0}
							touchEnabled={true}
							swallowTouches={true}
						>
							<RoundedSurface width={width} height={height} radius={0} fillColor={goTheme.background} />
							<DoraMascot x={width / 2} y={height / 2 + 64} size={58} state="idle" />
							<label
								x={width / 2}
								y={height / 2 + 12}
								fontName={fontName}
								fontSize={16}
								text={synchronizing ? (zh ? "正在同步" : "Synchronizing") : prepareProgress >= 1 ? (zh ? "下载完成，正在打开…" : "Downloaded. Opening…") : (zh ? "正在下载" : "Downloading")}
								color3={goTheme.text}
							/>
							<node tag="mobile-feed-download-track"><RoundedSurface x={width / 2 - 100} y={height / 2 - 24} width={200} height={5} radius={2.5} fillColor={goTheme.border} />
							{prepareProgress > 0 ? (
								<RoundedSurface
									x={width / 2 - 100}
									y={height / 2 - 24}
									width={200 * prepareProgress}
									height={5}
									radius={2.5}
									fillColor={goTheme.brand}
								/>
							) : undefined}
							</node>
							<label
								tag="mobile-feed-download-percent"
								x={width / 2}
								y={height / 2 - 55}
								fontName={fontName}
								fontSize={12}
								text={fitDownloadProgress(`${math.floor(prepareProgress * 100)}%${prepareTransferredBytes > 0 ? ` · ${formatTransferBytes(prepareTransferredBytes)}` : ""} · ${prepareStatus}`, usableWidth - 64)}
								textWidth={-1}
								color3={goTheme.muted}
							/>
							{prepareProgress < 1 ? <MobileButton tag="mobile-feed-download-cancel" x={width / 2 - 52} y={height / 2 - 116}
								width={104} text={prepareCanceled ? (zh ? "中断中…" : "Canceling…") : (zh ? "中断" : "Cancel")}
								danger={true} disabled={prepareCanceled} onTapped={cancelPrepare} /> : undefined}
						</node>
					) : undefined}
					{createOpen
						? (() => {
								const sheetHeight = math.min(createSheetHeight, usableHeight - 64);
								const sheetWidth = usableWidth;
								const contentWidth = sheetWidth - 40;
								const actionGap = 12;
								const actionsWidth = shortLandscape ? math.min(300, math.floor(contentWidth * 0.42)) : contentWidth;
								const inputWidth = shortLandscape ? contentWidth - actionGap - actionsWidth : contentWidth;
								const actionX = shortLandscape ? 20 + inputWidth + actionGap : 20;
								const actionY = shortLandscape ? sheetHeight - createInputTop - createInputHeight : 20;
								const cancelWidth = math.floor((actionsWidth - actionGap) * (shortLandscape ? 0.34 : 0.38));
								return (
									<node
										tag="mobile-project-create-sheet"
										order={10000}
										width={width}
										height={height}
										anchorX={0}
										anchorY={0}
										touchEnabled={true}
										swallowTouches={true}
									>
										<node
											tag="mobile-project-create-focus-observer"
											order={1000}
											width={width}
											height={height}
											anchorX={0}
											anchorY={0}
											touchEnabled={true}
											swallowTouches={false}
											swallowMouseWheel={false}
											onTapFilter={(touch) => {
												touch.enabled = false;
												if (!canEditCreate()) return;
												const input = createInputRef.current;
												const point = input?.convertToNodeSpace(touch.worldLocation);
												const inside = input && point && point.x >= 0 && point.y >= 0 && point.x <= input.width && point.y <= input.height;
												dismissedCreateComposition = !inside && createInput.isComposing();
												if (!inside) blurCreateInput();
											}}
										/>
										<draw-node
											tag="mobile-project-create-backdrop"
											order={0}
											renderOrder={0}
											x={width / 2}
											y={height / 2}
										>
											<rect-shape width={width} height={height} fillColor={0x8c000000} />
										</draw-node>
										<node
											ref={createPanelRef}
											order={10}
											renderOrder={10}
											x={left}
											y={bottom}
											width={sheetWidth}
											height={sheetHeight}
											anchorX={0}
											anchorY={0}
											touchEnabled={true}
											swallowTouches={true}
										>
											<MobilePanelSurface width={sheetWidth} height={sheetHeight} renderOrder={10} />
											<label
												x={20}
												y={sheetHeight - 24}
												anchorX={0}
												anchorY={1}
												fontName={fontName}
												fontSize={22}
												text={zh ? "新建项目" : "New project"}
												color3={goTheme.text}
												alignment={TextAlign.Left}
											/>
											{(["typescript", "lua"] as MobileProjectLanguage[]).map((language, i) => (
												<MobileChoiceButton
													tag={`mobile-project-create-language-${language}`}
													x={20 + i * 144}
													y={sheetHeight - 98}
													width={language === "lua" ? 84 : 132}
													text={language === "lua" ? "Lua" : "TypeScript"}
													selected={createLanguage === language}
													renderOrder={10}
													onTapped={() => {
														if (!canEditCreate()) return;
														blurCreateInput();
														createLanguage = language;
														render();
													}}
												/>
											))}
											<label
												x={20}
												y={sheetHeight - 110}
												anchorX={0}
												anchorY={1}
												fontName={fontName}
												fontSize={14}
												text={zh ? "项目名称" : "Project name"}
												color3={goTheme.muted}
												alignment={TextAlign.Left}
											/>
											{keptInput ? undefined : (
												<node
													tag="mobile-project-create-input"
													ref={createInputRef}
													renderOrder={10}
													x={20}
													y={sheetHeight - createInputTop - createInputHeight}
													width={inputWidth}
													height={createInputHeight}
													anchorX={0}
													anchorY={0}
													onMount={createInput.mount}
												/>
											)}
											<label
												tag="mobile-project-create-error"
												x={20}
												y={shortLandscape ? sheetHeight - createInputTop + 12 : sheetHeight - createInputTop - createInputHeight - 12}
												anchorX={0}
												anchorY={1}
												fontName={fontName}
												fontSize={12}
												text={
													createError !== ""
														? createError
														: zh
															? `首次发送需求后创建项目`
															: `Created when you send your first request`
												}
												textWidth={inputWidth}
												alignment={TextAlign.Left}
												color3={createError !== "" ? goTheme.danger : goTheme.muted}
											/>
											<MobileButton
												tag="mobile-project-create-cancel"
												x={actionX}
												y={actionY}
												width={cancelWidth}
												text={zh ? "取消" : "Cancel"}
												renderOrder={10}
												onTapped={closeCreate}
											/>
											<MobileButton
												tag="mobile-project-create-submit"
												x={actionX + cancelWidth + actionGap}
												y={actionY}
												width={actionsWidth - cancelWidth - actionGap}
												text={zh ? "开始制造" : "Start creating"}
												primary={true}
												renderOrder={10}
												onTapped={() => {
													if (!dismissedCreateComposition) submitCreate();
													dismissedCreateComposition = false;
												}}
											/>
										</node>
									</node>
								);
							})()
						: undefined}
				</node>
				{projectIndexOpen ? (
					<ProjectIndex
						entries={entries()}
						indexFocus={indexFocus}
						sortCache={indexSortCaches[tab]}
						tags={tab === "discover" ? filters : undefined}
						selected={filterTags}
						draft={draft}
						dialogOnly={quickFilter}
						page={tagPage}
						focus={tagFocus}
						gamepad={tagGamepad}
						onFilterFocus={tag => { tagFocus = tag; tagGamepad = true; }}
						matches={draft ? matching(draft).length : 0}
						onEdit={(tags, page, focus, gamepad) => {
							tagGamepad = gamepad === true;
							if (tags === undefined) dismissFilters();
							else draft = tags;
							tagPage = page;
							tagFocus = focus;
							render();
						}}
						onApply={tags => {
							if (tags.length === 0) return;
							const previous = current();
							returnEntry = undefined;
							filterTags = tags;
							dismissFilters();
							discover = matching(tags);
							index = math.max(0, discover.findIndex(item => item.id === previous?.id));
							render();
						}}
						kind={tab}
						current={current()}
						x={left}
						y={bottom}
						width={usableWidth}
						height={usableHeight}
						zh={zh}
						discoverEmptyTitle={discoverEmptyTitle}
						refreshing={catalogSyncing}
						refreshStatus={catalogStatus}
						onRefresh={syncDiscover ? () => refreshDiscover(true) : undefined}
						onStatusReady={(update) => {
							catalogStatusView = update;
						}}
						onClose={() => {
							projectIndexOpen = false;
							render();
						}}
						onSelect={(entry) => {
							returnEntry = undefined;
							projectIndexOpen = false;
							const location = resolveFeedLocation(local, discover, entry);
							tab = location.tab;
							index = location.index;
							render();
						}}
					/>
				) : undefined}
			</node>,
		);
		if (scene !== undefined) host.addChild(scene);
		mountSettings = () => {
			const header = headerRef.current;
			if (!header) return;
			const overlay = toNode(<node order={1}>
				<node
					width={width}
					height={height}
					anchorX={0}
					anchorY={0}
					touchEnabled={true}
					swallowTouches={true}
					onTapped={() => closeSettings()}
				/>
				<node
					ref={menuRef}
					tag="mobile-feed-settings-menu"
					x={left + usableWidth - 20}
					y={bottom + usableHeight - settingsTop}
					width={174}
					height={settingsHeight}
					anchorX={1}
					anchorY={1}
					onMount={(node) =>
						node.perform(
							Spawn(
								Opacity(App.reducedMotion ? 0 : 0.2, 0, 1),
								Scale(App.reducedMotion ? 0 : 0.29, App.reducedMotion ? 1 : 0.86, 1, Ease.OutBack),
							),
						)
					}
				>
					<RoundedSurface
						width={174}
						height={settingsHeight}
						radius={12}
						fillColor={goTheme.panel}
						borderWidth={goTheme.borderWidth}
						borderColor={goTheme.border}
						shadow={true}
					/>
					{settingsActions.map((action, i) => (
						<node tag={action.tag} x={6} y={settingsHeight - settingsRowHeight * (i + 1)}
							width={162} height={settingsRowHeight - 6} anchorX={0} anchorY={0}
							touchEnabled={true} swallowTouches={true} onMount={pressFeedback}
							onTapped={() => {
								closeSettings(true);
								action.run();
							}}>
							<GoIcon name={action.icon} x={10} y={(settingsRowHeight - 24) / 2} size={18} />
							<label x={38} y={(settingsRowHeight - 6) / 2} anchorX={0} fontName={fontName} fontSize={13}
								text={action.text} color3={goTheme.text} alignment={TextAlign.Left} />
						</node>
					))}
				</node>
	</node>);
	if (overlay) {
		settingsOverlay = overlay;
		header.addChild(overlay);
		gearRef.current?.perform(Angle(App.reducedMotion ? 0 : 0.24, gearRef.current.angle, 65, Ease.OutCubic));
	}
};
if (settingsOpen) mountSettings();
if (keptInput && createPanelRef.current) {
	keptInput.position = Vec2(20, math.min(createSheetHeight, usableHeight - 64) - createInputTop - createInputHeight);
	createPanelRef.current.addChild(keptInput);
}
createInput.refresh();
if (restoreFocus && !keptInput && createOpen) createInput.focus(false);
	};

	let previousTrigger = false;
	let nextTrigger = false;
	attachGamepad(host, {
		initialTag: handheld ? "mobile-handheld-current" : "mobile-feed-play",
		initiallyActive: handheld,
		isEnabled: () => isActive() && !projectIndexOpen && !isMobileLLMOpen() && !updatePanel && !packagePanel && !transitioning,
		onActive: () => {
			gamepadUsed = true;
			cancelGuide();
			render();
		},
		onDirectionEdge: (button) => {
			if (!canBrowse()) return;
			if (button === "dpup") commit("previous");
			else if (button === "dpdown") commit("next");
		},
		// A modal can receive the release of a trigger pressed in the library.
		onSuspend: () => { previousTrigger = nextTrigger = false; },
		onAxis: (axis, value) => {
			if (axis !== AxisName.LeftTrigger && axis !== AxisName.RightTrigger) return;
			const previous = axis === AxisName.LeftTrigger;
			const held = previous ? previousTrigger : nextTrigger;
			const pressed = value >= (held ? 0.35 : 0.6);
			if (previous) previousTrigger = pressed;
			else nextTrigger = pressed;
			if (pressed && !held && canBrowse()) {
				if (handheld) changePage(previous ? -1 : 1);
				else commit(previous ? "previous" : "next");
			}
		},
		onScroll: (amount) => {
			if (canBrowse()) {
				findGamepadNode(host, "mobile-feed-description")?.emit("GamepadScroll", amount);
			}
		},
		onBack: () => {
			if (preparing) cancelPrepare();
			else if (deleteConfirmation && managementOpen) cancelDelete();
			else if (managementOpen) closeManagement();
			else if (syncConfirmation) dismissSyncConfirmation();
			else if (createInput.isFocused()) blurCreateInput();
			else if (createOpen) closeCreate();
			else if (layoutOpen) cancelLayout();
			else if (settingsOpen) closeSettings();
		},
		onActivate: (target) => {
			if (target.tag === "mobile-project-create-input") target.emit("GamepadActivate");
			else {
				if (createInput.isComposing()) {
					blurCreateInput();
					return;
				}
				blurCreateInput();
				dismissedCreateComposition = false;
				target.emit("Tapped");
			}
		},
		onButton: (button) => {
			if (!canBrowse()) return false;
			if (handheld) {
				switch (button) {
					case "dpup":
					case "dpdown":
						selectGame(index + (button === "dpup" ? -1 : 1));
						return true;
					case "dpleft":
					case "dpright":
						changePage(button === "dpleft" ? -1 : 1);
						return true;
					case "leftstick":
						findGamepadNode(host, "mobile-feed-manage")?.emit("Tapped");
						return true;
				}
			}
			switch (button) {
				case "leftshoulder":
					setTab("discover");
					return true;
				case "rightshoulder":
					setTab("local");
					return true;
				case "back":
					openSettings();
					return true;
				case "x":
					commit("remix");
					return true;
				case "y":
					if (tab === "discover" && filters.length > 1) openProjectIndex(true, true);
					else findGamepadNode(host, "mobile-feed-create")?.emit("Tapped");
					return true;
				case "start":
					openProjectIndex(false, true);
					return true;
				case "rightstick":
					findGamepadNode(host, "mobile-feed-description-toggle")?.emit("Tapped");
					return true;
				default:
					return false;
			}
		},
	});
	host.onAppChange((setting) => {
if (setting === "Locale") {
	const activeEntry = current();
	managementOpen = false;
	deleteConfirmation = undefined;
	deleteFailed = false;
	zh = string.match(App.locale, "^zh")[0] !== undefined;
	local = getLocalEntries();
	discover = getDiscoverEntries();
	const location = resolveFeedLocation(local, discover, activeEntry);
	tab = location.tab;
	index = location.index;
	render();
} else if (setting === "Size") render(true);
	});
	host.onAppEvent((event) => {
if (event === "BackButton") {
	if (preparing) cancelPrepare();
	else if (deleteConfirmation && managementOpen) cancelDelete();
	else if (managementOpen) closeManagement();
	else if (syncConfirmation) dismissSyncConfirmation();
	else if (layoutOpen) cancelLayout();
	else if (settingsOpen) {
		closeSettings();
	} else if (draft) {
		dismissFilters();
		render();
	} else if (projectIndexOpen) {
		projectIndexOpen = false;
		render();
	} else if (createOpen) closeCreate();
} else if (event === "WillEnterBackground" || event === "DidEnterBackground") {
	blurCreateInput();
	if (transitioning === "play" || transitioning === "remix") render();
}
	});
	host.onCleanup(() => {
updatePanel?.removeFromParent(true);
blurCreateInput();
active = false;
packagePanel?.removeFromParent(true);
packagePanel = undefined;
	});
	host.slot("RestoreFeedEntry", (entry: FeedEntry) => {
if (!isActive() || HttpServer.wsConnectionCount > 0) return;
managementOpen = false;
deleteConfirmation = undefined;
deleteFailed = false;
returnEntry = entry;
local = getLocalEntries();
discover = getDiscoverEntries();
const location = resolveFeedLocation(local, discover, entry);
tab = location.tab;
index = location.index;
render();
	});
	host.slot("SuspendLocalUI", () => {
if (packagePanel) packagePanel.visible = false;
blurCreateInput();
cancelGuide();
transitionRevision++;
transitioning = false;
	});
	host.slot("ResumeLocalUI", () => {
if (packagePanel) packagePanel.visible = host.visible;
leaving = false;
render();
	});
	const refreshDiscover = (force: boolean) => {
if (!syncDiscover || catalogSyncing || !isActive()) return;
catalogSyncing = true;
catalogStatus = zh ? "正在同步资源目录…" : "Syncing Catalog…";
discoverError = "";
render();
syncDiscover(message => {
	if (!isActive()) return;
	catalogStatus = message;
	catalogStatusView?.(message);
}, (success, message) => {
	if (!isActive()) return;
	catalogSyncing = false;
	catalogStatus = success ? (zh ? "目录已更新" : "Catalog updated") : ((zh ? "刷新失败：" : "Refresh failed: ") + (message ?? (zh ? "请重试" : "Try again")));
	const selected = force ? current() : returnEntry ?? rememberedEntries[tab] ?? current();
	const previousCount = discover.length;
	const refreshed = getDiscoverEntries();
	if (success || refreshed.length > 0) discover = refreshed;
	discoverError = success ? "" : message !== undefined && message !== "" ? message : (zh ? "资源目录同步失败" : "Catalog sync failed");
	// A catalog refresh updates the current list; it must not navigate to
	// Local when the old Discover entry disappeared or matches an installed copy.
	if (!force && !projectIndexOpen) tab = resolveDiscoverRefreshTab(tab, userSelectedTab, previousCount, discover.length, local.length);
	if (selected !== undefined) {
		const location = resolveFeedLocation(local, discover, selected);
		if (location.tab === tab) index = location.index;
	}
	index = normalizeFeedIndex(index, entries().length);
	// Keep the inserted cartridge on screen until its launch hands off to the game or installer.
	if (transitioning !== "play" && transitioning !== "remix") render();
}, force);
	};
	if (syncDiscover) refreshDiscover(false);
	else render();
	return host;
}
