-- [ts]: BlocklyCoder.ts
local ____lualib = require("lualib_bundle") -- 1
local __TS__Class = ____lualib.__TS__Class -- 1
local __TS__ClassExtends = ____lualib.__TS__ClassExtends -- 1
local __TS__Promise = ____lualib.__TS__Promise -- 1
local __TS__New = ____lualib.__TS__New -- 1
local __TS__AsyncAwaiter = ____lualib.__TS__AsyncAwaiter -- 1
local __TS__Await = ____lualib.__TS__Await -- 1
local __TS__ArrayIsArray = ____lualib.__TS__ArrayIsArray -- 1
local ____exports = {} -- 1
local logs -- 1
local ____Dora = require("Dora") -- 2
local json = ____Dora.json -- 2
local Buffer = ____Dora.Buffer -- 2
local Vec2 = ____Dora.Vec2 -- 2
local DNode = ____Dora.Node -- 2
local Log = ____Dora.Log -- 2
local DB = ____Dora.DB -- 2
local Path = ____Dora.Path -- 2
local Content = ____Dora.Content -- 2
local Director = ____Dora.Director -- 2
local emit = ____Dora.emit -- 2
local DoraNode = ____Dora.Node -- 2
local App = ____Dora.App -- 2
local HttpServer = ____Dora.HttpServer -- 2
local ImGui = require("ImGui") -- 3
local ____ToolNavigation = require("ToolNavigation") -- 4
local backToTools = ____ToolNavigation.backToTools -- 4
local toolReturnTarget = ____ToolNavigation.toolReturnTarget -- 4
local ____Flow = require("Agent.Runtime.Flow") -- 6
local Node = ____Flow.Node -- 6
local Flow = ____Flow.Flow -- 6
local ____Utils = require("Agent.Utils") -- 7
local callLLMStream = ____Utils.callLLMStream -- 7
local Config = require("Config") -- 8
local zh = false -- 10
do -- 10
	local res = string.match(App.locale, "^zh") -- 12
	zh = res ~= nil -- 13
end -- 13
local running = true -- 20
if not DB:existDB("llm") then -- 20
	local dbPath = Path(Content.writablePath, "llm.db") -- 23
	DB:exec(("ATTACH DATABASE '" .. dbPath) .. "' AS llm") -- 24
	Director.entry:onCleanup(function() -- 25
		DB:exec("DETACH DATABASE llm") -- 26
		running = false -- 27
	end) -- 25
end -- 25
local config = Config("llm", "output") -- 31
config:load() -- 32
local outputFile = Buffer(512) -- 34
if type(config.output) == "string" then -- 34
	outputFile.text = config.output -- 36
else -- 36
	local ____Path_result_0 = Path("Blockly", "Output.bl") -- 38
	config.output = ____Path_result_0 -- 38
	outputFile.text = ____Path_result_0 -- 38
end -- 38
local function extractTSBlocks(text) -- 41
	local blocks = {} -- 42
	for code in string.gmatch(text, "```%s*[tT][sS%w-]*%s*\n(.-)\n()```") do -- 43
		blocks[#blocks + 1] = code -- 44
	end -- 44
	return #blocks == 0 and text or table.concat(blocks, "\n") -- 46
end -- 41
local root = DNode() -- 49
local llmWorking = false -- 55
local function getSystemPrompt() -- 57
	local filename = Path(Content.writablePath, outputFile.text) -- 58
	return ((("\n你有一个 TypeScript 的 DSL 框架，用来模拟编写 Blockly 的积木编程代码。\n\nDSL 框架模块的 API 定义和用法示例如下：\n\n" .. Content:load(Path( -- 59
		Content.assetPath, -- 64
		"Script", -- 64
		"Lib", -- 64
		"Agent", -- 64
		"Gen", -- 64
		"BlocklyGen.d.ts" -- 64
	))) .. "\n\n编写出的 Blockly 积木代码需遵守以下事项：\n- 数组下标从1开始\n- 对变量名对大小写不敏感，勿用大小写区分变量\n- 导入 DSL 模块请使用代码 `import Gen from 'Agent/Gen/BlocklyGen';`\n- 确保最后给我的回答只包含纯粹的 TypeScript 代码，不要包含任何非代码的说明\n- 坐标计算均使用左手系坐标，包括所有绘图 API 中的坐标\n- 程序块请放在`const root`变量中，函数定义放在`const funcs`变量中\n- 最后输出的 jsonCode 变量请原样补充如下的处理代码：\nimport * as Dora from 'Dora';\nDora.Content.save(\"") .. filename) .. "\"), jsonCode);\n" -- 64
end -- 57
local ChatNode = __TS__Class() -- 79
ChatNode.name = "ChatNode" -- 79
__TS__ClassExtends(ChatNode, Node) -- 79
function ChatNode.prototype.prep(self, shared) -- 80
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 80
		return ____awaiter_resolve( -- 80
			nil, -- 80
			__TS__New( -- 81
				__TS__Promise, -- 81
				function(____, resolve) -- 81
					root:slot( -- 82
						"Input", -- 82
						function(message) -- 82
							local systemContent = getSystemPrompt() -- 83
							local userContent = ("\n你是一名经验丰富的 TypeScript 代码专家。\n\n任务目标：\n1. 阅读「Blockly DSL 框架 API 与示例用法」以及需求描述。\n2. 将需求拆分为具体的积木块功能，并规划对应的 TypeScript 代码结构。\n3. 编写完整的积木块实现代码，使其符合需求并能够正确运行。\n\n回答格式必须分两部分：\n\n1.思考过程\n逐步阐述你的推理：先研读 API 与示例 → 拆解需求 → 规划积木块功能 → 制定代码结构 → 编写实现代码。\n用条目或小节清晰列出，不要省略中间推理步骤。\n\n2.最终答案\n完整的 TypeScript 积木块实现代码（用 ```typescript``` 代码块包裹）。\n期望的功能行为或输出结果，用简要文字或示例说明。\n注意：先完整写出思考过程，再给出最终代码；不要在思考过程中提前透露最终代码或结果。\n\n需求如下：\n\n" .. message) .. "\n" -- 84
							shared.messages = {{role = "system", content = systemContent}, {role = "user", content = userContent}} -- 107
							resolve(nil, nil) -- 111
						end -- 82
					) -- 82
				end -- 81
			) -- 81
		) -- 81
	end) -- 81
end -- 80
local LLMCode = __TS__Class() -- 117
LLMCode.name = "LLMCode" -- 117
__TS__ClassExtends(LLMCode, Node) -- 117
function LLMCode.prototype.prep(self, shared) -- 118
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 118
		return ____awaiter_resolve(nil, shared.messages) -- 118
	end) -- 118
end -- 118
function LLMCode.prototype.exec(self, messages) -- 121
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 121
		return ____awaiter_resolve( -- 121
			nil, -- 121
			__TS__New( -- 122
				__TS__Promise, -- 122
				function(____, resolve, reject) -- 122
					return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 122
						local allContent = "" -- 123
						local allReasoning = "" -- 124
						llmWorking = true -- 125
						local result = callLLMStream( -- 126
							messages, -- 126
							{temperature = 0}, -- 126
							{ -- 126
								id = nil, -- 127
								onData = function(data) -- 128
									local ____data_choices__1_delta_1 = data.choices[1].delta -- 129
									local reasoning_content = ____data_choices__1_delta_1.reasoning_content -- 129
									local content = ____data_choices__1_delta_1.content -- 129
									if reasoning_content ~= nil then -- 129
										allReasoning = allReasoning .. reasoning_content -- 131
									end -- 131
									if content ~= nil then -- 131
										allContent = allContent .. content -- 134
									end -- 134
									root:emit("Update", "Coder: " .. allReasoning .. (allContent ~= "" and "\n" .. allContent or "")) -- 136
									return not running -- 137
								end, -- 128
								onCancel = function(reason) -- 139
									llmWorking = false -- 140
									reject(nil, reason) -- 141
								end, -- 139
								onDone = function() -- 143
									resolve(nil, allContent) -- 144
								end -- 143
							} -- 143
						) -- 143
						if not result.success then -- 143
							reject(nil, result.message) -- 148
						else -- 148
							root:emit("Output", "Coder: ") -- 150
						end -- 150
					end) -- 150
				end -- 122
			) -- 122
		) -- 122
	end) -- 122
end -- 121
function LLMCode.prototype.post(self, shared, _prepRes, execRes) -- 154
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 154
		local code = extractTSBlocks(execRes) -- 155
		local ____shared_messages_2 = shared.messages -- 155
		____shared_messages_2[#____shared_messages_2 + 1] = {role = "system", content = code} -- 156
		return ____awaiter_resolve(nil, nil) -- 156
	end) -- 156
end -- 154
local transpileRequestId = 0 -- 166
local function compileTS(file, content) -- 168
	transpileRequestId = transpileRequestId + 1 -- 169
	local requestId = "blockly-coder-" .. tostring(transpileRequestId) -- 169
	local data = {name = "TranspileTS", id = requestId, file = file, content = content} -- 170
	return __TS__New( -- 171
		__TS__Promise, -- 171
		function(____, resolve) -- 171
			if HttpServer.wsConnectionCount == 0 then -- 171
				resolve(nil, {success = false, result = "Web IDE not connected"}) -- 173
				return -- 174
			end -- 174
			local node = DoraNode() -- 176
			node:gslot( -- 177
				"AppWS", -- 177
				function(event) -- 177
					if event.type == "Receive" then -- 177
						local res = json.decode(event.msg) -- 179
						if res and not __TS__ArrayIsArray(res) and res.name == "TranspileTS" and res.id == requestId then -- 179
							node:removeFromParent() -- 181
							if res.success then -- 181
								resolve(nil, {success = true, result = res.luaCode}) -- 183
							else -- 183
								resolve(nil, {success = false, result = res.message}) -- 185
							end -- 185
						end -- 185
					end -- 185
				end -- 177
			) -- 177
			local str = json.encode(data) -- 190
			if str then -- 190
				emit("AppWS", "Send", str) -- 192
			end -- 192
		end -- 171
	) -- 171
end -- 168
local CompileNode = __TS__Class() -- 197
CompileNode.name = "CompileNode" -- 197
__TS__ClassExtends(CompileNode, Node) -- 197
function CompileNode.prototype.prep(self, shared) -- 198
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 198
		return ____awaiter_resolve(nil, shared.messages[#shared.messages].content) -- 198
	end) -- 198
end -- 198
function CompileNode.prototype.exec(self, code) -- 201
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 201
		return ____awaiter_resolve( -- 201
			nil, -- 201
			__TS__Await(compileTS( -- 202
				Path( -- 202
					Content.writablePath, -- 202
					Path:getPath(outputFile.text), -- 202
					"__code__.ts" -- 202
				), -- 202
				code -- 202
			)) -- 202
		) -- 202
	end) -- 202
end -- 201
function CompileNode.prototype.post(self, shared, prepRes, execRes) -- 204
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 204
		if execRes.success then -- 204
			local ____shared_messages_3 = shared.messages -- 204
			____shared_messages_3[#____shared_messages_3 + 1] = {role = "user", content = prepRes} -- 206
			logs[#logs + 1] = "代码编译成功！" -- 207
			return ____awaiter_resolve(nil, "Success") -- 207
		else -- 207
			local ____shared_messages_4 = shared.messages -- 207
			____shared_messages_4[#____shared_messages_4 + 1] = {role = "user", content = (prepRes .. "\n\n编译错误信息如下：\n") .. execRes.result} -- 210
			logs[#logs + 1] = "代码编译失败！" -- 211
			logs[#logs + 1] = execRes.result -- 212
			return ____awaiter_resolve(nil, "Failed") -- 212
		end -- 212
	end) -- 212
end -- 204
local FixNode = __TS__Class() -- 218
FixNode.name = "FixNode" -- 218
__TS__ClassExtends(FixNode, Node) -- 218
function FixNode.prototype.prep(self, shared) -- 219
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 219
		local codeAndError = shared.messages[#shared.messages].content -- 220
		local systemContent = getSystemPrompt() -- 221
		local userContent = ("\n你是一名经验丰富的 TypeScript 代码专家。\n\n任务目标：\n1. 阅读「相关代码模块信息」、原始代码片段，以及随后的编译错误信息。\n2. 找出导致编译失败的根本原因，并给出修正后的完整代码。\n3. 展示修正后代码运行的正确输出结果或关键行为。\n\n回答格式必须分两部分：\n1. 思考过程\n逐步阐述你的推理：先定位错误 → 分析原因 → 制定修复策略 → 说明为何这样修改。\n用条目或小节清晰列出，不要省略中间推理步骤。\n\n2. 最终答案\n修正后的完整代码（用 ```typescript``` 代码块包裹）。\n期望输出或结果说明，用简要文字或示例输出展示。\n注意：先完整写出思考过程，再给出最终答案；不要在思考过程中提前透露最终代码或结果。\n\n原始代码及编译错误信息：\n\n" .. tostring(codeAndError)) .. "\n" -- 222
		shared.messages = {{role = "system", content = systemContent}, {role = "user", content = userContent}} -- 244
	end) -- 244
end -- 219
function FixNode.prototype.exec(self) -- 249
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 249
		logs[#logs + 1] = "开始修复代码！" -- 250
	end) -- 250
end -- 249
local SaveNode = __TS__Class() -- 254
SaveNode.name = "SaveNode" -- 254
__TS__ClassExtends(SaveNode, Node) -- 254
function SaveNode.prototype.prep(self, shared) -- 255
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 255
		return ____awaiter_resolve(nil, shared.messages[#shared.messages].content) -- 255
	end) -- 255
end -- 255
function SaveNode.prototype.exec(self, code) -- 258
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 258
		llmWorking = false -- 259
		local filename = Path( -- 260
			Content.writablePath, -- 260
			Path:getPath(outputFile.text), -- 260
			Path:getFilename(Path:replaceExt(outputFile.text, "")) .. "Gen.ts" -- 260
		) -- 260
		if Content:save(filename, code) then -- 260
			logs[#logs + 1] = "保存代码成功！" .. filename -- 262
		else -- 262
			logs[#logs + 1] = "保存代码失败！" .. filename -- 264
		end -- 264
		local res = __TS__Await(compileTS(filename, code)) -- 266
		if res.success then -- 266
			local luaFile = Path:replaceExt(filename, "lua") -- 268
			if Content:save(luaFile, res.result) then -- 268
				logs[#logs + 1] = "保存代码成功！" .. luaFile -- 270
			else -- 270
				logs[#logs + 1] = "保存代码失败！" .. luaFile -- 272
			end -- 272
			local ____try = __TS__AsyncAwaiter(function() -- 272
				local func = load(res.result, luaFile) -- 275
				if func then -- 275
					func() -- 276
				end -- 276
				logs[#logs + 1] = "生成代码成功！" -- 277
			end) -- 277
			____try = ____try.catch( -- 277
				____try, -- 277
				function(____, e) -- 277
					return __TS__AsyncAwaiter(function() -- 277
						logs[#logs + 1] = "生成代码失败！" -- 279
						Log( -- 280
							"Error", -- 280
							tostring(e) -- 280
						) -- 280
					end) -- 280
				end -- 280
			) -- 280
			__TS__Await(____try) -- 274
		end -- 274
	end) -- 274
end -- 258
local chatNode = __TS__New(ChatNode) -- 286
local llmCode = __TS__New(LLMCode, 2, 1) -- 287
local compileNode = __TS__New(CompileNode) -- 288
local saveNode = __TS__New(SaveNode) -- 289
local fixNode = __TS__New(FixNode) -- 290
chatNode:next(llmCode) -- 291
llmCode:next(compileNode) -- 292
compileNode:on("Success", saveNode) -- 293
compileNode:on("Failed", fixNode) -- 294
fixNode:next(llmCode) -- 295
saveNode:next(chatNode) -- 296
local flow = __TS__New(Flow, chatNode) -- 298
local runFlow -- 299
runFlow = function() -- 299
	return __TS__AsyncAwaiter(function(____awaiter_resolve) -- 299
		local chatInfo = {messages = {}} -- 300
		local ____try = __TS__AsyncAwaiter(function() -- 300
			__TS__Await(flow:run(chatInfo)) -- 304
		end) -- 304
		____try = ____try.catch( -- 304
			____try, -- 304
			function(____, err) -- 304
				return __TS__AsyncAwaiter(function() -- 304
					llmWorking = false -- 306
					root:emit( -- 307
						"Output", -- 307
						"Coder: " .. tostring(err) -- 307
					) -- 307
					runFlow() -- 308
				end) -- 308
			end -- 308
		) -- 308
		__TS__Await(____try) -- 303
	end) -- 303
end -- 299
runFlow() -- 311
logs = {} -- 313
local inputBuffer = Buffer(5000) -- 314
local function ChatButton() -- 316
	ImGui.PushItemWidth( -- 317
		-80, -- 317
		function() -- 317
			if ImGui.InputText(zh and "描述需求" or "Desc", inputBuffer, {"EnterReturnsTrue"}) then -- 317
				local command = inputBuffer.text -- 319
				if command ~= "" then -- 319
					logs = {} -- 321
					logs[#logs + 1] = "User: " .. command -- 322
					root:emit("Input", command) -- 323
				end -- 323
				inputBuffer.text = "" -- 325
			end -- 325
		end -- 317
	) -- 317
end -- 316
local windowsFlags = { -- 330
	"NoMove", -- 331
	"NoCollapse", -- 332
	"NoResize", -- 333
	"NoDecoration", -- 334
	"NoSavedSettings", -- 335
	"NoBringToFrontOnFocus", -- 336
	"NoFocusOnAppearing" -- 337
} -- 337
root:loop(function() -- 339
	local ____App_visualSize_5 = App.visualSize -- 340
	local width = ____App_visualSize_5.width -- 340
	local height = ____App_visualSize_5.height -- 340
	local target = toolReturnTarget() -- 341
	ImGui.SetNextWindowPos(Vec2.zero, "Always", Vec2.zero) -- 342
	ImGui.SetNextWindowSize( -- 343
		Vec2(width, target and height or height - 40), -- 343
		"Always" -- 343
	) -- 343
	ImGui.Begin( -- 344
		"Blockly Coder", -- 344
		windowsFlags, -- 344
		function() -- 344
			if target then -- 344
				backToTools(zh, target) -- 345
			end -- 345
			ImGui.Text(zh and "Blockly 编程家" or "Blockly Coder") -- 346
			ImGui.SameLine() -- 347
			ImGui.TextDisabled("(?)") -- 348
			if ImGui.IsItemHovered() then -- 348
				ImGui.BeginTooltip(function() -- 350
					ImGui.PushTextWrapPos( -- 351
						400, -- 351
						function() -- 351
							ImGui.Text(zh and "请先在 Web IDE 配置大模型 API 密钥，然后输入自然语言需求，Agent 将自动生成 TypeScript 积木代码，编译成 Blockly 积木并翻译为 Lua 脚本运行。遇到编译失败会自动修正，无需手动干预。" or "First, configure the API key for the large language model in Web IDE. Then, input your natural language requirements. The Agent will automatically generate TypeScript building block code, compile it into Blockly blocks, and translate it into Lua scripts for execution. If any compilation errors occur, they will be automatically corrected without requiring manual intervention.") -- 352
						end -- 351
					) -- 351
				end) -- 350
			end -- 350
			ImGui.SameLine() -- 357
			ImGui.Dummy(Vec2(width - 290, 0)) -- 358
			ImGui.SameLine() -- 359
			if ImGui.CollapsingHeader(zh and "配置" or "Config") then -- 359
				if ImGui.InputText(zh and "输出文件" or "Output File", outputFile) then -- 359
					config.output = outputFile.text -- 362
				end -- 362
			end -- 362
			ImGui.Separator() -- 365
			ImGui.BeginChild( -- 366
				"LogArea", -- 366
				Vec2(0, -40), -- 366
				function() -- 366
					for ____, log in ipairs(logs) do -- 367
						ImGui.TextWrapped(log) -- 368
					end -- 368
					if ImGui.GetScrollY() >= ImGui.GetScrollMaxY() then -- 368
						ImGui.SetScrollHereY(1) -- 371
					end -- 371
				end -- 366
			) -- 366
			if llmWorking or config.output == "" then -- 366
				ImGui.BeginDisabled(function() -- 375
					ChatButton() -- 376
				end) -- 375
			else -- 375
				ChatButton() -- 379
			end -- 379
		end -- 344
	) -- 344
	return false -- 382
end) -- 339
root:slot( -- 385
	"Output", -- 385
	function(message) -- 385
		logs[#logs + 1] = message -- 386
	end -- 385
) -- 385
root:slot( -- 389
	"Update", -- 389
	function(message) -- 389
		logs[#logs] = message -- 390
	end -- 389
) -- 389
return ____exports -- 389