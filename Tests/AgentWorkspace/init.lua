-- Run with Dora cli run -p "$PWD/Tests/AgentWorkspace".
local Content, Path = require("Content"), require("Path")
local tools = require("Agent.Tool.Handlers").AGENT_TOOL_HANDLERS
local workspace = require("Agent.Tool.Workspace")
local runtime = require("lualib_bundle")
local root = Path:getPath(Content:getFullPath("init.lua"))
local context = {workingDir = root, workflow = {}, cancellation = {isCancelled = function() return false end}}
local function call(name, input)
	return runtime.__TS__Await(tools[name](context, input)).output
end
runtime.__TS__AsyncAwaiter(function()
	local file = Path(root, "init.lua")
	for _, path in ipairs({root, ".", "", root .. "/", (root:gsub("/", "\\")), (root:gsub("\\", "/"))}) do
		local result = call("grep_files", {path = path, globs = {"**/*.lua"}, offset = 0, limit = 20})
		assert(result.success, result.message)
		assert(#result.files == 1 and result.files[1] == "init.lua")
	end
	for _, path in ipairs({root, file, "init.lua"}) do
		local search = call("grep_files", {path = path, pattern = "agent302_marker"})
		assert(search.success and search.results[1].file == "init.lua")
	end
	local read = call("read_file", {reads = {{path = file}}})
	assert(read.success, read.message)
	assert(call("build", {paths = {file}}).success)
	for _, path in ipairs({root .. "2", Path:getPath(root), "../outside", root .. "/../outside", "D:/outside", "C:relative"}) do
		local result = call("grep_files", {path = path})
		assert(not result.success and result.message:find("project"), path)
		assert(not workspace.readFileRaw(root, path).success)
	end
	assert(not workspace.resolveWorkspaceFilePath(root, file))
	-- Optional fixture: link "outside" to a directory outside the project containing probe.lua.
	local link = Path(root, "outside")
	if Content:exist(link) then
		assert(not workspace.resolveWorkspaceSearchPath(root, link))
		assert(not workspace.readFileRaw(root, "outside/probe.lua").success)
		local search = call("grep_files", {path = root, pattern = "outside_" .. "marker"})
		assert(search.success and search.totalResults == 0)
	end
	print("AgentWorkspace PASS")
end):catch(function(_, err) print("AgentWorkspace FAIL", tostring(err)) end)
