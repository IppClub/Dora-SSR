-- [yue]: Script/Dev/RuntimeScene.yue
local _ENV = Dora -- 2
local require <const> = require -- 3
local os <const> = os -- 3
local tostring <const> = tostring -- 3
local math <const> = math -- 3
local type <const> = type -- 3
local Content <const> = Content -- 3
local Path <const> = Path -- 3
local App <const> = App -- 3
local Director <const> = Director -- 3
local tonumber <const> = tonumber -- 3
local table <const> = table -- 3
local setmetatable <const> = setmetatable -- 3
local tolua <const> = tolua -- 3
local pairs <const> = pairs -- 3
local rawequal <const> = rawequal -- 3
local pcall <const> = pcall -- 3
local json = require("json") -- 5
local MaxBytes = 128 * 1024 -- 6
local MaxVisited = 4096 -- 7
local SnapshotTTL = 60 -- 8
local SnapshotCount = 8 -- 9
local snapshots = { } -- 10
local snapshotOrder = { } -- 11
local sequence = 0 -- 12
local session = tostring(os.time()) .. "-" .. tostring(math.random(0, 0x7fffffff)) -- 13
local numericProperties -- 15
do -- 15
	local _tbl_0 = { } -- 15
	local _list_0 = { -- 15
		"x", -- 15
		"y", -- 15
		"z", -- 15
		"width", -- 15
		"height", -- 15
		"opacity", -- 15
		"order", -- 15
		"angle", -- 15
		"scaleX", -- 15
		"scaleY" -- 15
	} -- 15
	for _index_0 = 1, #_list_0 do -- 15
		local name = _list_0[_index_0] -- 15
		_tbl_0[name] = true -- 15
	end -- 15
	numericProperties = _tbl_0 -- 15
end -- 15
local booleanProperties = { -- 16
	visible = true, -- 16
	showDebug = true -- 16
} -- 16
local failure -- 18
failure = function(code, message) -- 18
	return { -- 18
		success = false, -- 18
		code = code, -- 18
		message = message -- 18
	} -- 18
end -- 18
local finite -- 19
finite = function(value) -- 19
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge -- 19
end -- 19
local integerIn -- 20
integerIn = function(value, low, high) -- 20
	return finite(value) and value % 1 == 0 and value >= low and value <= high -- 20
end -- 20
local normalizeProject -- 22
normalizeProject = function(path) -- 22
	if not (type(path) == "string" and #path > 0 and #path <= 4096 and Content:isAbsolutePath(path)) then -- 23
		return nil -- 23
	end -- 23
	path = Path(path, ""):gsub("\\", "/") -- 24
	if App.platform == "Windows" then -- 25
		path = path:lower() -- 25
	end -- 25
	return path -- 26
end -- 22
local _anon_func_0 = function(root) -- 38
	if "entry" == root then -- 39
		return Director.entry -- 39
	elseif "ui" == root then -- 40
		return Director.ui -- 40
	elseif "ui3D" == root then -- 41
		return Director.ui3D -- 41
	elseif "post" == root then -- 42
		return Director.postNode -- 42
	end -- 38
end -- 38
local getContext -- 28
getContext = function(body) -- 28
	if not (type(body) == "table") then -- 29
		return nil, failure("INVALID_ARGUMENT", "Expected a JSON object.") -- 29
	end -- 29
	local project = normalizeProject(body.projectRoot) -- 30
	if not project then -- 31
		return nil, failure("INVALID_PROJECT", "projectRoot must be an absolute project directory.") -- 31
	end -- 31
	local status = require("Script.Dev.Entry").getCurrentEntryStatus() -- 32
	if not status.running then -- 33
		return nil, failure("NOT_RUNNING", "No interactive project is running. Use Dora cli run first.") -- 33
	end -- 33
	local actualProject = status.projectRoot or status.workDir -- 34
	if not (project == normalizeProject(actualProject)) then -- 35
		return nil, failure("PROJECT_MISMATCH", "The running project does not match projectRoot.") -- 35
	end -- 35
	local root -- 36
	if body.root == nil then -- 36
		root = "entry" -- 36
	else -- 36
		root = body.root -- 36
	end -- 36
	if not (("entry" == root or "ui" == root or "ui3D" == root or "post" == root)) then -- 37
		return nil, failure("INVALID_ARGUMENT", "root must be entry, ui, ui3D or post.") -- 37
	end -- 37
	return { -- 38
		root = root, -- 38
		runId = status.runId, -- 38
		projectRoot = actualProject, -- 38
		node = _anon_func_0(root) -- 38
	} -- 38
end -- 28
local resolveNode -- 44
resolveNode = function(context, path) -- 44
	if not (type(path) == "string" and #path <= 1024 and (path == context.root or path:sub(1, #context.root + 1) == context.root .. "/")) then -- 45
		return nil, failure("INVALID_ARGUMENT", "path must start with the selected root.") -- 45
	end -- 45
	local node = context.node -- 46
	local count = 1 -- 47
	if not (path == context.root) then -- 48
		local suffix = path:sub(#context.root + 2) -- 49
		if suffix == "" or suffix:sub(1, 1) == "/" or suffix:sub(-1) == "/" or suffix:find("//", 1, true) then -- 50
			return nil, failure("INVALID_ARGUMENT", "Invalid node path.") -- 50
		end -- 50
		for part in suffix:gmatch("[^/]+") do -- 51
			local index = tonumber(part) -- 52
			if not (part:match("^[1-9]%d*$") and integerIn(index, 1, 0x7fffffff) and count <= 64) then -- 53
				return nil, failure("INVALID_ARGUMENT", "Node paths contain at most 64 positive child indices.") -- 53
			end -- 53
			local children = node and node.children -- 54
			if not (children and index <= children.count) then -- 55
				return nil, failure("NODE_NOT_FOUND", "Node path no longer exists. Inspect the scene again.") -- 55
			end -- 55
			node = children:get(index) -- 56
			count = count + 1 -- 57
		end -- 51
	end -- 48
	if not node then -- 58
		return nil, failure("NODE_NOT_FOUND", "Scene root is unavailable.") -- 58
	end -- 58
	return node, nil, count -- 59
end -- 44
local expireSnapshots -- 61
expireSnapshots = function() -- 61
	local now = App.runningTime -- 62
	while #snapshotOrder > 0 do -- 63
		local id = snapshotOrder[1] -- 64
		if #snapshotOrder < SnapshotCount and now - snapshots[id].created < SnapshotTTL then -- 65
			break -- 65
		end -- 65
		snapshots[id] = nil -- 66
		table.remove(snapshotOrder, 1) -- 67
	end -- 63
end -- 61
local shortTag -- 69
shortTag = function(tag) -- 69
	if #tag <= 512 then -- 70
		return tag -- 70
	end -- 70
	local boundary = 513 -- 71
	while boundary > 1 and tag:byte(boundary) >= 128 and tag:byte(boundary) < 192 do -- 72
		boundary = boundary - 1 -- 73
	end -- 72
	return tag:sub(1, boundary - 1) -- 74
end -- 69
local inspect -- 76
inspect = function(body) -- 76
	local context, err = getContext(body) -- 77
	if not context then -- 78
		return err -- 78
	end -- 78
	local maxNodes -- 79
	if body.maxNodes == nil then -- 79
		maxNodes = 128 -- 79
	else -- 79
		maxNodes = body.maxNodes -- 79
	end -- 79
	local maxDepth -- 80
	if body.maxDepth == nil then -- 80
		maxDepth = 64 -- 80
	else -- 80
		maxDepth = body.maxDepth -- 80
	end -- 80
	if not (integerIn(maxNodes, 1, 256) and integerIn(maxDepth, 0, 64)) then -- 81
		return failure("INVALID_ARGUMENT", "maxNodes must be 1..256 and maxDepth must be 0..64 integers.") -- 81
	end -- 81
	local path -- 82
	if body.path == nil then -- 82
		path = context.root -- 82
	else -- 82
		path = body.path -- 82
	end -- 82
	local node, visited -- 83
	node, err, visited = resolveNode(context, path) -- 83
	if not node then -- 84
		return err -- 84
	end -- 84
	expireSnapshots() -- 85
	sequence = sequence + 1 -- 86
	local snapshotId = tostring(session) .. "-" .. tostring(sequence) -- 87
	local snapshot = { -- 88
		created = App.runningTime, -- 88
		runId = context.runId, -- 88
		projectRoot = context.projectRoot, -- 88
		root = context.root, -- 88
		nodes = setmetatable({ }, { -- 88
			__mode = "v" -- 88
		}) -- 88
	} -- 88
	local result = { -- 89
		success = true, -- 89
		root = context.root, -- 89
		path = path, -- 89
		running = true, -- 89
		runId = context.runId, -- 89
		projectRoot = context.projectRoot, -- 89
		snapshotId = snapshotId, -- 89
		nodes = { }, -- 89
		returnedNodeCount = 0, -- 89
		visitedNodeCount = visited - 1, -- 89
		truncated = false, -- 89
		maxNodes = maxNodes, -- 89
		maxDepth = maxDepth, -- 89
		maxBytes = MaxBytes -- 89
	} -- 89
	local bytes = #json.encode(result) + 256 -- 91
	local visit -- 92
	visit = function(current, currentPath, depth) -- 92
		if result.returnedNodeCount >= maxNodes or result.visitedNodeCount >= MaxVisited then -- 93
			result.truncated = true -- 94
			return false -- 95
		end -- 93
		result.visitedNodeCount = result.visitedNodeCount + 1 -- 96
		local children = current.children -- 97
		local row = { -- 98
			path = currentPath, -- 98
			depth = depth, -- 98
			id = current.id, -- 98
			type = tolua.type(current), -- 98
			tag = shortTag(current.tag), -- 98
			visible = current.visible, -- 98
			running = current.running, -- 98
			showDebug = current.showDebug, -- 98
			childCount = children and children.count or 0 -- 98
		} -- 98
		for property in pairs(numericProperties) do -- 99
			local value = current[property] -- 100
			if finite(value) then -- 101
				row[property] = value -- 101
			else -- 101
				row[property] = json.null -- 101
			end -- 101
		end -- 99
		local encoded = json.encode(row) -- 102
		if bytes + #encoded + 1 > MaxBytes then -- 103
			result.truncated = true -- 104
			return false -- 105
		end -- 103
		bytes = bytes + (#encoded + 1) -- 106
		do -- 107
			local _obj_0 = result.nodes -- 107
			_obj_0[#_obj_0 + 1] = row -- 107
		end -- 107
		result.returnedNodeCount = result.returnedNodeCount + 1 -- 108
		snapshot.nodes[currentPath] = current -- 109
		if row.childCount > 0 then -- 110
			if depth >= maxDepth or depth + visited - 1 >= 64 then -- 111
				result.truncated = true -- 112
			else -- 114
				for i = 1, row.childCount do -- 114
					if not visit(children:get(i), tostring(currentPath) .. "/" .. tostring(i), depth + 1) then -- 115
						return false -- 115
					end -- 115
				end -- 114
			end -- 111
		end -- 110
		return true -- 116
	end -- 92
	visit(node, path, 0) -- 117
	snapshots[snapshotId] = snapshot -- 118
	snapshotOrder[#snapshotOrder + 1] = snapshotId -- 119
	return result -- 120
end -- 76
local setProperty -- 122
setProperty = function(body) -- 122
	local context, err = getContext(body) -- 123
	if not context then -- 124
		return err -- 124
	end -- 124
	local property, value = body.property, body.value -- 125
	if booleanProperties[property] then -- 126
		if not (type(value) == "boolean") then -- 127
			return failure("INVALID_ARGUMENT", tostring(property) .. " must be a boolean.") -- 127
		end -- 127
	elseif numericProperties[property] then -- 128
		if not (finite(value) and math.abs(value) <= 3.4028234663852886e38) then -- 129
			return failure("INVALID_ARGUMENT", tostring(property) .. " must be a finite number within the native float range.") -- 129
		end -- 129
		if ("width" == property or "height" == property) and value < 0 then -- 130
			return failure("INVALID_ARGUMENT", "Dimensions must be non-negative.") -- 130
		end -- 130
		if property == "opacity" and (value < 0 or value > 1) then -- 131
			return failure("INVALID_ARGUMENT", "opacity must be between 0 and 1.") -- 131
		end -- 131
		if property == "order" and not integerIn(value, -0x80000000, 0x7fffffff) then -- 132
			return failure("INVALID_ARGUMENT", "order must be a signed 32-bit integer.") -- 132
		end -- 132
	else -- 134
		return failure("INVALID_PROPERTY", "Property is not writable by the runtime inspector.") -- 134
	end -- 126
	local snapshot = type(body.snapshotId) == "string" and snapshots[body.snapshotId] -- 135
	if not (snapshot and App.runningTime - snapshot.created < SnapshotTTL) then -- 136
		return failure("STALE_NODE", "Snapshot expired. Inspect the scene again.") -- 136
	end -- 136
	if not (body.runId == context.runId and snapshot.runId == context.runId and snapshot.root == context.root and normalizeProject(snapshot.projectRoot) == normalizeProject(context.projectRoot)) then -- 137
		return failure("STALE_NODE", "The running scene changed. Inspect the scene again.") -- 137
	end -- 137
	local node -- 138
	node, err = resolveNode(context, body.path) -- 138
	if not node then -- 139
		return err -- 139
	end -- 139
	if not (integerIn(body.id, 1, 0xffffffff) and node.id == body.id and rawequal(node, snapshot.nodes[body.path])) then -- 140
		return failure("STALE_NODE", "Node changed or its snapshot reference expired. Inspect the scene again.") -- 140
	end -- 140
	node[property] = value -- 141
	return { -- 142
		success = true, -- 142
		root = context.root, -- 142
		path = body.path, -- 142
		id = node.id, -- 142
		runId = context.runId, -- 142
		property = property, -- 142
		value = node[property] -- 142
	} -- 142
end -- 122
local guarded -- 144
guarded = function(operation, body) -- 144
	local ok, result = pcall(operation, body) -- 145
	if ok then -- 146
		return result -- 146
	else -- 146
		return failure("INSPECTION_FAILED", tostring(result)) -- 146
	end -- 146
end -- 144
return { -- 149
	inspect = function(body) -- 149
		return guarded(inspect, body) -- 149
	end, -- 149
	set = function(body) -- 150
		return guarded(setProperty, body) -- 150
	end -- 150
} -- 148
