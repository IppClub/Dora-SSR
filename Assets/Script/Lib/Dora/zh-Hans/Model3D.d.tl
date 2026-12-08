local Node3D = require("Node3D").Type
local Vec3 = require("Vec3").Type
local type Material3D = require("Material3DType")

-- glTF/GLB 模型节点，动画和材质按实例管理。
local record Model3D

	-- 继承自 `Node3D`。
	embed Node3D

	-- 默认为 false。设为 true 后，模型不可见或在视锥外时会跳过自动姿势、修饰器和网格更新。动画计时、事件和根运动仍会继续。
	updateWhenVisible: boolean

	-- 播放速度倍率。
	speed: number

	-- 当前动画片段的时长（秒）。
	const duration: number

	-- 播放时间（秒）。赋值可跳转到指定时间。
	elapsed: number

	-- 默认过渡时长（秒）。
	recovery: number

	-- 当前动画的名称，没有时为空字符串。
	const current: string

	-- 最近一次播完的动画名称，没有时为空字符串。
	const lastCompleted: string

	-- 是否正在播放动画。
	const playing: boolean

	-- 动画播放是否已暂停。
	const paused: boolean

	-- 动画片段数。
	const animationCount: integer

	-- 当前实例的材质槽数量。
	const materialCount: integer

	-- 按从 0 开始的索引获取动画片段名称，无效时返回空字符串。
	getAnimationName: function(self: Model3D, index: integer): string

	-- 获取指定动画片段的时长（秒），不存在时返回 0。
	getAnimationDuration: function(self: Model3D, name: string): number

	-- 检查导入的 glTF 节点是否存在。
	hasNode: function(self: Model3D, name: string): boolean

	-- 将用户创建的 Node3D 挂到导入节点下。
	attachToNode: function(self: Model3D, name: string, child: Node3D): boolean

	-- 获取模型空间包围盒的最小坐标。
	getLocalBoundsMin: function(self: Model3D): Vec3

	-- 获取模型空间包围盒的最大坐标。
	getLocalBoundsMax: function(self: Model3D): Vec3

	-- 获取世界空间包围盒的最小坐标。
	getWorldBoundsMin: function(self: Model3D): Vec3

	-- 获取世界空间包围盒的最大坐标。
	getWorldBoundsMax: function(self: Model3D): Vec3

	-- 按从 0 开始的索引获取当前实例的材质。
	getMaterial: function(self: Model3D, index: integer): Material3D | nil

	-- 播放指定片段，名称为空时播放默认片段。混合时间为负时使用 recovery。将 speed 设为负值即可倒放。返回片段时长（秒），失败时返回 0。
	play: function(self: Model3D, name?: string --[[""]], loop?: boolean --[[false]], blendTime?: number --[[-1.0]]): number

	-- 停止播放。传入 true 可恢复静止姿势。
	stop: function(self: Model3D, resetPose?: boolean --[[false]])

	-- 暂停动画播放。
	pause: function(self: Model3D)

	-- 恢复动画播放。
	resume: function(self: Model3D)

	-- 在动画片段的指定时间（秒）添加命名标记。
	addAnimationEvent: function(self: Model3D, clipName: string, time: number, eventName: string): boolean

	-- 清除指定片段的所有标记。
	clearAnimationEvents: function(self: Model3D, clipName: string)

	-- 设置结束回调，参数为片段名称。一次性叠加动画自然结束时也会触发。
	onAnimationEnd: function(self: Model3D, handler: function(clipName: string))

	-- 设置循环回调，参数为片段名称。每次循环回绕时触发，倒放时也会触发。
	onAnimationLoop: function(self: Model3D, handler: function(clipName: string))

	-- 设置标记事件回调，依次接收片段名称和事件名称。
	onAnimationEvent: function(self: Model3D, handler: function(clipName: string, eventName: string))

	-- 导入兼容的动画片段并返回导入数量。自动将同名骨骼的动作适配到目标骨架的静止姿势、朝向及比例。静止姿势一致时，原始动画保持不变。
	loadAnimations: function(self: Model3D, path: string): integer

	-- 在叠加层 1–8 上播放片段，返回时长（秒），失败时返回 0。
	playLayer: function(self: Model3D, layer: integer, name: string, loop?: boolean --[[false]], blendTime?: number --[[-1.0]]): number

	-- 停止叠加层，可指定淡出时间（秒）。
	stopLayer: function(self: Model3D, layer: integer, blendTime?: number --[[0.0]])

	-- 设置叠加层的混合权重。
	setLayerWeight: function(self: Model3D, layer: integer, weight: number)

	-- 设置叠加层是否采用加法混合。
	setLayerAdditive: function(self: Model3D, layer: integer, additive: boolean)

	-- 将叠加层限制到指定骨骼，可选包括其后代。传入空骨骼名称可清除遮罩。
	setLayerMask: function(self: Model3D, layer: integer, boneName: string, includeChildren?: boolean --[[true]]): boolean

	-- 播放一次性叠加动画，可限制到指定骨骼及其后代。淡入淡出时间以秒为单位。返回时长，失败时返回 0。
	playOneShot: function(self: Model3D, name: string, weight?: number --[[1.0]], fadeIn?: number --[[0.1]], fadeOut?: number --[[0.15]], maskBone?: string --[[""]]): number

	-- 停止一次性叠加动画，淡出时间以秒为单位。
	stopOneShot: function(self: Model3D, fadeOut?: number --[[0.1]])

	-- 清除基础移动层的一维混合空间。
	clearBlendSpace1D: function(self: Model3D)

	-- 在基础移动层的一维混合空间中添加一个动画采样点。所有片段共享同一个归一化相位。
	addBlendSpace1DPoint: function(self: Model3D, clipName: string, position: number): boolean

	-- 设置基础移动层一维混合空间的采样位置。
	setBlendSpace1DPosition: function(self: Model3D, position: number)

	-- 获取骨骼在世界空间中的位置，骨骼不存在时返回零向量。
	getBoneWorldPosition: function(self: Model3D, name: string): Vec3

	-- 获取骨骼在世界空间中的 XYZ 欧拉角（度），骨骼不存在时返回零向量。
	getBoneWorldAngles: function(self: Model3D, name: string): Vec3

	-- 按名称获取形变目标的权重，未找到时返回 0。
	getMorphWeight: function(self: Model3D, name: string): number

	-- 按名称覆盖形变目标的权重。名称不存在或权重不是有限数值时返回 false。
	setMorphWeight: function(self: Model3D, name: string, weight: number): boolean

	-- 清除所有形态目标权重覆盖。
	clearMorphWeights: function(self: Model3D)

	-- 从指定骨骼提取根运动。锁定会从可见姿势中移除相应通道。传入空骨骼名称可关闭根运动提取。
	setRootMotionBone: function(self: Model3D, boneName: string, lockXZ?: boolean --[[true]], lockY?: boolean --[[false]], lockRotation?: boolean --[[true]]): boolean

	-- 获取最近一次根运动的位移增量，使用指定骨骼的父级空间。
	getRootMotionDeltaPosition: function(self: Model3D): Vec3

	-- 获取最近一次根运动的旋转增量，以指定骨骼父级空间中的 XYZ 欧拉角（度）表示。
	getRootMotionDeltaAngles: function(self: Model3D): Vec3

	-- 让骨骼的局部前向轴朝向世界空间目标，最大转角以度为单位。
	setLookAt: function(self: Model3D, boneName: string, targetWorldPos: Vec3, weight?: number --[[1.0]], maxAngleDeg?: number --[[80.0]], forwardAxis?: Vec3 --[[Vec3(0.0, 0.0, 1.0)]]): boolean

	-- 清除指定骨骼的朝向修饰器。省略名称或传入空字符串可清除所有朝向修饰器。
	clearLookAt: function(self: Model3D, boneName?: string --[[""]])

	-- 根据世界空间中的目标位置和极点位置求解双骨骼 IK。
	setTwoBoneIK: function(self: Model3D, endBoneName: string, targetWorldPos: Vec3, poleWorldPos: Vec3, weight?: number --[[1.0]]): boolean

	-- 清除指定末端骨骼的 IK 修饰器。省略名称或传入空字符串可清除所有双骨 IK 修饰器。
	clearTwoBoneIK: function(self: Model3D, endBoneName?: string --[[""]])

	-- 为骨骼添加弹簧模拟，重力使用世界空间。
	addSpringBone: function(self: Model3D, boneName: string, stiffness?: number --[[12.0]], damping?: number --[[0.85]], gravity?: Vec3 --[[Vec3(0.0, -9.8, 0.0)]], radius?: number --[[0.05]]): boolean

	-- 添加附着在骨骼上的球形弹簧碰撞体，偏移量使用骨骼局部空间。
	addSpringCollider: function(self: Model3D, boneName: string, offset: Vec3, radius: number): boolean

	-- 清除所有弹簧骨骼和弹簧碰撞体。
	clearSpringBones: function(self: Model3D)
end

-- 创建 Model3D 实例。
local record Model3DClass
	type Type = Model3D

	-- 加载 glTF/GLB 模型，加载失败时返回 nil。
	metamethod __call: function(self: Model3DClass, path: string): Model3D | nil
end

local model3DClass: Model3DClass
return model3DClass
