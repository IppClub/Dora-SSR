local CLI = Dora.CLI
local json = require("json")

local defaultHost = "127.0.0.1"
local defaultPort = 8866
local defaultTimeout = 30

local apiFiles = {
	["BlocklyGen.d.ts"] = true,
	["flow.d.ts"] = true,
	["Config.d.ts"] = true,
	["Dora.d.ts"] = true,
	["DoraX.d.ts"] = true,
	["es6-subset.d.ts"] = true,
	["ImGui.d.ts"] = true,
	["InputManager.d.ts"] = true,
	["jsx.d.ts"] = true,
	["lua.d.ts"] = true,
	["nvg.d.ts"] = true,
	["Platformer.d.ts"] = true,
	["PlatformerX.d.ts"] = true,
	["YarnRunner.d.ts"] = true,
	["Button.d.ts"] = true,
	["CircleButton.d.ts"] = true,
	["Ruler.d.ts"] = true,
	["ScrollArea.d.ts"] = true,
	["Circle.d.ts"] = true,
	["LineRect.d.ts"] = true,
	["Rectangle.d.ts"] = true,
	["Star.d.ts"] = true,
	["Utils.d.ts"] = true,
	["tic80.d.ts"] = true,
	["bit32.d.ts"] = true,
	["socket.d.ts"] = true,
	["socket.http.d.ts"] = true,
	["socket.url.d.ts"] = true,
	["socket.ftp.d.ts"] = true,
	["socket.smtp.d.ts"] = true,
	["ssl.https.d.ts"] = true,
	["ltn12.d.ts"] = true,
	["mime.d.ts"] = true,
}

local commandError = {
	__tostring = function(err) return err.message end,
}

local function fail(message, code)
	if getmetatable(message) == commandError then error(message, 0) end
	error(setmetatable({message = tostring(message), code = code or "CLI_ERROR"}, commandError), 0)
end

local function errorCode(err)
	return getmetatable(err) == commandError and err.code or "CLI_ERROR"
end

local function invalidArgument(message)
	fail(message, "INVALID_ARGUMENT")
end

local function printText(options, message)
	if not options.json then print(message) end
end

local helpText = [[
Usage: dora cli <command> [options]

Commands:
	agent status
	agent reload
	agent preview [-p project] [--entry init.lua] [--capture-at 0.5,2] [--queue-timeout 30]
	agent command [-p project] --input request.json
	agent log [-n lines]
	ts install [-p project] [-l zh-Hans|en]
	wa install [-p project]
	build [-p project] [-f file] [--lang all|ts|yue|tl|xml|wa|yarn]
	run [-p project] [--entry init.lua]
	buildrun [-p project] [-f file] [--lang ...] [--entry init.lua]
	debug <start|status|break|stack|variables|continue|stop> [options]
	export <windows|android|html|http> [-p project] [-o output]
	stop
	status [-p project]
	doctor [-p project] [--fix]
	log [-n lines]
	doc search <pattern> [-l zh-Hans|en] [--source api|tutorial] [--lang ts|tsx|lua|yue|tl|wa] [-n limit]
	doc read <file> [-l zh-Hans|en] [--start line] [--end line]
	rust build [-p project]
	rust run <target-path> [-p project]
	rust upload <target-path> [-p project] [--run]

Connection options: --host, --port, --timeout
JSON output: --json on build, buildrun, run, debug, stop, status, log, and export

Recursive builds honor .dora-no-build. An empty file or comments alone skip
the entire directory. Relative paths on separate lines skip those entries.
]]

local function agentHelp()
	print([[
Usage: dora cli agent <command> [options]

Commands:
	status
	reload
	preview [-p project] [--entry init.lua] [--capture-at 0.5,2] [--queue-timeout 30]
	command [-p project] --input request.json
	log [-n lines]

The command request is a JSON object with mode lua or git and the corresponding code or command.
Agent commands always emit one JSON object on stdout. Diagnostics are written to stderr.
]])
end

local function agentCommandHelp()
	print([[
Usage: dora cli agent command [-p project] --input request.json

The request must be a JSON object using one of these forms:
  {"mode":"lua","code":"print(App.platform)","timeoutSeconds":30}
  {"mode":"git","command":"status","cwd":".","timeoutSeconds":600}

The command emits one JSON object on stdout. Diagnostics are written to stderr.
]])
end

local function isHelpArg(arg)
	return arg == "-h" or arg == "--help"
end

local exportHelpText = [[
Usage: dora cli export <windows|android|html|http> [-p project] [-o output] [--json]

Export a built project through the running local Dora service.
Without -o or --output, write to the project's .dora/export directory.
Android and Web packages are built by the local Dora engine.

Android options:
  --package-name <id>       Required Android package name
  --title <name>            Game title (defaults to the project folder name)
  --version-name <version>  Display version (default: 1.0.0)
  --version-code <integer>  Android version code (default: 1)
  --key <file.p12>          Sign with an existing PKCS#12 key
  --new-key <file.p12>      Generate and save a PKCS#12 signing key

Set DORA_ANDROID_KEY_PASSWORD and choose exactly one signing key option.
Connection options: --host (loopback only), --port, --timeout (default: 600)
]]

local function toolchainHelp(kind, action)
	if kind == "ts" then
		if action == "install" then
			print([[
Usage: dora cli ts install [-p project] [-l zh-Hans|en]

Install or update Dora TypeScript API definitions.
]])
		else
			print([[
Usage: dora cli ts <command> [options]

Commands:
	install [-p project] [-l zh-Hans|en]
]])
		end
	elseif kind == "wa" then
		if action == "install" then
			print([[
Usage: dora cli wa install [-p project]

Install or update Dora Wa project files and vendor/dora.
]])
		else
			print([[
Usage: dora cli wa <command> [options]

Commands:
	install [-p project]
]])
		end
	elseif kind == "rust" then
		if action == "build" then
			print([[
Usage: dora cli rust build [-p project]

Build a Rust WASM project.
]])
		elseif action == "run" then
			print([[
Usage: dora cli rust run <target-path> [-p project]

Build, upload, and run a Rust WASM project.
]])
		elseif action == "upload" then
			print([[
Usage: dora cli rust upload <target-path> [-p project] [--run]

Upload an already-built Rust WASM file, optionally running it.
]])
		else
			print([[
Usage: dora cli rust <command> [options]

Commands:
	build [-p project]
	run <target-path> [-p project]
	upload <target-path> [-p project] [--run]
]])
		end
	else
		help()
	end
end

local function docHelp(action)
	if action == "search" then
		print([[
Usage: dora cli doc search <pattern> [-l zh-Hans|en] [--source dora-api|dora-tutorial|love-api|tic80-api] [--lang ts|tsx|lua|yue|tl|wa] [-n limit]

Search one Dora, LÖVE, or TIC-80 documentation set.
Use | inside pattern to search alternatives.
]])
	elseif action == "read" then
		print([[
Usage: dora cli doc read <file> [-l zh-Hans|en] [--start line] [--end line]

Read a Dora SSR doc file returned by doc search.
]])
	else
		print([[
Usage: dora cli doc <command> [options]

Commands:
	search <pattern> [-l zh-Hans|en] [--source dora-api|dora-tutorial|love-api|tic80-api] [--lang ts|tsx|lua|yue|tl|wa] [-n limit]
	read <file> [-l zh-Hans|en] [--start line] [--end line]
]])
	end
end

local function pathJoin(...)
	local parts = {...}
	local out = {}
	for _, part in ipairs(parts) do
		part = tostring(part):gsub("\\", "/")
		if part ~= "" then
			if #out == 0 then
				out[#out + 1] = part:gsub("/+$", "")
			else
				out[#out + 1] = part:gsub("^/+", ""):gsub("/+$", "")
			end
		end
	end
	return table.concat(out, "/")
end

local function filename(path)
	return (path:gsub("\\", "/"):match("([^/]+)$") or path)
end

local function stem(path)
	return (filename(path):match("(.+)%.[^%.]+$") or filename(path))
end

local function dirname(path)
	return (path:gsub("\\", "/"):match("^(.*)/[^/]*$") or "")
end

local function extension(path)
	return (filename(path):match("%.([^%.]+)$") or ""):lower()
end

local function startsWith(text, prefix)
	return text:sub(1, #prefix) == prefix
end

local function isAbs(path)
	return path:match("^/") or path:match("^%a:[/\\]")
end

local function resolve(project, target)
	if not target or target == "" then
		return CLI.absolute(project)
	end
	if isAbs(target) then
		return CLI.absolute(target)
	end
	return CLI.absolute(pathJoin(project, target))
end

local function assetRoot()
	return dirname(dirname(dirname(CLI.scriptPath)))
end

local function relativeToRoot(path, root)
	if not root or root == "" then
		return nil
	end
	local fullPath = CLI.absolute(path):gsub("\\", "/"):gsub("/+$", "")
	local fullRoot = CLI.absolute(root):gsub("\\", "/"):gsub("/+$", "")
	if fullPath == fullRoot then
		return ""
	end
	local prefix = fullRoot .. "/"
	if startsWith(fullPath, prefix) then
		return fullPath:sub(#prefix + 1)
	end
	return nil
end

local function serverPath(path)
	local roots = {}
	if Content then
		roots[#roots + 1] = Content.assetPath
		roots[#roots + 1] = Content.writablePath
	end
	roots[#roots + 1] = assetRoot()
	for _, root in ipairs(roots) do
		local relative = relativeToRoot(path, root)
		if relative ~= nil then
			return relative
		end
	end
	return CLI.absolute(path):gsub("\\", "/")
end

local function parseNumber(value, fallback)
	value = tonumber(value)
	if value == nil then
		return fallback
	end
	return value
end

local function parseNumberList(value, option)
	local result = {}
	for part in tostring(value):gmatch("[^,]+") do
		local number = tonumber(part)
		if number == nil then invalidArgument(option .. " expects comma-separated numbers") end
		result[#result + 1] = number
	end
	if #result == 0 then invalidArgument(option .. " expects at least one number") end
	return result
end

local valueOptions = {
	["-p"] = "project", ["--project"] = "project",
	["--host"] = "host",
	["--port"] = "port",
	["--timeout"] = "timeout",
	["-n"] = "logLines",
	["-l"] = "language", ["--language"] = "language",
	["--entry"] = "entry",
	["-f"] = "files", ["--file"] = "files",
	["--lang"] = "lang",
	["--source"] = "docType", ["--doc-source"] = "docType",
	["--code"] = "docCode",
	["--start"] = "startLine", ["--start-line"] = "startLine",
	["--end"] = "endLine", ["--end-line"] = "endLine",
	["--capture-at"] = "captureAtSeconds",
	["--queue-timeout"] = "queueTimeoutSeconds",
	["--input"] = "commandInput",
}

local flagOptions = {
	["--json"] = "json",
	["--run"] = "runAfterUpload",
	["--fix"] = "fix",
}

local numberOptions = {
	port = true,
	timeout = true,
	logLines = true,
	startLine = true,
	endLine = true,
	queueTimeoutSeconds = true,
}

local function valueOption(arg, extra)
	return valueOptions[arg] or (extra and extra[arg])
end

local function hasOptionValue(args, index, extra)
	local value = args[index + 1]
	return value ~= nil and not (valueOption(value, extra) or flagOptions[value] or isHelpArg(value))
end

local function parseOptionsExact(args, index, extra)
	local configuredTimeout = tonumber(CLI.env("DORA_TIMEOUT", ""))
	local options = {
		host = CLI.env("DORA_HOST", defaultHost),
		port = parseNumber(CLI.env("DORA_PORT", tostring(defaultPort)), defaultPort),
		timeout = configuredTimeout or defaultTimeout,
		timeoutProvided = configuredTimeout ~= nil,
		project = CLI.absolute(CLI.env("DORA_PROJECT", CLI.cwd())),
		language = "zh-Hans",
		languageProvided = false,
		entry = "init.lua",
		lang = "all",
		langProvided = false,
		docType = "dora-api",
		docCode = nil,
		json = false,
		captureAtSeconds = {0.5},
		queueTimeoutSeconds = 30,
		commandInput = nil,
		startLine = nil,
		endLine = nil,
		files = {},
		runAfterUpload = false,
		fix = false,
	}
	while index <= #args do
		local arg = args[index]
		local key = valueOption(arg, extra)
		if key then
			if not hasOptionValue(args, index, extra) then invalidArgument(arg .. " expects a value") end
			local value = args[index + 1]
			if numberOptions[key] then
				value = tonumber(value) or invalidArgument(arg .. " expects a number")
			elseif key == "project" then
				value = CLI.absolute(value)
			elseif key == "captureAtSeconds" then
				value = parseNumberList(value, arg)
			end
			if key == "files" then
				options.files[#options.files + 1] = value
			else
				options[key] = value
			end
			if key == "language" or key == "timeout" then
				options[key .. "Provided"] = true
			end
			index = index + 2
		elseif flagOptions[arg] then
			options[flagOptions[arg]] = true
			index = index + 1
		else
			invalidArgument("Unexpected argument: " .. tostring(arg))
		end
	end
	return options
end

-- Discover the output mode before parsing so usage errors follow the same contract.
local function wantsJson(args, index, extra)
	while index <= #args do
		local arg = args[index]
		if arg == "--json" then return true end
		index = index + ((valueOption(arg, extra) and hasOptionValue(args, index, extra)) and 2 or 1)
	end
	return false
end

local function ensureProject(options)
	if not CLI.exists(options.project) then
		fail("Project directory does not exist: " .. options.project, "INVALID_PROJECT")
	end
	if not CLI.isDir(options.project) then
		fail("Project path is not a directory: " .. options.project, "INVALID_PROJECT")
	end
	return options.project
end

local function findProjectRoot(start, isDir)
	local dir = CLI.absolute(isDir and start or dirname(start)):gsub("\\", "/"):gsub("/+$", "")
	while dir and dir ~= "" do
		for _, entry in ipairs(CLI.listDir(dir)) do
			if entry.isFile and stem(entry.name):lower() == "init" then
				return dir
			end
		end
		local parent = dirname(dir)
		if not parent or parent == "" or parent == dir then
			break
		end
		dir = parent
	end
	return nil
end

local function projectRootFor(project, target, targetIsDir)
	return findProjectRoot(target, targetIsDir) or findProjectRoot(project, true) or project
end

local function typescriptRootFor(project, target, targetIsDir)
	local builtinLibRoot = pathJoin(assetRoot(), "Script", "Lib")
	if relativeToRoot(target, builtinLibRoot) ~= nil then
		return builtinLibRoot
	end
	return projectRootFor(project, target, targetIsDir)
end

local function baseUrl(options)
	return "http://" .. options.host .. ":" .. tostring(options.port)
end

local function isLocalHost(host)
	return host == "127.0.0.1" or host == "localhost" or host == "::1"
end

local function tryPostJson(options, path, data, timeout)
	local body = json.encode(data or {})
	local res = CLI.http("POST", baseUrl(options) .. path, {["Content-Type"] = "application/json", ["Sec-Fetch-Site"] = "same-origin"}, body, timeout or options.timeout)
	if res.netStatus ~= 0 or res.statusCode < 200 or res.statusCode >= 300 then
		local code = (res.netStatus ~= 0) and "DORA_SERVICE_UNAVAILABLE" or "HTTP_ERROR"
		return nil, ("Request failed: %s%s (network=%s, http=%d)"):format(baseUrl(options), path, res.netStatusName, res.statusCode), code
	end
	local ok, decoded, err = pcall(json.decode, res.body)
	if not ok or type(decoded) ~= "table" then
		local message = ok and (err or "expected an object") or decoded
		return nil, "Invalid JSON response from " .. path .. ": " .. tostring(message), "INVALID_RESPONSE"
	end
	return decoded
end

local function postJson(options, path, data, timeout)
	local decoded, err, code = tryPostJson(options, path, data, timeout)
	if decoded == nil then fail(err, code) end
	return decoded
end

local function expectSuccess(doc, prefix, code)
	if type(doc.success) ~= "boolean" then
		fail(prefix .. " Invalid service response.", "INVALID_RESPONSE")
	end
	if not doc.success then
		fail(prefix .. " " .. tostring(doc.message or doc.err or "Unknown error."), code)
	end
end

local function buildableSource(path, kind)
	if kind == "tl" then
		return not filename(path):find("%.d%.tl$")
	end
	if kind == "ts" then
		return not filename(path):find("%.d%.ts$")
	end
	return true
end

local function buildFileKinds(lang)
	if lang == "all" then
		return {"ts", "tsx", "yue", "tl", "xml", "wa", "yarn"}
	elseif lang == "ts" then
		return {"ts", "tsx"}
	elseif lang == "yue" or lang == "tl" or lang == "xml" or lang == "wa" or lang == "yarn" then
		return {lang}
	else
		invalidArgument("Unsupported build language: " .. tostring(lang))
	end
end

local function inferBuildKind(project, target)
	if target and target ~= "" then
		local ext = extension(target)
		if ext == "ts" or ext == "tsx" then return "ts" end
		if ext == "yue" or ext == "tl" or ext == "xml" or ext == "wa" or ext == "yarn" then return ext end
		fail("Cannot infer build language from file extension: " .. target, "INVALID_TARGET")
	end
	return "all"
end

local function buildTs(options, project, target, files)
	local buildTarget = resolve(project, target or "")
	local isDirectory = CLI.isDir(buildTarget)
	local timeout = not options.timeoutProvided and isDirectory and 300 or options.timeout
	printText(options, "Compiling Dora SSR TypeScript project: " .. buildTarget)
	local doc = postJson(options, "/ts/build", {
		path = buildTarget:gsub("\\", "/"),
		projectRoot = (files and project or typescriptRootFor(project, buildTarget, isDirectory)):gsub("\\", "/"),
		files = files,
	}, timeout)
	if type(doc.messages) == "table" then
		for _, item in ipairs(doc.messages) do
			if type(item) ~= "table" then fail("Invalid TypeScript diagnostics.", "INVALID_RESPONSE") end
			if options.buildResult then
				local diagnostics = options.buildResult.diagnostics
				diagnostics[#diagnostics + 1] = item
			end
			if item.success and item.file then
				printText(options, "[info] " .. item.file .. " built.")
			elseif item.message then
				printText(options, "[error] " .. item.message)
			end
		end
	end
	expectSuccess(doc, "Compilation failed.", "BUILD_FAILED")
	printText(options, "Compilation complete.")
end

local function buildScriptFile(options, project, kind, target)
	local defaults = {yue = "init.yue", tl = "init.tl", xml = "init.xml"}
	local source = resolve(project, target and target ~= "" and target or defaults[kind])
	if extension(source) ~= kind then
		fail(("%s build expects a .%s file: %s"):format(kind, kind, source), "INVALID_TARGET")
	end
	if not buildableSource(source, kind) then
		fail(("%s build does not accept definition files: %s"):format(kind, source))
	end
	printText(options, "Compiling Dora SSR " .. kind .. " file: " .. source)
	local doc = postJson(options, "/build", {
		path = serverPath(source),
		projectRoot = projectRootFor(project, source, false):gsub("\\", "/"),
	})
	expectSuccess(doc, "Compilation failed.", "BUILD_FAILED")
	printText(options, "Compilation complete.")
end

local function updateWaVendor(options, project)
	print("Updating Wa vendor/dora from engine template...")
	local doc = postJson(options, "/wa/update_dora", {path = project})
	expectSuccess(doc, "Failed to update Wa vendor/dora.")
	print("Wa vendor/dora updated.")
end

local function buildWa(options, project, target)
	local buildTarget = resolve(project, target or "")
	printText(options, "Compiling Dora SSR Wa project: " .. buildTarget)
	local doc = postJson(options, "/build", {path = buildTarget:gsub("\\", "/")})
	expectSuccess(doc, "Compilation failed.", "BUILD_FAILED")
	printText(options, "Compilation complete.")
end

local function checkYarn(options, project, target)
	local source = resolve(project, target or "")
	if extension(source) ~= "yarn" then
		fail("Yarn check expects a .yarn file: " .. source, "INVALID_TARGET")
	end
	local content, err = CLI.readFile(source)
	if content == nil then fail(err, "BUILD_FAILED") end
	printText(options, "Checking Dora SSR Yarn file: " .. source)
	local doc = postJson(options, "/yarn/check-file", {code = content})
	if type(doc) ~= "table" or doc.success ~= true then
		local parts = {source}
		if doc and doc.node then parts[#parts + 1] = "node " .. tostring(doc.node) end
		if doc and doc.line then
			local location = "line " .. tostring(doc.line)
			if doc.column then location = location .. ", column " .. tostring(doc.column) end
			parts[#parts + 1] = location
		end
		local message = doc and (doc.message or doc.err) or "Unknown error."
		fail("Yarn check failed: " .. table.concat(parts, ": ") .. ": " .. tostring(message), "BUILD_FAILED")
	end
	printText(options, "Yarn check complete.")
end

local function isWaProject(project)
	return CLI.exists(pathJoin(project, "wa.mod"))
end

local function waMod()
	return [[name = "init"
pkgpath = "dora_wa"
target = "wasi"
]]
end

local function waMain()
	return [[import "dora"

func init {
	sprite := dora.NewSpriteWithTexture(dora.Nvg.GetDoraSsr(1.0))
	sprite.SetWidth(400)
	sprite.SetHeight(400)

	root := dora.NewNode()
	root.AddChild(sprite.Node)
	root.OnTapBegan(func(touch: dora.Touch) {
		sprite.PerformDef(dora.ActionDefMoveTo(
			1.0,
			sprite.GetPosition(),
			touch.GetLocation(),
			dora.EaseOutBack,
		), false)
	})
}
]]
end

local function writeNewFile(path, content)
	if CLI.exists(path) then
		fail("File already exists: " .. path)
	end
	CLI.writeFile(path, content)
end

local function initWaProject(options, project)
	if CLI.exists(project) and not CLI.isDir(project) then
		fail("Project path is not a directory: " .. project)
	end
	local isNewProject = not CLI.exists(project)
	CLI.mkdirs(project)
	CLI.mkdirs(pathJoin(project, "src"))
	if isNewProject then
		writeNewFile(pathJoin(project, "wa.mod"), waMod())
		writeNewFile(pathJoin(project, "src/main.wa"), waMain())
		print("Wa project initialized in " .. project .. ".")
	elseif not CLI.exists(pathJoin(project, "wa.mod")) then
		writeNewFile(pathJoin(project, "wa.mod"), waMod())
		if not CLI.exists(pathJoin(project, "src/main.wa")) then
			writeNewFile(pathJoin(project, "src/main.wa"), waMain())
		end
		print("Wa module file written to " .. pathJoin(project, "wa.mod") .. ".")
	end
	updateWaVendor(options, project)
end

local function buildOne(options, project, kind, target)
	if kind == "ts" then
		buildTs(options, project, target)
	elseif kind == "wa" then
		buildWa(options, project, target)
	elseif kind == "yarn" then
		checkYarn(options, project, target)
	elseif kind == "yue" or kind == "tl" or kind == "xml" then
		buildScriptFile(options, project, kind, target)
	else
		invalidArgument("Unsupported build language: " .. tostring(kind))
	end
end

local function attemptBuild(options, target, build, ...)
	local result = options.buildResult
	result.attempted = result.attempted + 1
	result.skipped = false
	local ok, err = pcall(build, options, ...)
	if not ok then
		local diagnostics = result.diagnostics
		diagnostics[#diagnostics + 1] = {success = false, file = target, code = errorCode(err), message = tostring(err)}
		result.failed = result.failed + 1
	end
	return ok, err
end

local function buildDirectory(options, project, directory)
	local kinds = {}
	for _, kind in ipairs(buildFileKinds(options.lang)) do kinds[kind] = true end
	local plan = postJson(options, "/build/plan", {path = directory:gsub("\\", "/"), mode = "cli"})
	expectSuccess(plan, "Could not plan directory build.", "BUILD_FAILED")
	if type(plan.units) ~= "table" then fail("Invalid build plan response.", "INVALID_RESPONSE") end
	local result = options.buildResult
	local attempted, failed = result.attempted, result.failed
	local firstErrorCode
	local function attempt(target, build, ...)
		local ok, err = attemptBuild(options, target, build, ...)
		if not ok then
			firstErrorCode = firstErrorCode or errorCode(err)
			if not options.json then io.stderr:write(tostring(err) .. "\n") end
		end
	end
	for _, unit in ipairs(plan.units) do
		if type(unit) ~= "table" or type(unit.files) ~= "table" then
			fail("Invalid build plan unit.", "INVALID_RESPONSE")
		end
		local root = unit.projectRoot or project
		local tsFiles, waTarget = {}, nil
		if unit.godot and options.lang == "all" then
			attempt(unit.godot, function()
				expectSuccess(postJson(options, "/godot/project", {path = unit.godot, build = true}), "Godot build failed.", "BUILD_FAILED")
			end)
		end
		for _, file in ipairs(unit.files) do
			local kind = extension(file)
			if kinds[kind] and buildableSource(file, kind == "tsx" and "ts" or kind) then
				if kind == "wa" and unit.projectRoot then
					waTarget = waTarget or file
				elseif unit.projectRoot and (kind == "ts" or kind == "tsx") then
					tsFiles[#tsFiles + 1] = file:gsub("\\", "/")
				else
					attempt(file, buildOne, root, inferBuildKind(root, file), file)
				end
			end
		end
		if waTarget then attempt(waTarget, buildWa, root, waTarget) end
		if #tsFiles > 0 then attempt(root, buildTs, root, root, tsFiles) end
	end
	if result.attempted == attempted then printText(options, "No supported source files found for --lang " .. tostring(options.lang) .. ".") end
	local failures = result.failed - failed
	if failures > 0 then fail(tostring(failures) .. " build target(s) failed.", firstErrorCode) end
end

local function runBuild(options)
	local project = ensureProject(options)
	buildFileKinds(options.lang)
	if #options.files > 0 then
		for _, target in ipairs(options.files) do
			if target == "" then invalidArgument("--file expects a path") end
			target = resolve(project, target)
			if CLI.isDir(target) then
				buildDirectory(options, project, target)
			else
				if isLocalHost(options.host) and not CLI.isFile(target) then
					fail("Build file does not exist: " .. target, "INVALID_TARGET")
				end
				local kind = options.lang == "all" and inferBuildKind(project, target) or options.lang
				if not buildableSource(target, kind) then fail("Cannot build definition file: " .. target, "INVALID_TARGET") end
				if kind == "ts" and extension(target) ~= "ts" and extension(target) ~= "tsx" then
					fail("TypeScript build expects a .ts or .tsx file: " .. target, "INVALID_TARGET")
				end
				if kind == "wa" and extension(target) ~= "wa" then fail("Wa build expects a .wa file: " .. target, "INVALID_TARGET") end
				local ok, err = attemptBuild(options, target, buildOne, project, kind, target)
				if not ok then error(err, 0) end
			end
		end
	else
		buildDirectory(options, project, project)
	end
	options.buildResult.skipped = options.buildResult.attempted == 0
	return options.buildResult
end

local findLatestWasm
local runLocalFile

local function runProject(options)
	local project = ensureProject(options)
	local asProject = options.entry == "init.lua"
	if asProject and isWaProject(project) then
		if options.buildResult then
			local ok, err = attemptBuild(options, project, buildWa, project)
			if not ok then error(err, 0) end
		else
			buildWa(options, project)
		end
		return runLocalFile(options, findLatestWasm("wa", project, options.json))
	end
	local runFile = asProject and pathJoin(project, "__dora_project_root_search__.lua") or resolve(project, options.entry)
	local doc = postJson(options, "/run", {
		file = runFile:gsub("\\", "/"),
		asProj = asProject,
		projectRoot = projectRootFor(project, runFile, false):gsub("\\", "/"),
	}, options.timeoutProvided and options.timeout or 120)
	expectSuccess(doc, "Failed to run project at " .. project .. ".", "RUN_FAILED")
	local target = doc.target or options.entry
	printText(options, "Start running " .. tostring(target) .. "...")
	return {target = target}
end

local function runBuildRun(options)
	local project = ensureProject(options)
	if not (options.entry == "init.lua" and #options.files == 0 and options.lang == "all" and isWaProject(project)) then
		runBuild(options)
	end
	return {build = options.buildResult, run = runProject(options)}
end

local function stopProject(options)
	local doc = postJson(options, "/stop", {})
	if type(doc.success) ~= "boolean" then fail("Invalid stop response.", "INVALID_RESPONSE") end
	if not doc.success and (doc.message or doc.err) then
		expectSuccess(doc, "Stop failed.", "STOP_FAILED")
	end
	printText(options, doc.success and "Stopped running." or "No running project.")
	return {stopped = doc.success}
end

local exportOptions = {
	["-o"] = "output",
	["--output"] = "output",
	["--package-name"] = "packageName",
	["--title"] = "title",
	["--version-name"] = "versionName",
	["--version-code"] = "versionCode",
	["--key"] = "key",
	["--new-key"] = "newKey",
}

local function androidExportJob(options, project)
	local id = options.packageName or ""
	if #id > 200 or not id:find(".", 1, true) or id:find("..", 1, true) or id:sub(-1) == "." then
		invalidArgument("--package-name expects an Android package name such as org.example.game")
	end
	for part in (id .. "."):gmatch("(.-)%.") do
		if not part:match("^[A-Za-z][A-Za-z0-9_]*$") then invalidArgument("Invalid Android package name: " .. id) end
	end
	local title = (options.title or filename(project)):match("^%s*(.-)%s*$")
	local versionName = (options.versionName or "1.0.0"):match("^%s*(.-)%s*$")
	if title == "" or versionName == "" then invalidArgument("Android title and display version cannot be empty") end
	local code = options.versionCode or "1"
	if not code:match("^[1-9][0-9]*$") or tonumber(code) > 2147483647 then
		invalidArgument("--version-code expects an integer from 1 to 2147483647")
	end
	if (options.key == nil) == (options.newKey == nil) then invalidArgument("Specify exactly one of --key and --new-key") end
	local password = CLI.env("DORA_ANDROID_KEY_PASSWORD", "")
	if password == "" then invalidArgument("Set DORA_ANDROID_KEY_PASSWORD to the PKCS#12 signing password") end
	local key = options.key and CLI.absolute(options.key)
	local newKey = options.newKey and CLI.absolute(options.newKey)
	if key and not CLI.isFile(key) then invalidArgument("Signing key does not exist: " .. key) end
	if newKey and CLI.exists(newKey) then invalidArgument("Signing key already exists: " .. newKey) end
	local encoded
	if key then
		local file <close> = assert(io.open(key, "rb"))
		local bytes = file:read(1024 * 1024 + 1)
		if not bytes or #bytes > 1024 * 1024 then invalidArgument("Invalid or oversized PKCS#12 signing key") end
		encoded = require("mime").b64(bytes)
	end
	local signing = {game = {packageName = id, title = title, versionName = versionName, versionCode = tonumber(code)}, password = password, key = encoded}
	return signing, newKey, key
end

local function copyExportArchive(archive, output, stage)
	local created, mkdirError = CLI.mkdirs(dirname(output))
	if not created then fail(mkdirError, "EXPORT_FAILED") end
	local temporary = pathJoin(dirname(output), ".dora-export-" .. filename(stage) .. ".tmp")
	local ok, err = pcall(function()
		local source <close> = assert(io.open(archive, "rb"))
		local target <close> = assert(io.open(temporary, "wb"))
		while true do
			local bytes, readError = source:read(1024 * 1024)
			if not bytes then
				if readError then fail(readError, "EXPORT_FAILED") end
				break
			end
			assert(target:write(bytes))
		end
		assert(target:flush())
	end)
	if ok and CLI.exists(output) then ok, err = false, "Output already exists: " .. output end
	if ok then ok, err = os.rename(temporary, output) end
	if not ok then
		os.remove(temporary)
		fail(err, "EXPORT_FAILED")
	end
end

local function runExport(options, format)
	if not format then invalidArgument("Missing export format.") end
	local web = format == "html" or format == "http"
	if not web and format ~= "windows" and format ~= "android" then invalidArgument("Unsupported export format: " .. format) end
	if not isLocalHost(options.host) then invalidArgument("Export requires a local Dora service") end
	local project = ensureProject(options)
	local signing, newKey, key
	if format == "android" then
		signing, newKey, key = androidExportJob(options, project)
	elseif options.packageName or options.title or options.versionName or options.versionCode or options.key or options.newKey then
		invalidArgument("Package name, title, version and signing options apply to Android exports")
	end
	if options.output and options.output == "" then invalidArgument("--output expects a file path") end
	local output = options.output and CLI.absolute(options.output)
	if output and CLI.exists(output) then fail("Output already exists: " .. output, "EXPORT_FAILED") end
	if output and (output == key or output == newKey) then invalidArgument("The APK and signing key must use different paths") end
	local status = postJson(options, "/status", {})
	expectSuccess(status, "Could not read the Dora workspace.", "EXPORT_FAILED")
	if type(status.writablePath) ~= "string" or status.writablePath == "" then
		fail("The local Dora service did not return a writable path.", "INVALID_RESPONSE")
	end
	if not output and format ~= "windows" then
		local name = signing and (signing.game.packageName .. "-" .. signing.game.versionCode .. ".apk")
			or (filename(project) .. "-web-" .. format .. ".zip")
		output = pathJoin(project, ".dora", "export", name)
	end
	if output and output == newKey then invalidArgument("The APK and signing key must use different paths") end
	if output and CLI.exists(output) then fail("Output already exists: " .. output, "EXPORT_FAILED") end
	local result = postJson(options, signing and "/native-game/sign" or "/native-game/export",
		{path = project, format = format, android = signing, mode = "cli"}, options.timeoutProvided and options.timeout or 600)
	expectSuccess(result, "Export failed.", "EXPORT_FAILED")
	local stage = type(result.archive) == "string" and dirname(result.archive)
	local stagePath = stage and relativeToRoot(stage, status.writablePath)
	if not stagePath or not stagePath:match("^%.download/native%-%x+$") then fail("The local Dora service did not return an export archive", "INVALID_RESPONSE") end
	local ok, err = pcall(function()
		output = output or pathJoin(project, ".dora", "export", filename(result.archive))
		if CLI.exists(output) then fail("Output already exists: " .. output, "EXPORT_FAILED") end
		if newKey then
			if not result.signingKey then fail("Dora did not generate the APK signing key", "INVALID_RESPONSE") end
			assert(require("dora.game_package").writeKey(newKey, result.signingKey))
			printText(options, "Signing key saved to " .. newKey)
		end
		copyExportArchive(result.archive, output, stage)
	end)
	pcall(tryPostJson, options, "/delete", {path = stage})
	if not ok then fail(err, "EXPORT_FAILED") end
	printText(options, "Exported " .. output)
	return {format = format, output = output, signingKeyPath = newKey}
end

local function shellQuote(value)
	value = tostring(value)
	if package.config:sub(1, 1) == "\\" then
		return '"' .. value:gsub('"', '\\"') .. '"'
	end
	return "'" .. value:gsub("'", "'\\''") .. "'"
end

local function appBundlePath(executable)
	local path = executable:gsub("\\", "/")
	local app = path:match("^(.-%.app)/Contents/MacOS/[^/]+$")
	return app
end

local function startNativeEngine()
	local executable = CLI.executablePath
	if not executable or executable == "" then
		fail("Cannot start native engine: CLI executable path is unavailable.")
	end
	local assets = assetRoot()
	local command
	if package.config:sub(1, 1) == "\\" then
		command = ("%s --asset %s"):format(shellQuote(executable), shellQuote(assets))
		return CLI.spawn(command, dirname(executable))
	elseif appBundlePath(executable) then
		command = ("open -n %s --args --asset %s"):format(shellQuote(appBundlePath(executable)), shellQuote(assets))
	else
		command = ("nohup %s --asset %s >/dev/null 2>&1 &"):format(shellQuote(executable), shellQuote(assets))
	end
	return CLI.system(command, dirname(executable))
end

local function waitOneSecond()
	if package.config:sub(1, 1) == "\\" then
		CLI.system("timeout /t 1 /nobreak >nul")
	else
		CLI.system("sleep 1")
	end
end

local function waitForStatus(options, seconds)
	for _ = 1, seconds do
		local doc = tryPostJson(options, "/status", {}, 1)
		if doc then return doc end
		waitOneSecond()
	end
	return nil
end

local function statusText(value)
	return value and "yes" or "no"
end

local function printDoctorField(name, value)
	print(name .. ": " .. tostring(value == nil and "unknown" or value))
end

local function initFilesIn(dir)
	local files = {}
	if not dir or dir == "" or not CLI.exists(dir) or not CLI.isDir(dir) then
		return files
	end
	for _, entry in ipairs(CLI.listDir(dir)) do
		if entry.isFile and stem(entry.name):lower() == "init" then
			files[#files + 1] = entry.name
		end
	end
	table.sort(files)
	return files
end

local function joinList(items)
	return #items > 0 and table.concat(items, ", ") or "no"
end

local function printDoctorCliContext(options)
	print("CLI:")
	printDoctorField("  Executable", CLI.executablePath)
	printDoctorField("  Script", CLI.scriptPath)
	printDoctorField("  CWD", CLI.cwd())
	printDoctorField("  CLI asset root", assetRoot())
	if Content and Content.assetPath then
		printDoctorField("  --asset", Content.assetPath)
	end
	printDoctorField("  Project option", options.project)
end

local function printDoctorProject(options)
	local project = options.project
	print("Project:")
	print("  Path exists: " .. statusText(CLI.exists(project)))
	print("  Is directory: " .. statusText(CLI.exists(project) and CLI.isDir(project)))
	if not CLI.exists(project) or not CLI.isDir(project) then
		return
	end
	local projectRoot = findProjectRoot(project, true)
	printDoctorField("  Project root", projectRoot or "not found")
	local root = projectRoot or project
	print("  Init files: " .. joinList(initFilesIn(root)))
	local scriptDir = pathJoin(root, "Script")
	print("  Script dir: " .. statusText(CLI.exists(scriptDir) and CLI.isDir(scriptDir)) .. " (" .. scriptDir .. ")")
	print("  wa.mod: " .. statusText(CLI.exists(pathJoin(root, "wa.mod"))))
	print("  tsconfig.json: " .. statusText(CLI.exists(pathJoin(root, "tsconfig.json"))))
	print("  API dir: " .. statusText(CLI.exists(pathJoin(root, "API")) and CLI.isDir(pathJoin(root, "API"))))
	local buildDir = pathJoin(root, ".build")
	if CLI.exists(buildDir) then
		print("  .build dir: " .. statusText(CLI.isDir(buildDir)) .. " (" .. buildDir .. ")")
	else
		print("  .build dir: no (" .. buildDir .. ")")
	end
end

local function runLog(options)
	local count = math.tointeger(options.logLines or 20)
	if not count or count < 1 then
		invalidArgument("-n expects a positive integer")
	end
	local doc = postJson(options, "/log", {count = count})
	expectSuccess(doc, "Log failed.", "LOG_FAILED")
	if type(doc.log) ~= "string" then fail("Invalid log response.", "INVALID_RESPONSE") end
	if not options.json then io.write(doc.log) end
	return {log = doc.log}
end

local function printAgentResult(doc)
	print(json.encode(doc))
	return type(doc) == "table" and doc.success == true and 0 or 1
end

local function requestAgentJson(options, path, body, timeout)
	local doc, err = tryPostJson(options, path, body, timeout)
	if doc == nil then
		return printAgentResult({
			success = false,
			code = "DORA_SERVICE_UNAVAILABLE",
			message = err,
		})
	end
	return printAgentResult(doc)
end

local function runAgentCommand(args)
	local action = args[2]
	if action == nil or isHelpArg(action) then
		agentHelp()
		return action == nil and 1 or 0
	end
	if action == "command" and isHelpArg(args[3]) and #args == 3 then
		agentCommandHelp()
		return 0
	end
	if (action == "reload" or action == "status") and isHelpArg(args[3]) and #args == 3 then
		agentHelp()
		return 0
	end
	local options = parseOptionsExact(args, 3)
	if action == "reload" then
		return requestAgentJson(options, "/agent/runtime/reload", {})
	elseif action == "status" then
		return requestAgentJson(options, "/agent/runtime/status", {})
	elseif action == "preview" then
		if not CLI.exists(options.project) or not CLI.isDir(options.project) then
			return printAgentResult({success = false, code = "INVALID_PROJECT", message = "Project directory does not exist: " .. options.project})
		end
		return requestAgentJson(options, "/agent/preview", {
			projectRoot = options.project,
			entry = options.entry,
			captureAtSeconds = options.captureAtSeconds,
			queueTimeoutSeconds = options.queueTimeoutSeconds,
		})
	elseif action == "command" then
		if not CLI.exists(options.project) or not CLI.isDir(options.project) then
			return printAgentResult({success = false, code = "INVALID_PROJECT", message = "Project directory does not exist: " .. options.project})
		end
		if not options.commandInput then
			return printAgentResult({success = false, code = "MISSING_COMMAND_INPUT", message = "command requires --input <request.json>"})
		end
		local inputPath = CLI.absolute(options.commandInput)
		if not CLI.exists(inputPath) or CLI.isDir(inputPath) then
			return printAgentResult({success = false, code = "INVALID_COMMAND_INPUT", message = "Command input file does not exist: " .. inputPath})
		end
		local content = CLI.readFile(inputPath)
		local body, decodeError = json.decode(content or "")
		if type(body) ~= "table" then
			return printAgentResult({success = false, code = "INVALID_COMMAND_INPUT", message = "Command input must be a JSON object: " .. tostring(decodeError)})
		end
		body.projectRoot = options.project
		local commandTimeout = tonumber(body.timeoutSeconds) or (body.mode == "git" and 600 or 30)
		local requestTimeout = math.max(options.timeout, math.min(1810, math.max(1, commandTimeout) + 10))
		return requestAgentJson(options, "/agent/command", body, requestTimeout)
	elseif action == "log" then
		local count = options.logLines or 20
		if count < 1 or count ~= math.floor(count) then
			return printAgentResult({success = false, code = "INVALID_LOG_COUNT", message = "-n expects a positive integer"})
		end
		return requestAgentJson(options, "/log", {count = count})
	end
	return printAgentResult({success = false, code = "UNKNOWN_AGENT_COMMAND", message = "Unsupported agent command: " .. tostring(action)})
end

local function docLanguage(options)
	if not options.languageProvided then
		return "en"
	end
	if options.language == "zh" then
		return "zh-Hans"
	end
	if options.language == "zh-Hans" or options.language == "en" then
		return options.language
	end
	fail("Unsupported doc language: " .. tostring(options.language))
end

local function docProgrammingLanguage(options)
	local language
	if options.docCode and options.docCode ~= "" then
		language = options.docCode
	elseif options.langProvided then
		language = options.lang
	else
		language = "ts"
	end
	if language == "teal" then
		return "tl"
	end
	if language == "ts" or language == "tsx" or language == "lua" or language == "yue" or language == "tl" or language == "wa" then
		return language
	end
	fail("Unsupported doc code language: " .. tostring(language))
end

local function docType(options)
	if options.docType == "dora-api" or options.docType == "dora-tutorial"
		or options.docType == "love-api" or options.docType == "tic80-api" then
		return options.docType
	end
	fail("Unsupported doc type: " .. tostring(options.docType))
end

local function printDocSearchResults(doc)
	local results = doc.results or {}
	if #results == 0 then
		print("No doc results found.")
		return
	end
	for i, item in ipairs(results) do
		local location = tostring(item.file or "")
		if item.line then
			location = location .. ":" .. tostring(item.line)
		end
		print(("%d. %s"):format(i, location))
		if item.content and item.content ~= "" then
			print("   " .. tostring(item.content):gsub("\n", "\n   "))
		end
	end
	if doc.truncated then
		print("Results truncated.")
	end
end

local function runDocCommand(args)
	local action = args[2]
	if not action or isHelpArg(action) then
		docHelp()
		return
	end
	if isHelpArg(args[3]) then
		docHelp(action)
		return
	end
	if action == "search" then
		local pattern = args[3] or fail("Missing search pattern.")
		local options = parseOptionsExact(args, 4)
		local limit = options.logLines or 10
		if limit < 1 or limit ~= math.floor(limit) then
			fail("-n expects a positive integer")
		end
		local doc = postJson(options, "/doc/search", {
			pattern = pattern,
			docLanguage = docLanguage(options),
			docType = docType(options),
			programmingLanguage = docProgrammingLanguage(options),
			limit = limit,
			includeContent = true,
			contentWindow = 100,
		})
		expectSuccess(doc, "Doc search failed.")
		if options.json then
			print(json.encode(doc))
		else
			printDocSearchResults(doc)
		end
	elseif action == "read" then
		local file = args[3] or fail("Missing doc file.")
		local options = parseOptionsExact(args, 4)
		local doc = postJson(options, "/doc/read", {
			file = file,
			docLanguage = docLanguage(options),
			startLine = options.startLine or 1,
			endLine = options.endLine or -1,
		})
		expectSuccess(doc, "Doc read failed.")
		if options.json then
			print(json.encode(doc))
		else
			io.write(tostring(doc.content or ""))
			if tostring(doc.content or ""):sub(-1) ~= "\n" then
				io.write("\n")
			end
		end
	else
		fail("Unsupported doc command: " .. tostring(action) .. ". Run Dora cli doc --help.")
	end
end

local function printServiceStatus(doc, diagnose)
	print("Dora SSR: " .. tostring(doc.version or "unknown") .. " on " .. tostring(doc.platform or "unknown"))
	print("Web IDE URL: " .. tostring(doc.url or "unavailable"))
	print("Web IDE connected: " .. statusText(doc.webIDEConnected) .. " (" .. tostring(doc.wsConnectionCount or 0) .. ")")
	if diagnose then
		printDoctorField("Asset path", doc.assetPath)
		printDoctorField("Writable path", doc.writablePath)
		printDoctorField("App path", doc.appPath)
	end
	if type(doc.running) == "table" and doc.running.running then
		print("Running: " .. tostring(doc.running.kind or "file") .. " " .. tostring(doc.running.fileName or doc.running.entryName or ""))
	else
		print("Running: no")
	end
end

local function runStatus(options)
	if options.fix then invalidArgument("Use doctor --fix to repair the service.") end
	printText(options, "Checking Dora SSR service at " .. baseUrl(options) .. "...")
	local doc, err, code = tryPostJson(options, "/status", {}, math.min(options.timeout, 2))
	if doc == nil then
		printText(options, "Native engine: no")
		fail(err, code)
	end
	expectSuccess(doc, "Status failed.", "STATUS_FAILED")
	if not options.json then
		print("Native engine: yes")
		printServiceStatus(doc, false)
	end
	return doc
end

local function runDoctor(options, diagnose)
	if diagnose then
		printDoctorCliContext(options)
		printDoctorProject(options)
	end
	print("Checking Dora SSR service at " .. baseUrl(options) .. "...")
	local doc, err = tryPostJson(options, "/status", {}, math.min(options.timeout, 2))
	local nativeStarted = false
	if doc == nil then
		print("Native engine: no")
		if options.fix and diagnose then
			if not isLocalHost(options.host) then
				fail("doctor --fix can only start a local Dora service. Use --host 127.0.0.1 or start the native engine manually.")
			end
			print("Starting native Dora engine...")
			local result = startNativeEngine()
			if result ~= 0 then
				fail("Failed to start native Dora engine.")
			end
			nativeStarted = true
			doc = waitForStatus(options, 10)
			if doc == nil then
				fail("Native Dora engine was started, but the Web IDE service did not become ready.")
			end
		else
			print("Service error: " .. tostring(err))
			if diagnose then
				print("Hint: run Dora cli doctor --fix to start the local native engine.")
			end
			return
		end
	else
		print("Native engine: yes")
	end
	expectSuccess(doc, "Doctor failed.")
	if diagnose then
		print("Service:")
	end
	printServiceStatus(doc, diagnose)
	if diagnose then
		print("Tooling:")
		print("Wa template: " .. statusText(doc.waTemplateReady))
	end
	if options.fix then
		if not doc.webIDEConnected then
			if not isLocalHost(options.host) then
				fail("doctor --fix can only open Web IDE for a local Dora service. Use --host 127.0.0.1 or open the Web IDE URL manually.")
			end
			local fixed = postJson(options, "/doctor/fix", {openWebIDE = true, waitSeconds = 3})
			expectSuccess(fixed, "Doctor fix failed.")
			if nativeStarted then
				print("Native engine started.")
			end
			print(tostring(fixed.message or "Doctor fix complete."))
		elseif nativeStarted then
			print("Native engine started.")
		else
			print("No fix needed.")
		end
	elseif diagnose and not doc.webIDEConnected then
		print("Hint: run Dora cli doctor --fix to open the local Web IDE.")
	end
end

local function tsConfig()
	return [[
{
	"compilerOptions": {
		"jsx": "react",
		"target": "ESNext",
		"module": "ESNext",
		"strict": true,
		"esModuleInterop": false,
		"skipLibCheck": true,
		"forceConsistentCasingInFileNames": true,
		"allowSyntheticDefaultImports": true,
		"rootDir": "./",
		"typeRoots": ["API"],
		"types": ["Dora"]
	},
	"include": ["**/*.ts", "**/*.tsx"],
	"exclude": ["node_modules", "dist"]
}
]]
end

local function collectApiTargets(node, builtinKey, language, out)
	if type(node) ~= "table" then return end
	if node.dir then
		if type(node.children) == "table" then
			for _, child in ipairs(node.children) do
				collectApiTargets(child, builtinKey, language, out)
			end
		end
		return
	end
	if type(node.title) ~= "string" or type(node.key) ~= "string" or not apiFiles[node.title] then
		return
	end
	local key = node.key
	local normalized = key:gsub("\\", "/")
	if normalized:find("Script/Lib/Dora", 1, true) then
		if normalized:find("Script/Lib/Dora/" .. language, 1, true) then
			out[#out + 1] = {relative = node.title, key = key}
		end
		return
	end
	local prefix = builtinKey .. "/Script/Lib/"
	local pos = key:find(prefix, 1, true)
	out[#out + 1] = {relative = pos and key:sub(pos + #prefix) or node.title, key = key}
end

local function installTsProject(options)
	local project = ensureProject(options)
	print("Installing Dora SSR TypeScript support in " .. project .. "...")
	local assets = postJson(options, "/assets", {language = options.language})
	if type(assets.children) ~= "table" or type(assets.children[1]) ~= "table" or type(assets.children[1].key) ~= "string" then
		fail("Unexpected /assets response: missing builtin asset tree.")
	end
	local targets = {}
	collectApiTargets(assets.children[1], assets.children[1].key, options.language, targets)
	local apiDir = pathJoin(project, "API")
	CLI.mkdirs(apiDir)
	for _, target in ipairs(targets) do
		local read = postJson(options, "/read", {path = target.key})
		expectSuccess(read, "Failed to read " .. target.key)
		CLI.writeFile(pathJoin(apiDir, target.relative), read.content or "")
	end
	local tsconfigPath = pathJoin(project, "tsconfig.json")
	if not CLI.exists(tsconfigPath) then
		CLI.writeFile(tsconfigPath, tsConfig())
		print("TypeScript config written to " .. tsconfigPath)
	end
	print("API files written to " .. apiDir)
end

local function buildWasm(kind, project)
	local command
	if kind == "rust" then
		command = "cargo build --release --target wasm32-wasip1"
	else
		fail("Unsupported WASM toolchain: " .. tostring(kind))
	end
	print("Compiling " .. kind .. " project in " .. project .. "...")
	local result = CLI.system(command, project)
	if result ~= 0 then
		fail(kind .. " compilation failed.")
	end
	print("Compilation complete.")
end

findLatestWasm = function(kind, project, quiet)
	local latest, latestTime = nil, 0
	local buildDirs = kind == "rust"
		and {pathJoin(project, "target/wasm32-wasip1/release")}
		or {project, pathJoin(project, "output")}
	local function scan(dir)
		if not CLI.exists(dir) then
			return
		end
		for _, entry in ipairs(CLI.listDir(dir)) do
			if entry.isDir then
				scan(entry.path)
			elseif entry.isFile and extension(entry.path) == "wasm" then
				local time = CLI.mtime(entry.path)
				if latest == nil or time > latestTime then
					latest = entry.path
					latestTime = time
				end
			end
		end
	end
	for _, dir in ipairs(buildDirs) do
		scan(dir)
	end
	if latest == nil then
		fail("No .wasm file found in " .. table.concat(buildDirs, " or ") .. ".", "BUILD_FAILED")
	end
	if not quiet then print("Found .wasm file: " .. latest) end
	return latest
end

local function urlEncode(text)
	return (text:gsub("([^%w%-_%.~])", function(char)
		return ("%%%02X"):format(char:byte())
	end))
end

local function uploadFile(options, file, targetPath)
	local content, err = CLI.readFile(file)
	if content == nil then fail(err) end
	local boundary = "----DoraCliBoundary7MA4YWxkTrZu0gW"
	local body = "--" .. boundary .. "\r\n"
		.. "Content-Disposition: form-data; name=\"file\"; filename=\"" .. filename(file) .. "\"\r\n"
		.. "Content-Type: application/octet-stream\r\n\r\n"
		.. content
		.. "\r\n--" .. boundary .. "--\r\n"
	print("Uploading .wasm file...")
	local res = CLI.http(
		"POST",
		baseUrl(options) .. "/upload?path=" .. urlEncode(targetPath),
		{["Content-Type"] = "multipart/form-data; boundary=" .. boundary, ["Sec-Fetch-Site"] = "same-origin"},
		body,
		options.timeout)
	if res.netStatus ~= 0 or res.statusCode < 200 or res.statusCode >= 400 then
		fail("Failed to upload file " .. file .. ".")
	end
	local remote = pathJoin(targetPath, filename(file))
	print("File uploaded to " .. remote .. ".")
	return remote
end

local function runRemoteFile(options, remoteFile)
	expectSuccess(postJson(options, "/run", {file = remoteFile, asProj = false}), "Failed to run uploaded file " .. remoteFile)
	print("Started running.")
end

runLocalFile = function(options, file)
	expectSuccess(postJson(options, "/run", {file = file, asProj = false}), "Failed to run file " .. file, "RUN_FAILED")
	printText(options, "Started running.")
	return {target = file}
end

local function runToolchainCommand(kind, args)
	local action = args[2]
	if not action or isHelpArg(action) then
		toolchainHelp(kind)
		return
	end
	if isHelpArg(args[3]) then
		toolchainHelp(kind, action)
		return
	end
	if kind == "ts" and action == "install" then
		local options = parseOptionsExact(args, 3)
		installTsProject(options)
	elseif kind == "wa" and action == "install" then
		local options = parseOptionsExact(args, 3)
		initWaProject(options, options.project)
	elseif kind == "rust" and action == "build" then
		local options = parseOptionsExact(args, 3)
		local project = ensureProject(options)
		buildWasm(kind, project)
	elseif kind == "rust" and (action == "run" or action == "upload") then
		local targetPath = args[3] or fail("Missing target path.")
		local options = parseOptionsExact(args, 4)
		local project = ensureProject(options)
		if action == "run" then
			buildWasm(kind, project)
		end
		local remote = uploadFile(options, findLatestWasm(kind, project), targetPath)
		if action == "run" or options.runAfterUpload then
			runRemoteFile(options, remote)
		end
	else
		fail("Unsupported " .. kind .. " command: " .. tostring(action) .. ". Run Dora cli " .. kind .. " --help.")
	end
end

local nativeCommands = {
	build = runBuild,
	buildrun = runBuildRun,
	run = runProject,
	stop = stopProject,
	status = runStatus,
	log = runLog,
	export = runExport,
}

local debugHelp = [[
Usage: Dora cli debug <command> [options] [--json]
  start -p <project> [--entry init.lua] [--break <source.ts>:<line>]...
  status --session <id>
  break add --session <id> --file <source.ts> --line <line>
  break remove --session <id> --id <breakpoint>
  stack --session <id>
  variables --session <id> --pause <pause> --frame <frame>
  variables --session <id> --pause <pause> --reference <ref> [--start <offset>] [--count <count>]
  continue --session <id>
  stop --session <id>

Build the project before starting. Breakpoints are registered without executable-line validation.
Commands exit independently; the engine retains the session until stop or shutdown.
stop skips project error handlers and cleanup scripts; engine resources are released.
]]
local debugOptions = {
	["--break"] = "files", ["--session"] = "debugSession", ["--line"] = "debugLine",
	["--id"] = "debugId", ["--frame"] = "debugFrame", ["--pause"] = "debugPause",
	["--reference"] = "debugReference", ["--count"] = "debugCount",
}
local function runDebug(options)
	local action = options.debugAction
	if action ~= "start" and action ~= "status" and action ~= "break/add" and action ~= "break/remove" and action ~= "stack" and action ~= "variables" and action ~= "continue" and action ~= "stop" then
		invalidArgument("Unknown debug command")
	end
	local function number(value, name, minimum)
		value = tonumber(value)
		value = value and math.tointeger(value)
		if not value or value < minimum then invalidArgument(name .. " expects an integer >= " .. minimum) end
		return value
	end
	local body = {session = options.debugSession}
	if action == "start" then
		body.project = ensureProject(options)
		body.entry = options.entry
		body.breakpoints = {}
		for _, position in ipairs(options.files) do
			local file, line = position:match("^(.*):(%d+)$")
			if not file or file == "" then invalidArgument("--break expects source.ts:line") end
			body.breakpoints[#body.breakpoints + 1] = {file = file, line = number(line, "breakpoint line", 1)}
		end
	else
		if not options.debugSession then invalidArgument("--session is required") end
		if action == "break/add" then
			body.file = options.files[1] or invalidArgument("--file is required")
			body.line = number(options.debugLine, "--line", 1)
		elseif action == "break/remove" then
			body.id = number(options.debugId, "--id", 1)
		elseif action == "stack" then
			local state = postJson(options, "/debug/status", body)
			expectSuccess(state, "Failed to query debug state")
			body.pause = state.pause
		elseif action == "variables" then
			body.pause = number(options.debugPause, "--pause", 1)
			if options.debugReference then
				body.reference = number(options.debugReference, "--reference", 1)
				body.start = number(options.startLine or 0, "--start", 0)
				body.count = number(options.debugCount or 100, "--count", 1)
			else body.frame = number(options.debugFrame, "--frame", 0) end
		end
	end
	local response = postJson(options, "/debug/" .. action, body)
	expectSuccess(response, response.message or "Debug operation failed", "DEBUG_FAILED")
	printText(options, json.encode(response))
	return response
end

local function runNativeCommand(args, command, handler)
	local index, format, extra, jsonOutput = 2, nil, nil, false
	local usage = helpText
	if command == "debug" then usage, extra = debugHelp, debugOptions end
	if command == "export" then
		usage, extra = exportHelpText, exportOptions
		if args[index] == "--json" then
			jsonOutput = true
			index = index + 1
		end
		if not isHelpArg(args[index]) then
			format = args[index]
			index = index + 1
		end
	end
	jsonOutput = jsonOutput or wantsJson(args, index, extra)
	local firstOption = index + (args[index] == "--json" and 1 or 0)
	if isHelpArg(args[firstOption]) then
		if jsonOutput then
			print(json.encode({success = true, command = command, result = {help = usage}}))
		else
			print(usage)
		end
		return 0
	end
	if command == "export" and format == nil and not jsonOutput then
		print(usage)
		return 1
	end

	local options
	local ok, result = pcall(function()
		options = parseOptionsExact(args, index, extra)
		if command == "debug" then options.debugAction = args.debugAction end
		options.json = jsonOutput
		local port = math.tointeger(options.port)
		if not port or port < 1 or port > 65535 then invalidArgument("--port expects an integer from 1 to 65535") end
		options.port = port
		if not (options.timeout >= 0 and options.timeout <= 0xffffffff / 1000) then
			invalidArgument("--timeout expects a non-negative number of seconds that fits in the HTTP timeout")
		end
		if command == "build" or command == "buildrun" then
			options.buildResult = {attempted = 0, failed = 0, diagnostics = {}}
		end
		return handler(options, format)
	end)
	local build = options and options.buildResult
	if build and #build.diagnostics == 0 then build.diagnostics = nil end

	if jsonOutput then
		local response = {success = ok, command = command}
		if ok then
			response.result = result
		else
			response.code = errorCode(result)
			response.message = tostring(result)
			response.result = command == "buildrun" and build and {build = build} or build
		end
		print(json.encode(response))
	elseif not ok then
		io.stderr:write(tostring(result) .. "\n")
	end
	return ok and 0 or 1
end

local function main()
	local args = CLI.args
	if #args < 1 or isHelpArg(args[1]) then
		print(helpText)
		return #args < 1 and 1 or 0
	end
	local command = args[1]
	local handler = nativeCommands[command]
	if handler then
		return runNativeCommand(args, command, handler)
	elseif command == "debug" then
		local action = args[2]
		if not action or isHelpArg(action) then print(debugHelp); return 0 end
		local first = 3
		if action == "break" then
			action = "break/" .. (args[3] or "")
			first = 4
		end
		local debugArgs = {"debug"}
		for i = first, #args do debugArgs[#debugArgs + 1] = args[i] end
		debugArgs.debugAction = action
		return runNativeCommand(debugArgs, "debug", runDebug)
	elseif command == "agent" then
		return runAgentCommand(args)
	elseif command == "doctor" then
		runDoctor(parseOptionsExact(args, 2), true)
	elseif command == "doc" then
		runDocCommand(args)
	elseif command == "rust" or command == "wa" or command == "ts" then
		runToolchainCommand(command, args)
	else
		print(helpText)
		return 1
	end
	return 0
end

local ok, result = pcall(main)
if not ok then
	if CLI.args[1] == "agent" then
		print(json.encode({success = false, code = "CLI_ERROR", message = tostring(result)}))
	else
		io.stderr:write(tostring(result) .. "\n")
	end
	return 1
end
return result or 0
