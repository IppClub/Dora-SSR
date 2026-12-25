-- Run with Dora cli run -p "$PWD/Tests/AgentBuildDiagnostics".
local projection = require("Agent.Runtime.HistoryProjection")
local Content, Path = require("Content"), require("Path")
local runtime = require("lualib_bundle")
local build = require("Agent.Tool.Handlers").AGENT_TOOL_HANDLERS.build
local root = Path:getPath(Content:getFullPath("init.lua"))
local context = {workingDir = root, workflow = {}, cancellation = {isCancelled = function() return false end}}
local function check(result, status, expected)
	local output = projection.projectBuildResultForModel(result, {status = status})
	local content = projection.toJson(output, false)
	assert(content:find(expected, 1, true), content)
	local history = projection.projectMessagesForLLMContext({
		{role = "tool", name = "build", tool_call_id = "test", content = content}
	})
	assert(history[1].content:find(expected, 1, true), history[1].content)
end
runtime.__TS__AsyncAwaiter(function()
	local file = Path(root, "probe.ts")
	assert(not Content:exist(file))
	for code, source in pairs({
		TS2322 = 'const value: number = "wrong"',
		TS100016 = "interface Handle { tick(): void }\nfunction tick(): void {}\nfunction create(): Handle { return {tick: tick} }"
	}) do
		Content:save(file, source)
		local result = runtime.__TS__Await(build(context, {paths = {"init.lua", "probe.ts"}})).output
		Content:remove(file)
		assert(result.partial and not result.success, projection.toJson(result, false))
		check(result, "FAILED", code)
		check(result, "FAILED", "probe.ts(")
	end
	local success = runtime.__TS__Await(build(context, {paths = {"init.lua"}})).output
	assert(success.success)
	check(success, "DONE", "init.lua")
	check({failureKind = "tool", message = "timeout"}, "FAILED", "Build tool call failed: timeout")
	check({code = "TOOL_ERROR", message = "offline"}, "FAILED", "Build tool call failed: offline")
	check({message = "cancelled"}, "STOPPED", "Build tool call failed: cancelled")
	print("AgentBuildDiagnostics passed")
end)
