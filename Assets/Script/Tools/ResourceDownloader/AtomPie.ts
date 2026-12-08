// @preview-file off
import { Content, HttpClient, json, Path } from "Dora";

export const ATOMPIE_URL = "https://atompie.osgame.org";
export const ATOMPIE_PAGE_SIZE = 12;
export const atomPieSections = [
	{ type: "game", zh: "游戏", en: "Games" },
	{ type: "audio", zh: "音频", en: "Audio" },
	{ type: "plan", zh: "策划", en: "Design" },
	{ type: "art", zh: "美术", en: "Art" },
	{ type: "dora", zh: "插件", en: "Plugins" },
];

export interface AtomPieActivity {
	slug: string;
	name: string;
}

export interface AtomPieAsset {
	id: number;
	title: string;
	description: string;
	author: string;
	version: string;
	activity: string;
	repositoryUrl?: string;
	bannerUrl?: string;
	bannerPath?: string;
}

export interface AtomPiePage {
	items: AtomPieAsset[];
	page: number;
	pageCount: number;
	total: number;
}

type DataRecord = Record<string, unknown>;
const isRecord = (value: unknown): value is DataRecord =>
	typeof value === "object" && value !== undefined && !Array.isArray(value);
const text = (value: unknown) => typeof value === "string" ? value : "";

export const atomPieHttpUrl = (value: unknown): string | undefined => {
	if (typeof value !== "string") return undefined;
	if (value.startsWith("/") && !value.startsWith("//")) return `${ATOMPIE_URL}${value}`;
	if (value.startsWith("https://") || value.startsWith("http://")) return value;
	return undefined;
};

export const atomPieAssetUrl = (id: number) => `${ATOMPIE_URL}/assets/${id}`;

const encodeQuery = (value: string) => {
	const [encoded] = string.gsub(value, "[^%w%-_%.~]", character =>
		string.format("%%%02X", string.byte(character)));
	return encoded;
};

export const atomPieListUrl = (type: string, activity: string | undefined, query: string, page: number) => {
	let url = `${ATOMPIE_URL}/api/v1/assets/?asset_type=${encodeQuery(type)}&page=${page + 1}&page_size=${ATOMPIE_PAGE_SIZE}`;
	if (activity) url += `&activity=${encodeQuery(activity)}`;
	if (query.trim() !== "") url += `&q=${encodeQuery(query.trim())}`;
	return url;
};

const request = (url: string, callback: (data: unknown, error?: string) => void) => {
	const requestId = HttpClient.get(url, 20, body => {
		if (body === undefined) {
			callback(undefined, "AtomPie request failed");
			return;
		}
		const [response, error] = json.decode(body);
		if (error !== undefined || !isRecord(response) || response.code !== 200) {
			const message = isRecord(response) ? text(response.message) : "";
			callback(undefined, message !== "" ? message : "Invalid AtomPie response");
			return;
		}
		callback(response.data);
	});
	if (requestId === 0) callback(undefined, "Could not start AtomPie request");
	return requestId;
};

export const fetchAtomPieActivities = (callback: (activities?: AtomPieActivity[], error?: string) => void) =>
	request(`${ATOMPIE_URL}/api/v1/activities`, (data, error) => {
		if (!Array.isArray(data)) {
			callback(undefined, error ?? "Invalid AtomPie activities");
			return;
		}
		const activities: AtomPieActivity[] = [];
		for (const activity of data) {
			if (isRecord(activity) && text(activity.slug) !== "" && text(activity.name) !== "") {
				activities.push({ slug: text(activity.slug), name: text(activity.name) });
			}
		}
		callback(activities);
	});

const bannerPath = (id: number, url: string) => {
	let hash = 0;
	for (let index = 1; index <= string.len(url); index++) hash = (hash * 31 + string.byte(url, index)) % 2147483647;
	return Path(Content.appPath, ".cache", "atompie", `${id}-${hash}.webp`);
};

export const fetchAtomPiePage = (
	type: string, activity: string | undefined, query: string, page: number,
	callback: (page?: AtomPiePage, error?: string) => void,
) => request(atomPieListUrl(type, activity, query, page), (data, error) => {
	if (!isRecord(data) || !Array.isArray(data.items)
		|| typeof data.page !== "number" || data.page < 1
		|| typeof data.total_pages !== "number" || data.total_pages < 0
		|| typeof data.total !== "number" || data.total < 0) {
		callback(undefined, error ?? "Invalid AtomPie resource list");
		return;
	}
	const items: AtomPieAsset[] = [];
	for (const item of data.items) {
		if (!isRecord(item) || typeof item.id !== "number" || text(item.title) === "") continue;
		const bannerUrl = atomPieHttpUrl(item.cover_thumbnail_url) ?? atomPieHttpUrl(item.cover_image) ?? atomPieHttpUrl(item.cover_original_url);
		const author = isRecord(item.display_author) ? text(item.display_author.name)
			: isRecord(item.owner) ? text(item.owner.full_name) : text(item.author_name);
		items.push({
			id: item.id,
			title: text(item.title),
			description: text(item.short_description),
			author,
			version: text(item.version),
			activity: isRecord(item.activity_tag) ? text(item.activity_tag.name) : "",
			repositoryUrl: atomPieHttpUrl(item.repository_url),
			bannerUrl,
			bannerPath: bannerUrl ? bannerPath(item.id, bannerUrl) : undefined,
		});
	}
	callback({ items, page: data.page - 1, pageCount: math.max(1, data.total_pages), total: data.total });
});

export const downloadAtomPieBanner = (asset: AtomPieAsset, isCanceled: () => boolean) => {
	if (!asset.bannerUrl || !asset.bannerPath) return false;
	if (Content.exist(asset.bannerPath)) return true;
	Content.mkdir(Path.getPath(asset.bannerPath));
	const success = HttpClient.downloadAsync(asset.bannerUrl, asset.bannerPath, 20,
		(current, total) => isCanceled() || current > 4 * 1024 * 1024 || total > 4 * 1024 * 1024);
	if (!success && Content.exist(asset.bannerPath)) Content.remove(asset.bannerPath);
	return success;
};
