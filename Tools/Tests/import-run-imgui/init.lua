-- Import this directory as a repository and choose Test run in the importer.
-- Keep the UI in the entry coroutine so the launcher controls when it resumes.
local D = require("Dora")
local ImGui = require("ImGui")

return function()
	for frame = 1, 3 do
		D.sleep()
		ImGui.Begin("Import test", {"AlwaysAutoResize"}, function()
			ImGui.Text("Frame " .. frame)
		end)
	end
	print("Imported ImGui entry OK")
end
