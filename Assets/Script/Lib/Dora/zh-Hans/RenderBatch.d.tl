local Texture2D = require("Texture2D").Type

-- 将预编译的绘制批次提交给 bgfx，渲染到可复用的纹理。
local record RenderBatch
	record Type
		userdata
		-- 返回条目数，以及纹理的像素宽度和高度。
		info: function(self: Type): integer, integer, integer
		-- 分批创建 GPU 程序，每次最多处理 count 个，默认 8 个。返回 0 到 1 的进度。可选，首次提交会自动创建剩余程序。
		prepare: function(self: Type, count?: integer): number
		-- 按从 0 开始的索引提交条目，返回复用的纹理和绘制调用次数。可选的 x、y 平移量由批次着色器解释，默认为 0。每个批次在每个逻辑帧内最多提交一次。
		submit: function(self: Type, index: integer, x?: number, y?: number): Texture2D, integer
		-- 释放批次资源。
		close: function(self: Type)
	end

	-- 成功时返回批次，失败时返回 nil 和错误信息。
	-- @param filename 可信批次文件的路径，例如 "Native/Opening.batch"。
	-- @param shaderPrefix 程序包路径前缀，例如 "Native/Programs/"。Dora 根据当前后端追加 Metal.bin、Vulkan.bin、OpenGL.bin、OpenGLES.bin、Direct3D11.bin 或 Direct3D12.bin。
	load: function(filename: string, shaderPrefix: string): Type | nil, string | nil
end

local api: RenderBatch
return api
