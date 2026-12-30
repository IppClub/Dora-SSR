local AudioSource = require("AudioSource").Type

-- 骨骼动画、镜头与材质工具，与 Dora.Cine3D 共享同一模块。
local record Cine3D

	-- 常量或随时间变化的标量。
	type Scalar = number | function(number): number

	-- 常量或随时间变化的向量。
	type Vector = {number} | function(number): {number}

	-- 采样指定时间的姿态数据块。
	type Rig = function(number): string | nil

	-- 局部姿态层。淡入淡出时长与起止时间使用相同单位。
	record Layer

		-- 有效区间的起点。
		first: number

		-- 有效区间的终点。
		last: number

		-- 动画层边界的淡入淡出时长。
		fade: number

		-- 对最终结果的影响权重。
		weight: Scalar

		-- 逐关节权重，索引从 1 开始。未指定的关节权重为零。
		mask: {Scalar}

		-- 按层内时间和时间线时间采样局部关节变换。
		sample: function(number, number): {{number}}
	end

	-- 模型空间中的双骨骼 IK 目标和极向量。
	record Goal

		-- 末端关节索引，从 0 开始。
		joint: integer

		-- 模型空间中的目标位置。
		target: Vector

		-- 控制弯曲平面的模型空间极向量。
		pole: Vector

		-- 对最终结果的影响权重。
		weight: Scalar
	end

	-- 材质参数轨道，浮点分量的起始位置从 1 开始。
	record Binding

		-- 起始浮点分量，编号从 1 开始。
		slot: integer

		-- 按时间排列的关键帧。
		keys: {{number}}

		-- 参数运算，可选 set、add 或 multiply。
		op: string

		-- 插值方式，可选 smooth、linear 或 step。
		mode: string
	end

	-- 每个关键帧依次包含时间、相机 XYZ、目标 XYZ、横滚角（弧度）、垂直视场角（度）和对焦距离。
	record Cut

		-- 镜头编号。
		id: number

		-- 镜头开始时间（秒）。
		start: number

		-- 镜头时长（秒）。
		duration: number

		-- 按时间排列的关键帧。
		keys: {{number}}

		-- 插值方式，可选 smooth、linear 或 step。
		mode: string

		-- 过渡时长（秒）。
		blend: number
	end

	-- 镜头调度器采样的相机状态。
	record Camera

		-- 镜头编号。
		id: number

		-- 列主序视图矩阵。
		view: {number}

		-- 镜头内已播放的秒数。
		seconds: number

		-- 镜头时长（秒）。
		duration: number

		-- 垂直视场角（度）。
		fov: number

		-- 对焦距离。
		focus: number
	end

	-- 按时间混合局部姿态。没有有效动画层时返回 nil。
	mixer: function(integer, {Layer}): Rig

	-- 打包单个骨架的混合姿态和最多八个 IK 目标。
	rig: function(count: integer, layers?: {Layer}, goals?: {Goal}): Rig

	-- 合并多个骨架的数据包，可附加尾部数据。
	rigs: function({Rig}): function(t: number, tail?: string): string

	-- 对初始材质参数执行设置、相加或相乘操作。
	material: function({Binding}): function(t: number, base: {number}, out?: {number}): {number}

	-- 按帧号采样相机，在镜头之间混合过渡。
	director: function(cuts: {Cut}, fps: number, offset?: number): function(integer): Camera | nil

	-- 镜头开始帧标记。
	record Mark

		-- 镜头编号。
		id: number

		-- 从 0 开始的首帧编号。
		first: integer
	end

	-- 按帧查询镜头调度表。
	record Timeline

		-- 按时间排列的镜头起始标记。
		marks: {Mark}

		-- 返回镜头编号、从 1 开始的分镜索引、已播放秒数和时长。首个镜头开始前返回 nil。
		shot: function(integer): number, integer, number, number
	end

	-- 每行以时间开头。插值方式可选 smooth（默认）、linear 或 step。
	track: function(keys: {{number}}, mode?: string): function(t: number, out?: {number}): {number}

	-- 列主序右手坐标系视图矩阵，横滚角使用弧度。
	lookAt: function(x: number, y: number, z: number, a: number, b: number, c: number, roll?: number, out?: {number}): {number}

	-- 沿相机光轴的有符号距离。
	depth: function({number}, number, number, number): number

	-- 每行依次为镜头编号、开始时间和持续时间，时间单位为秒。
	timeline: function(cuts: {{number}}, fps: number, offset?: number): Timeline

	record PerformanceTrack
		-- 用成对的演出秒数和局部秒数定义时间映射。默认跟随演出时钟。
		map: {{number}}
		mode: string
		sample: function(localTime: number, time: number)
	end

	record AudioClip
		-- 独占的已停止音源，创建时设置 autoRemove=false。
		source: AudioSource
		start: number
		-- 演出时钟中的结束秒数，不含结束点。默认为演出时长。
		finish: number
		offset: number
		-- 每行是演出秒数和线性增益，增益范围为 0 到 1。
		gain: {{number}}
	end

	record Event
		time: number
		name: string
	end

	record TransportOptions
		duration: number
		-- 逐帧控制与帧索引的帧率，默认为 60。
		fps: number
		tracks: {PerformanceTrack}
		audio: {AudioClip}
		-- 以首条音轨为参考，限制每次校时的幅度。默认为 true。
		syncAudio: boolean
		-- 按演出时间升序排列。同一时刻按数组顺序触发。
		events: {Event}
		onEvent: function(name: string, time: number)
	end

	record Transport
		const duration: number
		const fps: number
		const time: number
		const frame: integer
		const paused: boolean
		const ended: boolean
		const muted: boolean
		play: function()
		pause: function()
		stop: function()
		replay: function()
		setMuted: function(muted: boolean)
		update: function(dt: number)
		-- 只采样画面轨道，保持播放位置，不触发事件。
		sample: function(seconds: number)
		-- 定位时跳过事件。暂停期间只在恢复时定位一次音频。
		seek: function(seconds: number)
		-- 暂停后按正负帧数前进或后退。默认前进一帧。
		step: function(frames?: integer)
	end

	-- 创建暂停的多轨演出时钟。用 update(dt) 驱动，单位为秒。
	transport: function(options: TransportOptions): Transport
end
return Cine3D
