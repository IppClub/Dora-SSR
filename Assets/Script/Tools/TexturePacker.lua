-- [tsx]: TexturePacker.tsx
local ____lualib = require("lualib_bundle") -- 1
local __TS__ArrayMap = ____lualib.__TS__ArrayMap -- 1
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter -- 1
local ____exports = {} -- 1
local getLabel, displayClips, zh, currentDisplay, currentFolder, pixelRatio, scaledSize, ruler, anisotropic, clipHover -- 1
local ____DoraX = require("DoraX") -- 11
local React = ____DoraX.React -- 11
local toNode = ____DoraX.toNode -- 11
local ____Dora = require("Dora") -- 12
local App = ____Dora.App -- 12
local BlendFunc = ____Dora.BlendFunc -- 12
local Buffer = ____Dora.Buffer -- 12
local Cache = ____Dora.Cache -- 12
local Color = ____Dora.Color -- 12
local Content = ____Dora.Content -- 12
local Label = ____Dora.Label -- 12
local Line = ____Dora.Line -- 12
local Node = ____Dora.Node -- 12
local Opacity = ____Dora.Opacity -- 12
local Path = ____Dora.Path -- 12
local RenderTarget = ____Dora.RenderTarget -- 12
local Sprite = ____Dora.Sprite -- 12
local Vec2 = ____Dora.Vec2 -- 12
local thread = ____Dora.thread -- 12
local threadLoop = ____Dora.threadLoop -- 12
local tolua = ____Dora.tolua -- 12
local Mouse = ____Dora.Mouse -- 12
local ____ToolNavigation = require("ToolNavigation") -- 13
local backToTools = ____ToolNavigation.backToTools -- 13
local ImGui = require("ImGui") -- 15
local ____Packer = require("Script.Tools.TexturePacker.Packer") -- 16
local Packer = ____Packer.default -- 16
local Ruler = require("UI.Control.Basic.Ruler") -- 17
function getLabel(text) -- 59
	local label = Label( -- 60
		"sarasa-mono-sc-regular", -- 60
		math.floor(24 * pixelRatio) -- 60
	) -- 60
	if label then -- 60
		label.text = text -- 62
	end -- 62
	return label -- 64
end -- 64
function displayClips(folder) -- 67
	if currentFolder == folder then -- 67
		return -- 69
	end -- 69
	scaledSize = 1 -- 71
	ruler.value = 1 -- 72
	clipHover = "-" -- 73
	currentFolder = folder -- 74
	local name = Path:getName(folder) -- 75
	local path = Path:getPath(folder) -- 76
	local clipFile = Path(path, name .. ".clip") -- 77
	local pngFile = Path(path, name .. ".png") -- 78
	if currentDisplay ~= nil then -- 78
		currentDisplay:removeFromParent() -- 79
	end -- 79
	if Content:exist(clipFile) and Content:exist(pngFile) then -- 79
		Cache:load(clipFile) -- 81
		local sprite = Sprite(clipFile) -- 82
		if sprite then -- 82
			sprite.filter = anisotropic and "Anisotropic" or "Point" -- 84
			local frame = Line( -- 85
				{ -- 85
					Vec2.zero, -- 86
					Vec2(sprite.width, 0), -- 87
					Vec2(sprite.width, sprite.height), -- 88
					Vec2(0, sprite.height), -- 89
					Vec2.zero -- 90
				}, -- 90
				Color(1157627903) -- 91
			):addTo(sprite) -- 91
			local rects = Sprite:getClips(clipFile) -- 92
			if rects then -- 92
				for ____, rc in pairs(rects) do -- 94
					frame:addChild(Line( -- 95
						{ -- 95
							Vec2(rc.left, rc.bottom), -- 96
							Vec2(rc.right, rc.bottom), -- 97
							Vec2(rc.right, rc.top), -- 98
							Vec2(rc.left, rc.top), -- 99
							Vec2(rc.left, rc.bottom) -- 100
						}, -- 100
						Color(4294967295) -- 101
					)) -- 101
				end -- 101
			end -- 101
			frame.scaleY = -1 -- 104
			frame.y = sprite.height -- 105
			if rects then -- 105
				frame:schedule(function() -- 107
					local ____App_bufferSize_2 = App.bufferSize -- 108
					local bw = ____App_bufferSize_2.width -- 108
					local bh = ____App_bufferSize_2.height -- 108
					local ____App_visualSize_3 = App.visualSize -- 109
					local vw = ____App_visualSize_3.width -- 109
					local pos = Mouse.position:mul(bw / vw) -- 110
					pos = Vec2(pos.x - bw / 2, bh / 2 - pos.y) -- 111
					local localPos = frame:convertToNodeSpace(pos) -- 112
					clipHover = "-" -- 113
					for name, rc in pairs(rects) do -- 114
						if rc:containsPoint(localPos) then -- 114
							clipHover = name -- 116
						end -- 116
					end -- 116
					return false -- 119
				end) -- 107
			end -- 107
			currentDisplay = sprite -- 122
		else -- 122
			currentDisplay = getLabel(zh and "加载 .clip 文件失败。" or "Failed to load .clip file.") -- 124
		end -- 124
	else -- 124
		currentDisplay = getLabel(zh and "未生成文件。" or "Needs generating.") -- 127
	end -- 127
end -- 127
zh = false -- 19
do -- 19
	local res = string.match(App.locale, "^zh") -- 21
	zh = res ~= nil -- 22
end -- 22
local function getAllClipFolders() -- 25
	local folders = {} -- 26
	local function visitFolders(parent) -- 27
		for ____, dir in ipairs(Content:getDirs(parent)) do -- 28
			local path = Path(parent, dir) -- 29
			if Path:getExt(path) == "clips" then -- 29
				folders[#folders + 1] = path -- 31
			else -- 31
				visitFolders(path) -- 33
			end -- 33
		end -- 33
	end -- 27
	visitFolders(Content.writablePath) -- 37
	return folders -- 38
end -- 25
local clipFolders = getAllClipFolders() -- 41
local clipNames = __TS__ArrayMap( -- 42
	clipFolders, -- 42
	function(____, f) return Path:getFilename(f) end -- 42
) -- 42
pixelRatio = App.devicePixelRatio -- 47
scaledSize = 1 -- 48
ruler = Ruler({y = -150 * pixelRatio, width = pixelRatio * 300, height = 75 * pixelRatio, fontSize = 15 * pixelRatio}) -- 49
ruler.order = 2 -- 50
anisotropic = true -- 52
clipHover = "-" -- 53
if #clipFolders > 0 then -- 53
	displayClips(clipFolders[1]) -- 56
end -- 56
local function generateClips(folder) -- 131
	scaledSize = 1 -- 132
	ruler.value = 1 -- 133
	clipHover = "-" -- 134
	local padding = 2 -- 135
	local blocks = {} -- 136
	local blendFunc = BlendFunc("One", "Zero") -- 137
	for ____, file in ipairs(Content:getAllFiles(folder)) do -- 138
		do -- 138
			repeat -- 138
				local ____switch27 = Path:getExt(file) -- 138
				local ____cond27 = ____switch27 == "png" or ____switch27 == "jpg" or ____switch27 == "dds" or ____switch27 == "pvr" or ____switch27 == "ktx" -- 138
				if ____cond27 then -- 138
					do -- 138
						local path = Path(folder, file) -- 141
						Cache:unload(path) -- 142
						local sp = Sprite(path) -- 143
						if not sp then -- 143
							goto __continue26 -- 144
						end -- 144
						sp.filter = "Point" -- 145
						sp.blendFunc = blendFunc -- 146
						sp.anchor = Vec2.zero -- 147
						blocks[#blocks + 1] = { -- 148
							w = sp.width + padding * 2, -- 149
							h = sp.height + padding * 2, -- 150
							sp = sp, -- 151
							name = Path:getName(file) -- 152
						} -- 152
						Cache:unload(path) -- 154
					end -- 154
					break -- 154
				end -- 154
			until true -- 154
		end -- 154
		::__continue26:: -- 154
	end -- 154
	if currentDisplay ~= nil then -- 154
		currentDisplay:removeFromParent() -- 158
	end -- 158
	if #blocks == 0 then -- 158
		currentDisplay = getLabel(zh and "没有文件。" or "No content.") -- 160
		return -- 161
	end -- 161
	local packer = Packer() -- 163
	packer:fit(blocks) -- 164
	if packer.root == nil then -- 164
		return -- 166
	end -- 166
	local ____packer_root_6 = packer.root -- 168
	local width = ____packer_root_6.w -- 168
	local height = ____packer_root_6.h -- 168
	local frame = Line( -- 169
		{ -- 169
			Vec2.zero, -- 170
			Vec2(width, 0), -- 171
			Vec2(width, height), -- 172
			Vec2(0, height), -- 173
			Vec2.zero -- 174
		}, -- 174
		Color(1157627903) -- 175
	) -- 175
	local node = Node() -- 177
	for ____, block in ipairs(blocks) do -- 178
		if block.fit and block.sp then -- 178
			local x = block.fit.x + padding -- 180
			local y = height - block.fit.y - block.h + padding -- 181
			local w = block.sp.width -- 182
			local h = block.sp.height -- 183
			frame:addChild(Line({ -- 184
				Vec2(x, y), -- 185
				Vec2(x + w, y), -- 186
				Vec2(x + w, y + h), -- 187
				Vec2(x, y + h), -- 188
				Vec2(x, y) -- 189
			})) -- 189
			block.sp.position = Vec2(x, y) -- 191
			node:addChild(block.sp) -- 192
		end -- 192
	end -- 192
	if not node.hasChildren then -- 192
		node:cleanup() -- 196
		return -- 197
	end -- 197
	local target = RenderTarget( -- 200
		math.floor(width), -- 200
		math.floor(height) -- 200
	) -- 200
	target:renderWithClear( -- 201
		node, -- 201
		Color(0) -- 201
	) -- 201
	node.visible = false -- 202
	node:removeAllChildren() -- 203
	node:cleanup() -- 204
	local outputName = Path:getName(folder) -- 206
	local xml = ("<A A=\"" .. Path:getName(folder)) .. ".png\">" -- 208
	for ____, block in ipairs(blocks) do -- 209
		do -- 209
			if block.fit == nil then -- 209
				goto __continue37 -- 210
			end -- 210
			xml = xml .. ((((((((("<B A=\"" .. block.name) .. "\" B=\"") .. tostring(block.fit.x + padding)) .. ",") .. tostring(block.fit.y + padding)) .. ",") .. tostring(block.w - padding * 2)) .. ",") .. tostring(block.h - padding * 2)) .. "\"/>" -- 211
		end -- 211
		::__continue37:: -- 211
	end -- 211
	xml = xml .. "</A>" -- 213
	local textureFile = Path( -- 215
		Path:getPath(folder), -- 215
		outputName .. ".png" -- 215
	) -- 215
	local clipFile = Path( -- 216
		Path:getPath(folder), -- 216
		outputName .. ".clip" -- 216
	) -- 216
	thread(function() -- 217
		Content:saveAsync(clipFile, xml) -- 218
		target:saveAsync(textureFile) -- 219
		Cache:unload(textureFile) -- 220
		Cache:unload(clipFile) -- 221
		local rects = Sprite:getClips(clipFile) -- 222
		if rects then -- 222
			frame:schedule(function() -- 224
				local ____App_bufferSize_7 = App.bufferSize -- 225
				local bw = ____App_bufferSize_7.width -- 225
				local bh = ____App_bufferSize_7.height -- 225
				local ____App_visualSize_8 = App.visualSize -- 226
				local vw = ____App_visualSize_8.width -- 226
				local pos = Mouse.position:mul(bw / vw) -- 227
				pos = Vec2(pos.x - bw / 2, bh / 2 - pos.y) -- 228
				local localPos = frame:convertToNodeSpace(pos) -- 229
				clipHover = "-" -- 230
				for name, rc in pairs(rects) do -- 231
					if rc:containsPoint(Vec2(localPos.x, height - localPos.y)) then -- 231
						clipHover = name -- 233
					end -- 233
				end -- 233
				return false -- 236
			end) -- 224
		end -- 224
	end) -- 217
	local displaySprite = Sprite(target.texture) -- 241
	displaySprite.filter = anisotropic and "Anisotropic" or "Point" -- 242
	displaySprite:addChild(frame) -- 243
	displaySprite:runAction(Opacity(0.3, 0, 1)) -- 244
	currentDisplay = displaySprite -- 245
end -- 131
local length = Vec2(App.visualSize).length -- 248
local tapCount = 0 -- 249
toNode(React.createElement( -- 250
	"node", -- 250
	{ -- 250
		order = 1, -- 250
		onTapBegan = function() -- 250
			tapCount = tapCount + 1 -- 253
		end, -- 252
		onTapEnded = function() -- 252
			tapCount = tapCount - 1 -- 256
		end, -- 255
		onTapMoved = function(touch) -- 255
			if currentDisplay then -- 255
				currentDisplay.position = currentDisplay.position:add(touch.delta) -- 260
			end -- 260
		end, -- 258
		onGesture = function(_center, fingers, deltaDist, _deltaAngle) -- 258
			if tapCount > 0 then -- 258
				return -- 264
			end -- 264
			if currentDisplay and tolua.cast(currentDisplay, "Sprite") and fingers == 2 then -- 264
				local ____currentDisplay_9 = currentDisplay -- 266
				local width = ____currentDisplay_9.width -- 266
				local height = ____currentDisplay_9.height -- 266
				local size = Vec2(width, height).length -- 267
				scaledSize = scaledSize + deltaDist * length * 10 / size -- 268
				scaledSize = math.max(0.5, scaledSize) -- 269
				scaledSize = math.min(5, scaledSize) -- 270
				local ____currentDisplay_11 = currentDisplay -- 271
				local ____scaledSize_10 = scaledSize -- 271
				currentDisplay.scaleY = ____scaledSize_10 -- 271
				____currentDisplay_11.scaleX = ____scaledSize_10 -- 271
			end -- 271
		end -- 263
	} -- 263
)) -- 263
local current = 1 -- 277
local filterBuf = Buffer(20) -- 278
local windowFlags = { -- 279
	"NoDecoration", -- 280
	"NoSavedSettings", -- 281
	"NoFocusOnAppearing", -- 282
	"NoMove", -- 283
	"NoScrollWithMouse" -- 284
} -- 284
local inputTextFlags = {"AutoSelectAll"} -- 286
local filteredNames = clipNames -- 287
local filteredFolders = clipFolders -- 288
local scaleChecked = false -- 289
local themeColor = App.themeColor -- 290
threadLoop(function() -- 291
	local ____App_visualSize_12 = App.visualSize -- 292
	local width = ____App_visualSize_12.width -- 292
	ImGui.SetNextWindowPos( -- 293
		Vec2(width - 10, 10), -- 293
		"Always", -- 293
		Vec2(1, 0) -- 293
	) -- 293
	ImGui.SetNextWindowSize( -- 294
		Vec2(230, 0), -- 294
		"Always" -- 294
	) -- 294
	ImGui.Begin( -- 295
		"Texture Packer", -- 295
		windowFlags, -- 295
		function() -- 295
			backToTools(zh) -- 296
			ImGui.Text(zh and "纹理打包工具" or "Texture Packer") -- 297
			ImGui.SameLine() -- 298
			ImGui.TextDisabled("(?)") -- 299
			if ImGui.IsItemHovered() then -- 299
				ImGui.BeginTooltip(function() -- 301
					ImGui.PushTextWrapPos( -- 302
						300, -- 302
						function() -- 302
							ImGui.Text(zh and "将图像文件（png、jpg、ktx、pvr）放入一个以 '.clips' 结尾的文件夹中，然后重新加载纹理打包工具以找到该文件夹并创建一个打包图像文件。打包后的图像将保存为 '.png' 文件，并生成一个对应的描述文件，保存为 '.clip' 文件。例如，'items.clips' 会变成 'items.png' 和 'items.clip'。" or "Place image files (png, jpg, ktx, pvr) in a folder named with a '.clips' suffix. Reload the texture packer to locate the folder and create a packed image file. The packed image will be saved as a '.png' file, and a corresponding description file will be saved as a '.clip' file. For example, 'items.clips' becomes 'items.png' and 'items.clip'.") -- 303
						end -- 302
					) -- 302
				end) -- 301
			end -- 301
			ImGui.Separator() -- 307
			ImGui.InputText("##FilterInput", filterBuf, inputTextFlags) -- 308
			ImGui.SameLine() -- 309
			if ImGui.Button(zh and "筛选" or "Filter") then -- 309
				local filterText = filterBuf.text -- 311
				if filterText == "" then -- 311
					filteredNames = clipNames -- 313
					filteredFolders = clipFolders -- 314
					current = 1 -- 315
					if #filteredFolders > 0 then -- 315
						displayClips(filteredFolders[current]) -- 317
					end -- 317
				else -- 317
					local filtered = __TS__ArrayFilter( -- 320
						__TS__ArrayMap( -- 320
							clipNames, -- 320
							function(____, n, i) return {n, clipFolders[i + 1]} end -- 320
						), -- 320
						function(____, it, i) -- 320
							local matched = string.match( -- 321
								string.lower(it[1]), -- 321
								filterText -- 321
							) -- 321
							if matched ~= nil then -- 321
								return true -- 323
							end -- 323
							return false -- 325
						end -- 320
					) -- 320
					filteredNames = __TS__ArrayMap( -- 327
						filtered, -- 327
						function(____, f) return f[1] end -- 327
					) -- 327
					filteredFolders = __TS__ArrayMap( -- 328
						filtered, -- 328
						function(____, f) return f[2] end -- 328
					) -- 328
					current = 1 -- 329
					if #filteredFolders > 0 then -- 329
						displayClips(filteredFolders[current]) -- 331
					end -- 331
				end -- 331
			end -- 331
			if #filteredNames > 0 then -- 331
				local changed = false -- 336
				changed, current = ImGui.Combo(zh and "文件" or "File", current, filteredNames) -- 337
				if changed then -- 337
					displayClips(filteredFolders[current]) -- 339
				end -- 339
				if ImGui.Button(zh and "生成切片图集" or "Generate Clip") then -- 339
					generateClips(filteredFolders[current]) -- 342
				end -- 342
			end -- 342
			ImGui.Separator() -- 345
			ImGui.Text(zh and "预览" or "Preview") -- 346
			local sprite = tolua.cast(currentDisplay, "Sprite") -- 347
			if sprite then -- 347
				ImGui.TextColored(themeColor, zh and "尺寸：" or "Size:") -- 349
				ImGui.SameLine() -- 350
				ImGui.Text((tostring(math.floor(sprite.width)) .. " x ") .. tostring(math.floor(sprite.height))) -- 351
				ImGui.TextColored(themeColor, zh and "切片名称：" or "Clip Name:") -- 352
				ImGui.SameLine() -- 353
				ImGui.Text(clipHover) -- 354
			end -- 354
			local changed = false -- 356
			changed, anisotropic = ImGui.Checkbox(zh and "各向异性过滤" or "Anisotropic", anisotropic) -- 357
			if changed then -- 357
				if sprite then -- 357
					sprite.filter = anisotropic and "Anisotropic" or "Point" -- 360
				end -- 360
			end -- 360
			ImGui.Separator() -- 363
			changed = false -- 364
			changed, scaleChecked = ImGui.Checkbox(zh and "缩放工具" or "Scale Helper", scaleChecked) -- 365
			if changed then -- 365
				if scaleChecked then -- 365
					ruler:show( -- 368
						scaledSize, -- 368
						0.5, -- 368
						5, -- 368
						1, -- 368
						function(value) -- 368
							scaledSize = value -- 369
							if currentDisplay and tolua.cast(currentDisplay, "Sprite") then -- 369
								local ____currentDisplay_14 = currentDisplay -- 371
								local ____scaledSize_13 = scaledSize -- 371
								currentDisplay.scaleY = ____scaledSize_13 -- 371
								____currentDisplay_14.scaleX = ____scaledSize_13 -- 371
							end -- 371
						end -- 368
					) -- 368
				else -- 368
					ruler:hide() -- 375
				end -- 375
			end -- 375
		end -- 295
	) -- 295
	return false -- 379
end) -- 291
return ____exports -- 291