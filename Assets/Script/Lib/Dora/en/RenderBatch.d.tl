local Texture2D = require("Texture2D").Type

-- Submits a precompiled batch of draws to bgfx and renders into a reusable texture.
local record RenderBatch
	record Type
		userdata
		-- Returns the number of entries, texture width and texture height in pixels.
		info: function(self: Type): integer, integer, integer
		-- Prepares up to count GPU programs (default 8) and returns progress from 0 to 1. Optional. The first submission prepares any remaining programs.
		prepare: function(self: Type, count?: integer): number
		-- Submits a zero-based entry and returns the shared texture and draw count. Optional x and y offsets default to zero. The batch shaders define their units. Submit at most once per logic frame per batch.
		submit: function(self: Type, index: integer, x?: number, y?: number): Texture2D, integer
		-- Releases the batch resources.
		close: function(self: Type)
	end

	-- Returns a batch on success, or nil and an error message on failure.
	-- @param filename Path to a trusted batch file, for example "Native/Opening.batch".
	-- @param shaderPrefix Path prefix such as "Native/Programs/". Dora appends Metal.bin, Vulkan.bin, OpenGL.bin, OpenGLES.bin, Direct3D11.bin or Direct3D12.bin for the active backend.
	load: function(filename: string, shaderPrefix: string): Type | nil, string | nil
end

local api: RenderBatch
return api
