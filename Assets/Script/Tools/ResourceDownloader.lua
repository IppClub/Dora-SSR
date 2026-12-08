-- [yue]: Script\Tools\ResourceDownloader.yue
return function(source) -- 1
	local View = require("Tools.ResourceDownloader.View") -- 2
	return View.start(source) -- 3
end -- 1
