export type FeedTab = "discover" | "local";
export type FeedAction = "none" | "previous" | "next" | "remix" | "play";

export interface FeedEntry {
	id: string;
	title: string;
	description: string;
	kind: FeedTab;
	fileName?: string;
	workDir?: string;
	bannerFile?: string;
	author?: string;
	installed?: boolean;
	webPlayUrl?: string;
	sourceUrl?: string;
}

export interface FeedProjectGroup {
	key: string;
	entries: FeedEntry[];
}

/** ASCII project names use A-Z; Chinese and every other leading character use #. */
export const getFeedProjectGroup = (title: string) => {
	const initial = string.match(title, "^%s*([A-Za-z])")[0];
	return initial === undefined ? "#" : string.upper(initial);
};

export const groupFeedProjects = (entries: FeedEntry[]): FeedProjectGroup[] => {
	const sorted = [...entries];
	sorted.sort((a, b) => {
		const aGroup = getFeedProjectGroup(a.title);
		const bGroup = getFeedProjectGroup(b.title);
		if (aGroup !== bGroup) {
			if (aGroup === "#") return 1;
			if (bGroup === "#") return -1;
			return aGroup < bGroup ? -1 : 1;
		}
		const aTitle = string.lower(a.title);
		const bTitle = string.lower(b.title);
		return aTitle === bTitle ? 0 : aTitle < bTitle ? -1 : 1;
	});
	const groups: FeedProjectGroup[] = [];
	for (const entry of sorted) {
		const key = getFeedProjectGroup(entry.title);
		let group = groups[groups.length - 1];
		if (group?.key !== key) {
			group = { key, entries: [] };
			groups.push(group);
		}
		group.entries.push(entry);
	}
	return groups;
};

export const normalizeFeedIndex = (index: number, count: number) => {
	if (count <= 0) return 0;
	return math.max(0, math.min(math.floor(index), count - 1));
};

/** Discovery is a circular feed; the local library retains bounded navigation. */
export const nextFeedIndex = (index: number, count: number, tab: FeedTab) => {
	if (count <= 0) return 0;
	return tab === "discover" ? ((math.floor(index) % count) + count) % count : normalizeFeedIndex(index, count);
};

export const visibleFeedPages = (index: number, count: number, tab: FeedTab) => {
	const pages: { index: number; offset: number }[] = [];
	if (count <= 0) return pages;
	for (const offset of [-1, 0, 1]) {
		const target = index + offset;
		if (tab === "discover" || (target >= 0 && target < count)) {
			pages.push({ index: nextFeedIndex(target, count, tab), offset });
		}
	}
	return pages;
};

export function resolveFeedLocation(local: FeedEntry[], discover: FeedEntry[], target?: FeedEntry): { tab: FeedTab; index: number } {
	if (target) {
		const preferred = target.kind === "discover" ? discover : local;
		const other = target.kind === "discover" ? local : discover;
		const match = (items: FeedEntry[]) => {
			// Paths identify the project even if its display name or list order changed.
			let index = target.fileName ? items.findIndex(item => item.fileName === target.fileName) : -1;
			if (index < 0 && target.workDir) index = items.findIndex(item => item.workDir === target.workDir);
			if (index < 0) index = items.findIndex(item => item.id === target.id && item.kind === target.kind);
			return index;
		};
		const index = match(preferred);
		if (index >= 0) return { tab: target.kind, index };
		const alternate = match(other);
		if (alternate >= 0) return { tab: target.kind === "discover" ? "local" : "discover", index: alternate };
	}
	return { tab: local.length > 0 ? "local" : "discover", index: 0 };
}

export const getReusableCardIndices = (index: number, count: number) => {
	if (count <= 0) return [];
	const current = normalizeFeedIndex(index, count);
	const result: number[] = [];
	if (current > 0) result.push(current - 1);
	result.push(current);
	if (current + 1 < count) result.push(current + 1);
	return result;
};

export const resolveFeedGesture = (
	dx: number,
	dy: number,
	width: number,
	height: number,
	controlCaptured = false,
	velocityX = 0,
): FeedAction => {
	if (controlCaptured) return "none";
	const absX = math.abs(dx);
	const absY = math.abs(dy);
	if (absX < 18 && absY < 18) return "none";
	if (absX > absY * 1.2) {
		if (dx > 40 && velocityX > 0.55) return "remix";
		if (dx < -40 && velocityX < -0.55) return "play";
		if (absX < math.min(96, math.max(64, width * 0.24))) return "none";
		return dx > 0 ? "remix" : "play";
	}
	if (absY < math.max(72, height * 0.14)) return "none";
	return dy > 0 ? "next" : "previous";
};

export const stableCoverColor = (id: string) => {
	let hash = 17;
	for (let i = 0; i < id.length; i++) hash = (hash * 31 + id.charCodeAt(i)) % 9973;
	const palette = [0xff2a2f37, 0xff323936, 0xff332d37, 0xff3a3431, 0xff32393d, 0xff3a373b];
	return palette[hash % palette.length];
};

export const getCoverScales = (sourceWidth: number, sourceHeight: number, targetWidth: number, targetHeight: number) => {
	if (sourceWidth <= 0 || sourceHeight <= 0 || targetWidth <= 0 || targetHeight <= 0) {
		return { contain: 1, cover: 1 };
	}
	return {
		contain: math.min(targetWidth / sourceWidth, targetHeight / sourceHeight),
		cover: math.max(targetWidth / sourceWidth, targetHeight / sourceHeight),
	};
};

export const resolveDiscoverRefreshTab = (
	currentTab: FeedTab,
	userSelectedTab: boolean,
	previousDiscoverCount: number,
	refreshedDiscoverCount: number,
	localCount = 0,
): FeedTab => !userSelectedTab && localCount === 0 && previousDiscoverCount === 0 && refreshedDiscoverCount > 0
	? "discover"
	: currentTab;
