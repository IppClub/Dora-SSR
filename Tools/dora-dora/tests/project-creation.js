// Run in the browser console of the local Web IDE with a full Dora distribution.
// Only the unique test directory created below is removed.
(async () => {
	const post = async (url, body = {}) => (await fetch(url, {
		method: "POST", headers: {"Content-Type": "application/json"}, body: JSON.stringify(body),
	})).json();
	const check = (ok, label) => { if (!ok) throw Error(label); };
	const {writablePath, running} = await post("/status");
	check(writablePath && !running.running, "Start an idle local engine");
	const sep = writablePath.includes("\\") ? "\\" : "/";
	const parent = writablePath + sep + "ProjectCreationTest-" + crypto.randomUUID();
	check((await post("/new", {path: parent, folder: true, content: ""})).success, "Create test directory");
	const create = (name, kind) => post("/project/create", {parent, name, kind});
	try {
		for (const name of ["..", ".", "a/b", "a\\b", "node_modules", "CON", "trailing.", ""]) {
			check(!(await create(name, "Lua")).success, "Invalid name accepted " + name);
		}
		check(!(await create("Unknown", "unknown")).success, "Invalid kind accepted");
		for (const [kind, entry] of Object.entries({
			TypeScript: "init.ts", TSX: "init.tsx", Lua: "init.lua", YueScript: "init.yue",
			Teal: "init.tl", "Godot 2D": "init.ts", "Godot 3D": "init.ts", Wa: "src/main.wa",
		})) {
			const result = await create(kind, kind);
			check(result.success && !result.message, kind + " " + result.message);
			const root = parent + sep + kind;
			check(result.root === root && result.entryFile === root + sep + entry.replace("/", sep), kind + " paths");
			const files = kind.startsWith("Godot") ? [entry, "project.godot", "main.tscn"]
				: kind === "Wa" ? [entry, "wa.mod", "init.wasm"] : [entry];
			for (const file of files) {
				const stat = await post("/stat", {path: root + sep + file.replace("/", sep)});
				check(stat.success && stat.size > 0, kind + " missing " + file);
			}
			check((await create(kind, "Lua")).message === "TargetExisted", kind + " duplicate");
		}
		return "Passed 8 project templates, invalid names, unknown type and duplicate checks";
	} finally {
		check((await post("/delete", {path: parent})).success, "Remove " + parent);
	}
})()
