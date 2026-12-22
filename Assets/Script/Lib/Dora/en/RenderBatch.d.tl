local Texture2D = require("Texture2D").Type

-- Renders a draw batch or animated scene into a reusable texture with bgfx.
local record RenderBatch
	record Type
		userdata
		-- Returns the entry count (total frames for scenes), texture width and texture height in pixels.
		info: function(self: Type): integer, integer, integer
		-- Prepares up to count GPU programs (default 8) and returns progress from 0 to 1. Optional. The first submission prepares any remaining programs.
		prepare: function(self: Type, count?: integer): number
		-- Submits a zero-based entry and returns the shared texture and draw count. Optional x and y offsets default to zero. The batch shaders define their units. Submit at most once per logic frame per batch.
		-- For transform-enabled batches, pass a flat array of up to 16 column-major 4×4 matrices. Each tagged parameter is left-multiplied by its selected matrix (upper-left 3×3 for normal tracks). Supply all referenced slots on every submission.
		-- For scripted batches, pack inputs as little-endian float32 values in the order defined by the asset.
		-- For DBATCH09 and DBATCH10 scenes, index selects a frame across all clips. Include pass ranks (0 disables a pass, 1 to 64 run in ascending order) and any required material, vertex and joint inputs on every submission.
		-- For DBATCH10, supply local transforms in the clip’s slot order with parents before children. A visibility gate requires a finite input greater than zero to show a node. Dora culls spatial nodes against the view frustum and draws each transparent layer back to front.
		-- Optional DBATCH10 rig records blend local clip keys before parent transforms and solve two-bone constraints in model space afterwards.
		submit: function(self: Type, index: integer, x?: number, y?: number, transforms?: {number}, inputs?: string): Texture2D, integer
		-- Releases the batch resources.
		close: function(self: Type)
	end

	-- Returns a batch on success, or nil and an error message on failure.
	-- @param filename Path to a trusted batch file, for example "Native/Sequence.batch".
	-- @param shaderPrefix Path prefix such as "Native/Programs/". Dora appends Metal.bin, Vulkan.bin, OpenGL.bin, OpenGLES.bin, Direct3D11.bin or Direct3D12.bin for the active backend.
	-- @param vertices Supply little-endian float32 spans in stream order, prefix then suffix. DBATCH10 accepts an optional VTX1 table of replacement streams before the spans and any required linear RGBA8 volumes in texture order after them. The loader copies the data once.
	load: function(filename: string, shaderPrefix: string, vertices?: string): Type | nil, string | nil
end

local api: RenderBatch
return api
