-- One editor build in a fresh compiler-only engine. Only the compiler adapters
-- are loaded as modules. The game itself runs separately in the game Player.
local Dora = require("Dora")
local json = require("json")
local root = "/user/studio-project"
local content = Dora.Content
local settings = json.decode(content:load("/game/studio-build.json"))
local yue = require("StudioAgentYueBuild")
local xml = require("StudioAgentXmlBuild")

local function send(message)
	_studio_agent_emit(json.encode(message))
end

-- Non-Dora XML (for example a sprite atlas) is an asset and stays in the package.
local function isDoraXml(source)
	local text = source:gsub("^\239\187\191", "")
	while true do
		local rest = text:match("^%s*<!%-%-.-%-%->(.*)$") or text:match("^%s*<%?.-%?>(.*)$")
		if not rest then break end
		text = rest
	end
	local tag = text:match("^%s*<([%w_:%.%-]+)")
	return not tag or Dora.xml.isDoraTag(tag)
end

local index = 0
local currentFile
local advance

local function report(result)
	if not result.success then
		send({kind = "error", path = currentFile, message = result.message})
		return false
	end
	send({kind = "compiled", path = currentFile})
	return true
end

-- XML converts synchronously. Yue continues this loop from its compiler callback.
-- This also works when the compiler iframe has no active rendering clock.
local function compileNext()
	while index < #settings.targets do
		index = index + 1
		currentFile = settings.targets[index]
		local file = root .. "/" .. currentFile
		local source = assert(content:load(file), "Missing source: " .. currentFile)
		if currentFile:lower():sub(-4) == ".yue" then
			yue.start(file, source, root, tostring(index), function() return true end, function(result)
				if report(result) then advance() end
			end)
			return
		elseif currentFile == settings.entry or isDoraXml(source) then
			if not report(xml.run(file, source, root)) then return end
		else
			send({kind = "asset", path = currentFile})
		end
	end
	send({kind = "done"})
end

advance = function()
	local ok, message = pcall(compileNext)
	if not ok then send({kind = "error", path = currentFile, message = tostring(message)}) end
end
advance()
