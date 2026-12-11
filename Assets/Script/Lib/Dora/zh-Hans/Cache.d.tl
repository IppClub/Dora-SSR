local Texture2D = require("Texture2D").Type

-- 用于管理各种游戏资源缓存的单例类。
local record Cache
	userdata
	model3DBudget: number
	model3DUsage: number
	model3DCount: integer

	-- 批量输入的逐项结果，按输入顺序排列。report 为 loadAsyncDetailed 原样返回的 version=1 JSON。
	record LoadResult
		resourcePath: string
		success: boolean
		report: string
	end

	enum LoadState
		"none"
		"loading"
		"ready"
		"failed"
		"cancelled"
	end

	-- 可以被缓存的各种资源类型。
	enum ResourceType
		"Bone"
		"Spine"
		"Texture"
		"SVG"
		"Clip"
		"Frame"
		"Model"
		"Particle"
		"Shader"
		"Font"
		"Sound"
	end

	-- 可以从缓存中被安全卸载的各种资源类型。
	enum ResourceTypeSafeUnload
		"Texture"
		"SVG"
		"Clip"
		"Frame"
		"Model"
		"Particle"
		"Shader"
		"Font"
		"Sound"
		"Spine"
	end

	-- 使用阻塞的操作将资源文件加载到缓存中。
	-- @param filename (string) 要加载的资源文件的名称。
	-- @return (boolean) 如果资源文件成功加载，则返回 true，否则返回 false。
	load: function(self: Cache, filename: string): boolean

	-- 使用异步方式将资源文件加载到缓存中。
	-- @usage
	-- thread(function()
	-- 	local success = Cache:loadAsync("file.png")
	-- 	if success then
	-- 		print("游戏资源已加载到内存中")
	-- 	end
	-- end)
	-- @param filename (string | {string}) 要加载的资源文件的名称。
	-- @param handler (function) [可选] 加载进度回调函数。progress 参数是一个介于0和1之间的数字，表示加载进度的百分比。
	-- @return (boolean) 如果资源文件成功加载，则返回 true，否则返回 false。
	loadAsync: function(self: Cache, filename: string | {string}, handler?: function(progress: number)): boolean

	-- 加载单个资源，并通过回调返回成功标记和 version=1 JSON 诊断报告；无需协程。缓存命中或类型不支持时回调可能立即执行。纹理失败包含阶段和原因链，其他加载器暂返回 RESOURCE_LOAD_FAILED。getLoadDiagnostics 仍仅适用于 Model3D。
	loadAsyncDetailed: function(self: Cache, filename: string, handler: function(success: boolean, report: string))

	-- 在协程中加载列表，按输入顺序返回逐项结果，保留重复项和失败项。进度统计所有已完成请求；空列表返回空数组且不调用进度回调。桌面并发提交，Web 逐项加载并在导入间让出绘制机会。
	loadBatchAsync: function(self: Cache, filenames: {string}, handler?: function(progress: number)): {LoadResult}

	-- 获取 Model3D 或环境资源的加载状态。
	getLoadState: function(self: Cache, filename: string): LoadState

	-- 获取最近一次模型加载的 version=1 JSON 快照，包含 modelPath、state 和 diagnostics。每项含 code、severity、stage、resourcePath、textureSlot、imageIndex、materialIndex、message；不适用的上下文字段为 null。
	getLoadDiagnostics: function(self: Cache, filename: string): string

	-- 取消进行中的 Model3D 或环境资源加载。
	cancelLoad: function(self: Cache, filename: string): boolean

	-- 更新缓存中已加载资源文件的内容。
	-- 如果资源文件名称对应的项不存在于缓存中，则会将新资源内容添加到缓存中。
	-- @param filename (string) 要更新的资源文件名称。
	-- @param content (string) 新的资源内容。
	update: function(self: Cache, filename: string, content: string)

	-- 更新缓存中指定文件名的纹理对象。
	-- 如果 filename 对应的纹理对象不存在于缓存中，则将其添加到缓存中。
	-- @param filename (string) 要更新的纹理的名称。
	-- @param texture (Texture2D) 文件的新纹理对象。
	update: function(self: Cache, filename: string, texture: Texture2D)

	-- 从缓存中强制卸载一类资源。
	-- @param type (ResourceTypeSafeUnload) 要卸载的资源类型。
	-- @return (boolean) 如果资源成功卸载，则返回 true，否则返回 false。
	unload: function(self: Cache, type: ResourceTypeSafeUnload): boolean

	-- 从缓存中强制卸载一个资源文件。
	-- @param filename (string) 要卸载的资源文件名称。
	-- @return (boolean) 如果资源文件成功被卸载，则返回 true，否则返回 false。
	unload: function(self: Cache, filename: string): boolean

	-- 从缓存中强制卸载所有资源文件。
	unload: function(self: Cache)

	-- 按资源类型从缓存中删除所有未被使用（未被引用）的资源。
	-- @param type (ResourceType) 要删除的资源类型。
	removeUnused: function(self: Cache, type: ResourceType)

	-- 从缓存中删除所有未被使用（未被引用）的资源。
	removeUnused: function(self: Cache)
end

local cache: Cache
return cache
