local Texture2D = require("Texture2D").Type

-- 通过 bgfx 将绘制批次或动画场景渲染到可复用的纹理。
local record RenderBatch
	record Type
		userdata
		-- 返回条目数（场景为总帧数）、纹理的像素宽度和高度。
		info: function(self: Type): integer, integer, integer
		-- 分批创建 GPU 程序，每次最多处理 count 个，默认 8 个。返回 0 到 1 的进度。可选，首次提交会自动创建剩余程序。
		prepare: function(self: Type, count?: integer): number
		-- 按从 0 开始的索引提交条目，返回复用的纹理和绘制调用次数。可选的 x、y 平移量由批次着色器解释，默认为 0。每个批次在每个逻辑帧内最多提交一次。
		-- 支持变换的批次可传入扁平数组，最多包含 16 个按列存储的 4×4 矩阵。带标记的参数由指定矩阵左乘，法线轨道使用左上角 3×3 部分。每次提交都需提供该帧使用的全部矩阵。
		-- 脚本驱动的批次需按资源规定的布局，将输入值打包为小端 float32 二进制字符串。
		-- DBATCH09 和 DBATCH10 的索引按所有片段连续计帧。每次提交都要提供各渲染通道的顺序值（0 禁用，1 到 64 按升序执行），以及资源指定的材质、顶点和关节输入。
		-- DBATCH10 按片段定义的槽位顺序传入局部变换，父级在子级之前。可见性槽位的值必须有限且大于 0 才显示节点。引擎按视锥剔除空间节点，在每个透明层内从远到近绘制。
		-- 可选的 DBATCH10 骨架记录会在组合父级变换前混合局部动作，随后在模型空间求解两段骨骼约束。
		submit: function(self: Type, index: integer, x?: number, y?: number, transforms?: {number}, inputs?: string): Texture2D, integer
		-- 释放批次资源。
		close: function(self: Type)
	end

	-- 成功时返回批次，失败时返回 nil 和错误信息。
	-- @param filename 可信批次文件的路径，例如 "Native/Sequence.batch"。
	-- @param shaderPrefix 程序包路径前缀，例如 "Native/Programs/"。Dora 根据当前后端追加 Metal.bin、Vulkan.bin、OpenGL.bin、OpenGLES.bin、Direct3D11.bin 或 Direct3D12.bin。
	-- @param vertices 按流顺序提供小端 float32 顶点段，每个流先放前缀再放后缀。DBATCH10 可在开头添加 VTX1 顶点流替换表，末尾按纹理顺序追加场景要求的线性 RGBA8 体纹理数据。加载时复制一次。
	load: function(filename: string, shaderPrefix: string, vertices?: string): Type | nil, string | nil
end

local api: RenderBatch
return api
