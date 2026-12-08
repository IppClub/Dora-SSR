local Dora = require("Dora")
local App, Content, GodotNode, Path = Dora.App, Dora.Content, Dora.GodotNode, Dora.Path
local M = {}

function M.find(directory)
	local rootConfig = Path(directory, "project.godot")
	if Content:exist(rootConfig) then return rootConfig end
	for _, relative in ipairs(Content:getAllFiles(directory)) do
		local file = relative:gsub("\\", "/")
		if file:match("/project%.godot$") and not ("/" .. file):find("/%.") and
			not ("/" .. file):find("/node_modules/", 1, true) then
			return Path(directory, file)
		end
	end
end

function M.prepare(directory)
	local status = Dora.Label("sarasa-mono-sc-regular", 24)
	if status then
		status.text = App.locale:match("^zh") and "正在导入 Godot 工程素材…" or "Importing Godot project assets…"
		status:addTo(Dora.Director.ui)
	end
	local done, available, response
	GodotNode:importProjectAsync(directory, function(ok, result)
		available, response, done = ok, result, true
	end)
	Dora.wait(function() return done end)
	if status then status:removeFromParent() end
	local report = available and Dora.json.decode(response)
	if report and report.success then
		Dora.Log("Info", report.cached and "Reused Godot project import cache" or
			string.format("Imported %d Godot project assets", report.imported))
		return report.project
	end
	return nil, report and report.message or response
end

function M.launch(project)
	local width, height = 1280, 720
	local game = assert(GodotNode(project, "", width, height, 3), "Could not start Godot project")
	game:addTo(Dora.Director.ui)
	local ready = false
	game:schedule(function()
		if game.lastError ~= "" then
			Dora.Log("Error", game.lastError)
			return true
		end
		if game.running and not ready then
			ready = true
			Dora.Log("Info", "Godot project ready")
		end
		local size, output = Dora.View.size, game.viewportSize
		local scale = math.min(size.width / (output.width > 0 and output.width or width),
			size.height / (output.height > 0 and output.height or height))
		game.scaleX, game.scaleY = scale, scale
		return false
	end)
end

return M
