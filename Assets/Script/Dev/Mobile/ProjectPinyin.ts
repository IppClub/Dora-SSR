import { Content, Path } from "Dora";

const firstHan = 0x4e00;
const afterLastHan = 0xa000;
const indexSize = (afterLastHan - firstHan) * 2;
let dictionary: string | undefined;
const syllables: string[] = [];

function getPinyin(code: number) {
	if (code < firstHan || code >= afterLastHan) return undefined;
	if (dictionary === undefined) {
		// Unicode 17.0 Unihan kMandarin (zh-Hans): little-endian uint16 syllable IDs, then newline-separated toneless syllables.
		dictionary = Content.load(Path(Content.assetPath, "Script", "Dev", "Mobile", "ProjectPinyin.bin")) ?? "";
		for (const [syllable] of string.gmatch(string.sub(dictionary, indexSize + 1), "[a-z]+")) {
			syllables.push(syllable);
		}
	}
	if (string.len(dictionary) <= indexSize) return undefined;
	const [id] = string.unpack("<I2", dictionary, (code - firstHan) * 2 + 1);
	return id === 0 ? undefined : syllables[id - 1];
}

export function projectPinyin(title: string) {
	const [length] = utf8.len(title);
	if (length === undefined || length === string.len(title)) return title;

	const parts: string[] = [];
	for (const [, code] of utf8.codes(title)) {
		parts.push(getPinyin(code) ?? utf8.char(code));
	}
	return table.concat(parts);
}
