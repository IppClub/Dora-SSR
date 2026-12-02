export interface DiffLine {
	kind: "context" | "delete" | "add";
	text: string;
}

export interface DiffHunk {
	oldStart: number;
	newStart: number;
	oldCount: number;
	newCount: number;
	lines: DiffLine[];
}

function splitLines(source: string) {
	if (source === "") return [];
	const lines = source.split("\n");
	if (lines[lines.length - 1] === "") lines.pop();
	for (let i = 0; i < lines.length; i++) {
		// Include line endings in comparisons, including a missing final newline.
		if (i < lines.length - 1 || string.sub(source, -1) === "\n") lines[i] += "\n";
	}
	return lines;
}

// Myers' line diff. Keep the diagonal frontier at each edit distance so the
// shortest edit script can be reconstructed without a full comparison matrix.
function diffMiddle(before: string[], after: string[]): DiffLine[] | undefined {
	if (before.length === 0) return after.map(text => ({kind: "add", text}));
	if (after.length === 0) return before.map(text => ({kind: "delete", text}));
	const history: Record<number, number>[] = [];
	let previous: Record<number, number> = {[1]: 0};
	const maxDistance = math.min(256, before.length + after.length);
	for (let distance = 0; distance <= maxDistance; distance++) {
		const frontier: Record<number, number> = {};
		for (let diagonal = -distance; diagonal <= distance; diagonal += 2) {
			const insertion = diagonal === -distance || (diagonal !== distance && previous[diagonal - 1] < previous[diagonal + 1]);
			let x = insertion ? previous[diagonal + 1] : previous[diagonal - 1] + 1;
			let y = x - diagonal;
			while (x < before.length && y < after.length && before[x] === after[y]) {
				x++;
				y++;
			}
			frontier[diagonal] = x;
			if (x === before.length && y === after.length) {
				const result: DiffLine[] = [];
				for (let step = distance; step > 0; step--) {
					const last = history[step - 1];
					const current = x - y;
					const add = current === -step || (current !== step && last[current - 1] < last[current + 1]);
					const from = current + (add ? 1 : -1);
					const startX = last[from];
					const startY = startX - from;
					while (x > startX && y > startY) {
						result.push({kind: "context", text: before[--x]});
						y--;
					}
					if (add) result.push({kind: "add", text: after[--y]});
					else result.push({kind: "delete", text: before[--x]});
				}
				while (x > 0) result.push({kind: "context", text: before[--x]});
				return result.reverse();
			}
		}
		history.push(frontier);
		previous = frontier;
	}
}

export function buildWorkspaceDiff(beforeText: string, afterText: string): DiffHunk[] | undefined {
	if (beforeText === afterText) return [];
	if (beforeText.length + afterText.length > 256 * 1024 ||
		string.find(beforeText, "\0", 1, true)[0] !== undefined ||
		string.find(afterText, "\0", 1, true)[0] !== undefined ||
		utf8.len(beforeText)[0] === undefined || utf8.len(afterText)[0] === undefined) return undefined;
	const before = splitLines(beforeText);
	const after = splitLines(afterText);
	if (before.length + after.length > 12000) return undefined;
	const context = 3;
	let prefix = 0;
	while (prefix < before.length && prefix < after.length && before[prefix] === after[prefix]) prefix++;
	let suffix = 0;
	while (suffix < before.length - prefix && suffix < after.length - prefix &&
		before[before.length - 1 - suffix] === after[after.length - 1 - suffix]) suffix++;
	const middle = diffMiddle(before.slice(prefix, before.length - suffix), after.slice(prefix, after.length - suffix));
	if (!middle) return undefined;
	const start = math.max(0, prefix - context);
	const lines: DiffLine[] = before.slice(start, prefix).map(text => ({kind: "context", text}));
	for (const line of middle) lines.push(line);
	for (let i = before.length - suffix; i < math.min(before.length, before.length - suffix + context); i++) {
		lines.push({kind: "context", text: before[i]});
	}

	const ranges: {start: number; end: number}[] = [];
	for (let i = 0; i < lines.length; i++) {
		if (lines[i].kind === "context") continue;
		const first = math.max(0, i - context);
		const end = math.min(lines.length, i + context + 1);
		const previous = ranges[ranges.length - 1];
		if (previous !== undefined && first <= previous.end) previous.end = end;
		else ranges.push({start: first, end});
	}
	const hunks: DiffHunk[] = [];
	let cursor = 0, oldLine = start + 1, newLine = start + 1;
	for (const range of ranges) {
		while (cursor < range.start) {
			oldLine++;
			newLine++;
			cursor++;
		}
		const firstOld = oldLine, firstNew = newLine;
		const group = lines.slice(range.start, range.end);
		for (const line of group) {
			if (line.kind !== "add") oldLine++;
			if (line.kind !== "delete") newLine++;
		}
		const oldCount = oldLine - firstOld, newCount = newLine - firstNew;
		hunks.push({oldStart: oldCount > 0 ? firstOld : firstOld - 1, newStart: newCount > 0 ? firstNew : firstNew - 1,
			oldCount, newCount, lines: group});
		cursor = range.end;
	}
	return hunks;
}
