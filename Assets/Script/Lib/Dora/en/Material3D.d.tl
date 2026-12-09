local type Material3D = require("Material3DType")

-- Alpha mode constants for Material3D.
local record Material3DClass
	type Type = Material3D

	-- Opaque material.
	const Opaque: integer

	-- Discards pixels below the alpha cutoff.
	const Mask: integer

	-- Blends the material by alpha.
	const Blend: integer
end

local material3D: Material3DClass
return material3D
