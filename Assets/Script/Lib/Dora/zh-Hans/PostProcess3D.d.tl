local View3D = require("View3D").Type
local Camera = require("Camera").Type
local RenderTarget = require("RenderTarget").Type
local Color = require("Color").Type
local SpriteEffect = require("SpriteEffect").Type

-- 为 View3D 提供场景后处理与动态分辨率。
local record PostProcess3D
	record Options
		-- 根据帧耗时调节分辨率，默认关闭。
		dynamic: boolean
		-- 目标帧率为 10–240，默认 60。
		targetFPS: number
		-- 初始线性倍率，默认 1。
		scale: number
		-- 倍率下限，默认 0.5。
		minScale: number
		-- 倍率上限，默认 1。
		maxScale: number
		-- 场景宽度上限，默认 3840 像素。
		maxWidth: number
		-- 场景高度上限，默认 2160 像素。
		maxHeight: number
		-- 请求线性 HDR，默认开启。
		hdr: boolean
		-- 默认使用 Director.clearColor。
		clearColor: Color
		-- 在泛光前依次执行的场景分辨率特效。
		passes: {SpriteEffect}
		-- 曝光倍率，默认 1。
		exposure: number
		-- 泛光强度，设为 0 可停用两个泛光缓冲区。
		bloom: number
		-- 泛光阈值，默认 0.8。
		threshold: number
		-- 透视对焦距离，单位为场景单位，默认 1。
		focus: number
		-- 最大模糊半径为 0–32 个输出像素，默认 0。
		aperture: number
	end

	record Resolution
		const scale: number
		const dynamic: boolean
		setDynamic: function(self: Resolution, enabled: boolean)
		-- 手动设置倍率，限制在指定范围内并暂停自动调整。
		setScale: function(self: Resolution, value: number)
		-- 传入实际帧耗时，单位为秒。挂接的后处理链会自动采样。
		sample: function(self: Resolution, seconds: number): number
		-- 保持宽高比，将缩放后的缓冲区尺寸限制在像素上限内。
		size: function(self: Resolution, width: number, height: number): integer, integer
	end

	record Pipeline
		const resolution: Resolution
		const width: integer
		const height: integer
		const hdr: boolean
		const readableDepth: boolean
		const disposed: boolean
		const error: string | nil
		exposure: number
		bloom: number
		threshold: number
		focus: number
		aperture: number
		dispose: function(self: Pipeline)
	end

	record Offscreen
		embed Pipeline
		render: function(self: Offscreen, output: RenderTarget)
	end

	resolution: function(options?: Options): Resolution
	-- 每个视图只能连接一条后处理链。释放时还原可见性和 HDR 模式。
	attach: function(view: View3D, camera: Camera, options?: Options): Pipeline
	-- 使用独立的目标缓冲区渲染，保留当前显示的相机和视图状态。
	offscreen: function(view: View3D, camera: Camera, options?: Options): Offscreen
end

return PostProcess3D
