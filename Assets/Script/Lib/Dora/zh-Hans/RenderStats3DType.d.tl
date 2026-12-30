-- View3D最近一次3D渲染所记录的统计信息。
local record RenderStats3D
	const sceneNodes: integer
	const visibleVisuals: integer
	const culledVisuals: integer
	const opaqueItems: integer
	const transparentItems: integer
	const drawCalls: integer
	const triangles: integer
	const programSwitches: integer
	const materialSwitches: integer
	const textureSwitches: integer
	const meshSwitches: integer
	const nodeCount: integer
	const visualCount: integer
	const modelCount: integer
	const modelInstanceCount: integer
	const meshCount: integer
	const staticMeshCount: integer
	const dynamicMeshCount: integer
	const materialCount: integer
	const textureCount: integer
	const animationCount: integer
	const environmentCount: integer
	const modelResidentBytes: integer
	const meshResidentBytes: integer
	const textureResidentBytes: integer
	const collectMicros: integer
	const sortMicros: integer
	const submitMicros: integer
	const uploadCommands: integer
	const uploadBytes: integer
	const uploadMicros: integer
	const uploadMaxCommandMicros: integer

	-- 所有阴影级联提交的绘制调用数，不包含在 drawCalls 中。
	const shadowDrawCalls: integer

	-- 所有阴影级联提交的三角形数，不包含在 triangles 中。
	const shadowTriangles: integer

	-- 阴影准备和提交的 CPU 耗时，单位为微秒。已包含在 collectMicros 中，不代表 GPU 耗时。
	const shadowMicros: integer
	-- 已加载的动画片段和骨架的估算驻留字节数。已包含在 modelResidentBytes 中。
	const animationResidentBytes: integer
	-- 本视图在裁剪前实际计算的关节矩阵数组数量。
	const jointPaletteCount: integer
	-- 本视图复用已有矩阵数组的额外蒙皮绘制单元数量。
	const jointPaletteReuses: integer
end

return RenderStats3D
