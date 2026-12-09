local type Material3D = require("Material3DType")

-- Material3D 的透明度模式常量。
local record Material3DClass
	type Type = Material3D

	-- 不透明材质。
	const Opaque: integer

	-- 丢弃低于透明度阈值的像素。
	const Mask: integer

	-- 按透明度混合的材质。
	const Blend: integer
end

local material3D: Material3DClass
return material3D
