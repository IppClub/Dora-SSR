/// <reference path="es6-subset.d.ts" />
/// <reference path="lua.d.ts" />

declare module "Dora" {

interface BasicTyping<TypeName> {
	__basic__: TypeName;
}

type BasicType<TypeName, T = {}> = T & BasicTyping<TypeName>;

/** 可以存储在Array和Dictionary中的元素对象的基类。 */
class ContainerItem {
	protected constructor();
}

/**
 * 具有给定宽度和高度的尺寸对象。
 */
class Size extends ContainerItem {
	private constructor();

	/**
	 * 尺寸的宽度。
	 */
	width: number;

	/**
	 * 尺寸的高度。
	 */
	height: number;

	/**
	 * 设置尺寸的宽度和高度。
	 * @param width 尺寸的新宽度。
	 * @param height 尺寸的新高度。
	 */
	set(width: number, height: number): void;

	/**
	 * 检查两个尺寸是否相等。
	 * @param other 要比较的另尺寸。
	 * @returns 两个尺寸是否相等。
	 */
	equals(other: Size): boolean;

	/**
	 * 将尺寸乘以向量。
	 * @param vec 要乘以的向量。
	 * @returns 将尺寸乘以向量的结果。
	 * @example
	 * ```
	 * const halfSize = size.mul(Vec2(0.5, 0.5));
	 * ```
	 */
	mul(vec: Vec2): Size;
}

export namespace Size {
	export type Type = Size;
}

/**
 * 用于创建Size对象的类。
 */
interface SizeClass {
	/**
	 * 创建新的Size对象，给定宽度和高度。
	 *
	 * @param width 新尺寸的宽度（默认为0）。
	 * @param height 新尺寸的高度（默认为0）。
	 * @returns 新的Size对象。
	 * @example
	 * ```
	 * let size = Size(10, 20);
	 * ```
	 */
	(this: void, width?: number, height?: number): Size;

	/**
	 * 从现有的Size对象创建新的Size对象。
	 *
	 * @param other 用于创建新对象的现有Size对象。
	 * @returns 新的Size对象。
	 * @example
	 * ```
	 * let newSize = Size(existingSize);
	 * ```
	 */
	(this: void, other: Size): Size;

	/**
	 * 从Vec2对象创建新的Size对象。
	 *
	 * @param vec 用于创建新尺寸的向量，由Vec2对象表示。
	 * @returns 新的Size对象。
	 * @example
	 * ```
	 * let size = Size(Vec2(10, 20));
	 * ```
	 */
	(this: void, vec: Vec2): Size;

	/**
	 * 获取零尺寸对象。
	 */
	readonly zero: Size;
}

const sizeClass: SizeClass;
export {sizeClass as Size};

/**
 * 表示具有x和y分量的2D向量的类。
 */
class Vec2 extends ContainerItem {
	private constructor();

	/** 向量的x分量。 */
	readonly x: number;

	/** 向量的y分量。 */
	readonly y: number;

	/** 向量的长度。 */
	readonly length: number;

	/** 向量的平方长度。 */
	readonly lengthSquared: number;

	/** 向量与x轴之间的角度。 */
	readonly angle: number;

	/**
	 * 计算两个向量之间的距离。
	 * @param vec 要计算距离的另向量。
	 * @returns 两个向量之间的距离。
	 */
	distance(vec: Vec2): number;

	/**
	 * 计算两个向量之间的平方距离。
	 * @param vec 要计算平方距离的另向量。
	 * @returns 两个向量之间的平方距离。
	 */
	distanceSquared(vec: Vec2): number;

	/**
	 * 将向量标准化为长度为1。
	 * @returns 标准化的向量。
	 */
	normalize(): Vec2;

	/**
	 * 获取此向量的垂直向量。
	 * @returns 垂直向量。
	 */
	perp(): Vec2;

	/**
	 * 将向量限制在两个其他向量之间的范围内。
	 * @param from 范围的下限。
	 * @param to 范围的上限。
	 * @returns 限制后的向量。
	 */
	clamp(from: Vec2, to: Vec2): Vec2;

	/**
	 * 计算两个向量的点积。
	 * @param other 要计算点积的另一个向量。
	 * @returns 两个向量的点积。
	 */
	dot(other: Vec2): number;

	/**
	 * 将两个向量相加。
	 * @param other 要添加的另向量。
	 * @returns 两个向量的和。
	 */
	add(other: Vec2): Vec2;

	/**
	 * 从向量中减去另向量。
	 * @param other 要减去的向量。
	 * @returns 两个向量的差。
	 */
	sub(other: Vec2): Vec2;

	/**
	 * 逐元素地将两个向量相乘。
	 * @param other 要乘以的另向量。
	 * @returns 两个向量逐元素相乘的结果。
	 */
	mul(other: Vec2): Vec2;

	/**
	 * 将向量乘以标量。
	 * @param other 要乘以的标量。
	 * @returns 将向量乘以标量的结果。
	 */
	mul(other: number): Vec2;

	/**
	 * 将向量乘以Size对象。
	 * @param other 要乘以的Size对象。
	 * @returns 将向量乘以Size对象的结果。
	 */
	mul(other: Size): Vec2;

	/**
	 * 将向量除以标量。
	 * @param other 要除以的标量。
	 * @returns 将向量除以标量的结果。
	 */
	div(other: number): Vec2;

	/**
	 * 比较两个向量是否相等。
	 * @param other 要比较的另向量。
	 * @returns 两个向量是否相等。
	 */
	equals(other: Vec2): boolean;
}

export namespace Vec2 {
	export type Type = Vec2;
}

/**
 * 用于创建Vec2对象的类。
 */
interface Vec2Class {
	/**
	 * 从现有的Vec2对象创建新的Vec2对象。
	 *
	 * @param other 用于创建新对象的现有Vec2对象。
	 * @returns 新的Vec2对象。
	 * @example
	 * ```
	 * const newVec = Vec2(existingVec);
	 * ```
	 */
	(this: void, other: Vec2): Vec2;

	/**
	 * 使用给定的x和y分量创建新的Vec2对象。
	 *
	 * @param x 新向量的x分量。
	 * @param y 新向量的y分量。
	 * @returns 新的Vec2对象。
	 * @example
	 * ```
	 * const newVec = Vec2(10, 20);
	 * ```
	 */
	(this: void, x: number, y: number): Vec2;

	/**
	 * 从Size对象创建新的Vec2对象。
	 *
	 * @param size 用于创建新向量的Size对象。
	 * @returns 新的Vec2对象。
	 * @example
	 * ```
	 * const newVec = Vec2(Size(10, 20));
	 * ```
	 */
	(this: void, size: Size): Vec2;

	/**
	 * 获取零向量对象。
	 */
	readonly zero: Vec2;
}

const vec2: Vec2Class;
export {vec2 as Vec2};

/**
 * 表示具有x、y和z分量的3D向量的类。
 */
class Vec3 extends ContainerItem {
	private constructor();

	/** 向量的x分量。 */
	x: number;

	/** 向量的y分量。 */
	y: number;

	/** 向量的z分量。 */
	z: number;
}

export namespace Vec3 {
	export type Type = Vec3;
}

/**
 * 用于创建Vec3对象的类。
 */
interface Vec3Class {
	/**
	 * 使用给定的x、y和z分量创建新的Vec3对象。
	 *
	 * @param x 新向量的x分量。
	 * @param y 新向量的y分量。
	 * @param z 新向量的z分量。
	 * @returns 新的Vec3对象。
	 */
	(this: void, x: number, y: number, z: number): Vec3;
}

const vec3: Vec3Class;
export {vec3 as Vec3};

/** View3D最近一次3D渲染所记录的统计信息。 */
class RenderStats3D extends ContainerItem {
	private constructor();
	readonly sceneNodes: number;
	readonly visibleVisuals: number;
	readonly culledVisuals: number;
	readonly opaqueItems: number;
	readonly transparentItems: number;
	readonly drawCalls: number;
	readonly triangles: number;
	readonly programSwitches: number;
	readonly materialSwitches: number;
	readonly textureSwitches: number;
	readonly meshSwitches: number;
	readonly nodeCount: number;
	readonly visualCount: number;
	readonly modelCount: number;
	readonly modelInstanceCount: number;
	readonly meshCount: number;
	readonly staticMeshCount: number;
	readonly dynamicMeshCount: number;
	readonly materialCount: number;
	readonly textureCount: number;
	readonly animationCount: number;
	readonly environmentCount: number;
	readonly modelResidentBytes: number;
	readonly meshResidentBytes: number;
	readonly textureResidentBytes: number;
	readonly collectMicros: number;
	readonly sortMicros: number;
	readonly submitMicros: number;
	readonly uploadCommands: number;
	readonly uploadBytes: number;
	readonly uploadMicros: number;
	readonly uploadMaxCommandMicros: number;
	/** 所有阴影级联提交的绘制调用数，不包含在 drawCalls 中。 */
	readonly shadowDrawCalls: number;
	/** 所有阴影级联提交的三角形数，不包含在 triangles 中。 */
	readonly shadowTriangles: number;
	/** 阴影准备和提交的 CPU 耗时，单位为微秒。已包含在 collectMicros 中，不代表 GPU 耗时。 */
	readonly shadowMicros: number;
	/** 已加载的动画片段和骨架的估算驻留字节数。已包含在 modelResidentBytes 中。 */
	readonly animationResidentBytes: number;
	/** 本视图在裁剪前实际计算的关节矩阵数组数量。 */
	readonly jointPaletteCount: number;
	/** 本视图复用已有矩阵数组的额外蒙皮绘制单元数量。 */
	readonly jointPaletteReuses: number;
}

export {RenderStats3D};

/**
 * 矩形对象，具有左下角原点位置和大小。
 * 继承自 `ContainerItem`。
 */
class Rect extends ContainerItem {
	private constructor();

	// 矩形的原点位置。
	origin: Vec2;

	// 矩形的尺寸。
	size: Size;

	// 矩形原点的x坐标。
	x: number;

	// 矩形原点的y坐标。
	y: number;

	// 矩形的宽度。
	width: number;

	// 矩形的高度。
	height: number;

	// 矩形的上边缘的y轴坐标值。
	top: number;

	// 矩形的下边缘的y轴坐标值。
	bottom: number;

	// 矩形的左边缘的x轴坐标值。
	left: number;

	// 矩形的右边缘的x轴坐标值。
	right: number;

	// 矩形中心的x坐标。
	centerX: number;

	// 矩形中心的y坐标。
	centerY: number;

	// 矩形的下界（左下角坐标）。
	lowerBound: Vec2;

	// 矩形的上界（右上角坐标）。
	upperBound: Vec2;

	/**
	 * 设置矩形的属性。
	 * @param x 矩形原点的x坐标。
	 * @param y 矩形原点的y坐标。
	 * @param width 矩形的宽度。
	 * @param height 矩形的高度。
	 */
	set(x: number, y: number, width: number, height: number): void;

	/**
	 * 检查点是否在矩形内。
	 * @param point 要检查的点，由Vec2对象表示。
	 * @returns 点是否在矩形内。
	 */
	containsPoint(point: Vec2): boolean;

	/**
	 * 检查矩形是否与另矩形相交。
	 * @param rect 要检查相交的另矩形，由Rect对象表示。
	 * @returns 矩形是否相交。
	 */
	intersectsRect(rect: Rect): boolean;

	/**
	 * 检查两个矩形是否相等。
	 * @param other 要比较的另矩形，由Rect对象表示。
	 * @returns 两个矩形是否相等。
	 */
	equals(other: Rect): boolean;
}

export namespace Rect {
	export type Type = Rect;
}

/**
 * 用于创建矩形对象的类。
 */
interface RectClass {
	/**
	 * 所有属性都设置为0的矩形对象。
	 */
	readonly zero: Rect;

	/**
	 * 使用另矩形对象创建新的矩形对象。
	 * @param other 用于创建新矩形对象的另矩形对象。
	 * @returns 新的矩形对象。
	 */
	(this: void, other: Rect): Rect;

	/**
	 * 使用单独的属性创建新的矩形对象。
	 * @param x 矩形原点的x坐标。
	 * @param y 矩形原点的y坐标。
	 * @param width 矩形的宽度。
	 * @param height 矩形的高度。
	 * @returns 新的矩形对象。
	 */
	(this: void, x: number, y: number, width: number, height: number): Rect;

	/**
	 * 使用Vec2对象作为原点和Size对象作为大小创建新的矩形对象。
	 * @param origin 矩形的原点，由Vec2对象表示。
	 * @param size 矩形的大小，由Size对象表示。
	 * @returns 新的矩形对象。
	 */
	(this: void, origin: Vec2, size: Size): Rect;

	/**
	 * 创建所有属性都设置为0的新矩形对象。
	 * @returns 新的矩形对象。
	 */
	(this: void): Rect;
}

const rectClass: RectClass;
export {rectClass as Rect};

/** 具有红色、绿色和蓝色通道的颜色。 */
class Color3 {
	private constructor();

	/** 颜色的红色通道，应为0到255。 */
	r: number;

	/** 颜色的绿色通道，应为0到255。 */
	g: number;

	/** 颜色的蓝色通道，应为0到255。 */
	b: number;

	/**
	 * 将颜色转换为RGB整数值。
	 * @returns 转换后的RGB整数。
	 */
	toRGB(): number;
}

export namespace Color3 {
	export type Type = Color3;
}

/** 用于创建Color3对象的类。 */
interface Color3Class {
	/**
	 * 从RGB整数值创建新的`Color3`对象。
	 * @param rgb [可选] 用于创建颜色的RGB整数值。默认值为 0。
	 * 例如 0xffffff（白色），0xff0000（红色）。
	 * @returns 新的`Color3`对象。
	 */
	(this: void, rgb?: number): Color3;

	/**
	 * 从RGB颜色通道值创建新的`Color3`对象。
	 * @param r 红色通道值（0-255）。
	 * @param g 绿色通道值（0-255）。
	 * @param b 蓝色通道值（0-255）。
	 * @returns 新的`Color3`对象。
	 */
	(this: void, r: number, g: number, b: number): Color3;
}

const color3Class: Color3Class;
export {color3Class as Color3};

/**
 * 表示具有红色、绿色、蓝色和alpha通道的颜色。
 */
class Color {
	private constructor();

	// 颜色的红色通道，应为0到255。
	r: number;

	// 颜色的绿色通道，应为0到255。
	g: number;

	// 颜色的蓝色通道，应为0到255。
	b: number;

	// 颜色的alpha通道，应为0到255。
	a: number;

	/**
	 * alpha通道的另一种表示方式。
	 * 颜色的不透明度，范围从0到1。
	 */
	opacity: number;

	/**
	 * 将颜色转换为没有alpha通道的Color3值。
	 * @returns 转换后的Color3值。
	 */
	toColor3(): Color3;

	/**
	 * 将颜色转换为ARGB整数值。
	 * @returns 转换后的ARGB整数。
	 */
	toARGB(): number;
}

export namespace Color {
	export type Type = Color;
}

/**
 * 提供创建Color对象的方法。
 */
interface ColorClass {
	/**
	 * 使用Color3对象和alpha值创建新的Color对象。
	 * @param color 作为Color3对象的颜色。
	 * @param a [可选] 颜色的alpha值，范围从0到255。
	 * @returns 新的Color对象。
	 */
	(this: void, color: Color3, a?: number): Color;

	/**
	 * 从ARGB整数值创建新的`Color`对象。
	 * @param argb [可选] 用于创建颜色的ARGB整数值。默认值为 0。
	 * 例如 0xffffffff（不透明的白色），0x88ff0000（半透明的红色）
	 * @returns 新的`Color`对象。
	 */
	(this: void, argb?: number): Color;

	/**
	 * 从RGBA字符串创建新的`Color`对象。
	 * @param rgba 用于创建颜色的 RGBA 字符串，格式为"#RRGGBBAA"。
	 * @returns 新的`Color`对象。
	 */
	(this: void, rgba: string): Color;

	/**
	 * 从RGBA颜色通道值创建新的`Color`对象。
	 * @param r 红色通道值（0-255）。
	 * @param g 绿色通道值（0-255）。
	 * @param b 蓝色通道值（0-255）。
	 * @param a alpha通道值（0-255）。
	 * @returns 新的`Color`对象。
	 */
	(this: void, r: number, g: number, b: number, a: number): Color;
}

const colorClass: ColorClass;
export {colorClass as Color};

/** 游戏引擎运行的平台类型。 */
export const enum PlatformType {
	Windows = "Windows",
	Android = "Android",
	macOS = "macOS",
	iOS = "iOS",
	Linux = "Linux",
	Web = "Web",
	Unknown = "Unknown"
}

/**
 * 管理应用程序信息的单例类。
 */
interface App {
	/** 当前系统主题。返回 dark、light 或 unknown，未知时沿用游戏默认主题。 */
	readonly systemTheme: "dark" | "light" | "unknown";
	/** 系统估计的设备形态。部分平台会将掌机报告为 desktop，请单独判断输入设备。 */
	readonly deviceFormFactor: "desktop" | "laptop" | "phone" | "tablet" | "console" | "handheld" | "watch" | "tv" | "headset" | "car" | "unknown";

	/** 引擎运行到当前时间经过的帧数。 */
	readonly frame: number;

	/** 渲染主帧的缓冲纹理的大小。 */
	readonly bufferSize: Size;

	/**
	 * 屏幕的逻辑视觉大小。
	 * 视觉大小仅在应用程序窗口大小更改时更改。
	 */
	readonly visualSize: Size;

	/** 不受系统栏、屏幕挖孔和圆角遮挡的可绘制安全区域。 */
	readonly safeArea: Rect;

	/**
	 * 设备显示的像素密度比。
	 * 等于渲染缓冲纹理的像素大小除以应用程序窗口的大小。
	 */
	readonly devicePixelRatio: number;

	/** 游戏引擎当前运行的平台。 */
	readonly platform: PlatformType;

	/**
	 * 游戏引擎的版本字符串。
	 * 格式为“v0.0.0.0”。
	*/
	readonly version: string;

	/** 当前运行中的 Dora 可执行程序的绝对路径。 */
	readonly executablePath: string;

	/**
	 * 自从上一帧游戏更新以来间隔的时间（以秒为单位）。
	 * 在同游戏帧中多次调用时得到的是常数。
	*/
	readonly deltaTime: number;

	/** 从当前游戏帧开始到本次API调用经过的时间（以秒为单位）。 */
	readonly elapsedTime: number;

	/**
	 * 游戏引擎直到上一帧结束为止，已经运行的总时间（以秒为单位）。
	 * 在同游戏帧中多次调用时得到的是常数。
	 */
	readonly totalTime: number;

	/**
	 * 直到调用该API为止，游戏引擎已经运行的总时间（以秒为单位）。
	 * 在同游戏帧中多次调用时得到递增的数字。
	 */
	readonly runningTime: number;

	/**
	 * Mersenne Twister 引擎生成的均匀分布 32 位无符号整数，取值范围为 0 到 4,294,967,295（含两端）。
	 * 该值不是 [0, 1] 范围的归一化随机数。如需归一化随机值，请将其除以 4,294,967,295。
	 * 相同的种子会在所有平台上生成相同的随机数序列。
	 */
	readonly rand: number;

	/**
	 * 游戏引擎可以运行的最大有效帧率。
	 * 最大有效帧率是通过设备屏幕的最大刷新率推断出来的。
	 */
	readonly maxFPS: number;

	/** 游戏引擎是否运行在调试模式下。 */
	readonly debugging: boolean;

	/** 操作系统是否因无障碍设置而要求减少动态效果。 */
	readonly reducedMotion: boolean;

	/** 引擎内置的C++测试的测试名称（用于辅助引擎本身开发）。 */
	readonly testNames: string[];

	/** 当前系统的语言环境字符串，格式例如：`zh-Hans`，`en`. */
	locale: string;

	/** Dora SSR的主题颜色。 */
	themeColor: Color;

	/** 随机数种子。 */
	seed: number;

	/**
	 * 游戏引擎应该运行的目标帧率。
	 * 仅在`fpsLimited`设置为true时有效。
	 */
	targetFPS: number;

	/**
	 * 游戏引擎是否自动限制帧率。
	 * 启用后，原生平台按 `targetFPS` 限制帧率，先休眠，临近下一帧时才短暂轮询时钟。
	 * Web 端由浏览器调度帧。
	 */
	fpsLimited: boolean;

	/**
	 * 游戏引擎当前是否处于闲置状态。
	 * 在原生平台上启用后，逻辑线程在帧间休眠以减轻 CPU 负载。系统定时误差可能导致丢帧。
	 * 在原生平台上，启动器的 Web IDE 连接提示页空闲一秒后每秒最多刷新 15 次。传统项目列表连续三秒没有交互后也会采用这个上限。收到请求时会唤醒逻辑线程，`targetFPS` 的设置保持不变。
	 */
	idled: boolean;

	/**
	 * 游戏引擎是否运行在全屏模式下。
	 * 在Android和iOS平台上无法设置此属性。
	 */
	fullScreen: boolean;

	/**
	 * 游戏引擎的窗口是否始终在最上层。
	 * 在Android和iOS平台上无法设置此属性。
	 */
	alwayOnTop: boolean;

	/**
	 * 游戏引擎是否运行在开发模式下。
	 * 在开发模式下 `App:shutdown()` 函数会发出一个 "AppEvent" 全局事件，类型为 "Shutdown"，而不是关闭游戏引擎。
	 */
	devMode: boolean;

	/**
	 * 在 macOS、Windows 和 Android 上启用内嵌 Web IDE、悬浮按钮和切换快捷键。
	 * 默认关闭，Dora 开发入口会按设置启用。打包作品需显式开启。
	 * 关闭时释放 IDE 界面并恢复引擎焦点；按需运行的后台编译器不受此配置影响。
	 */
	webIDEEnabled: boolean;

	/**
	 * 应用程序窗口大小。
	 * 由于显示设备的DPI不同，可能会与实际的可视大小有差异。
	 * 在Android和iOS平台上无法设置此属性。
	 */
	winSize: Size;

	/**
	 * 应用程序窗口的位置。
	 * 在Android和iOS平台上无法设置此属性。
	 */
	winPosition: Vec2;

	/**
	 * 运行特定的包含在引擎中的C++测试函数。
	 * @param name 要运行的测试的名称。
	 * @return 测试是否成功运行。
	 */
	runTest(name: string): boolean;

	/**
	 * 在系统默认的浏览器中打开指定的URL地址。
	 * @param url 要打开的URL地址。
	 */
	openURL(url: string): void;

	/** 在设备支持时触发指定秒数的振动。 */
	vibrate(seconds: number): void;

	/** 将文本复制到系统剪贴板。 */
	setClipboardText(text: string): void;

	/** 获取系统剪贴板文本；不可用时返回空字符串。 */
	getClipboardText(): string;

	/**
	 * 安装引擎更新。
	 * @param path 更新的绝对路径。Windows 接受解压后的便携包目录或 MSI 文件；MSI 安装版须通过 MSI 更新。
	 */
	install(path: string): void;

	/**
	 * 保存所有引擎日志到指定的文件路径为单个文件。
	 * @param path 要保存日志文件的路径。
	 * @returns 日志文件是否保存成功。
	 */
	saveLog(path: string): boolean;

	/** 请求保存主backbuffer截图，并返回实际输出的TGA路径。 */
	saveScreenshot(filename: string): string;

	/**
	 * 打开文件对话框。移动端支持选择 ZIP 文件；文件夹选择仅限桌面端。
	 * @param folderOnly 是否仅允许选择文件夹。
	 * @param callback 当文件对话框关闭时调用的回调函数。回调函数应接受一个字符串参数，该参数为选中的文件或文件夹的路径。如果用户取消对话框，则返回空字符串。
	 * @param extensions 桌面端扩展名筛选，不带点、以逗号分隔（如 "zip" 或 "png,jpg"）；省略时保留默认筛选。选择文件夹及移动端忽略此参数。
	 */
	openFileDialog(folderOnly: boolean, callback: (this: void, path: string) => void, extensions?: string): void;

	/** 在移动端打开系统分享面板，桌面端打开所在目录。返回 true 表示已发起操作，不代表已送达。 */
	shareFile(path: string): boolean;
	/** 在移动端打开导出文件选择器，桌面端打开所在目录。返回 true 表示已发起操作，不代表已保存。 */
	saveFileDialog(path: string): boolean;
	/** 取出下一个外部打开的文件路径，无文件时返回空字符串。使用前必须验证文件。 */
	takeReceivedFile(): string;


	/**
	 * 估算一段文本大致会消耗多少 LLM token。
	 * 默认情况下，ASCII 字符按约 0.4 token/字符估算，非 ASCII 字符按 2 token/字符估算。
	 * @param text 要估算的文本。
	 * @param asciiTokensPerChar 可选的 ASCII 字符系数，默认 0.4。
	 * @param nonAsciiTokensPerChar 可选的非 ASCII 字符系数，默认 2.0。
	 * @returns 估算得到的 token 数量。
	 */
	estimateTokens(text: string, asciiTokensPerChar?: number, nonAsciiTokensPerChar?: number): number;

	/**
	 * 关闭并退出游戏引擎。
	 * 当 `devMode` 设置为 true 时，该函数只会发出一个 "AppEvent" 全局事件，类型为 "Shutdown"，而不是关闭游戏引擎。
	 * 该函数在Android和iOS平台不会真正关闭游戏引擎，以遵循移动平台上应用程序规范。
	 */
	shutdown(): void;
}

const app: App;
export {app as App};

/** 被Lua虚拟机管理的C++对象的基类。 */
class Object extends ContainerItem {
	protected constructor();

	/** C++对象的ID。 */
	readonly id: number;

	/** C++对象的Lua引用ID。 */
	readonly ref: number;
}

export namespace Object {
	export type Type = Object;
}

/** 用于访问C++对象管理相关信息的静态类。 */
interface ObjectClass {
	/** 现存的C++对象的总数。 */
	readonly count: number;

	/** 曾经创建的C++对象的最大数量。 */
	readonly maxCount: number;

	/** 现存的对C++对象的Lua引用的总数。 */
	readonly luaRefCount: number;

	/** 曾经创建的Lua引用的最大数量。 */
	readonly maxLuaRefCount: number;

	/** Lua引用的C++函数调用对象的数量。 */
	readonly callRefCount: number;

	/** 曾经创建的C++函数调用引用的最大数量。 */
	readonly maxCallRefCount: number;
}

const objectClass: ObjectClass;
export {objectClass as Object};

/** 动作定义对象的类型。 */
type ActionDef = BasicType<'ActionDef'>;

export namespace ActionDef {
	export type Type = ActionDef;
}

/** 表示可以在节点上运行的动作对象的类 */
interface Action extends Object {
	/** 动作的持续时间 */
	readonly duration: number;

	/** 动作是否正在运行 */
	readonly running: boolean;

	/** 动作是否当前已暂停 */
	readonly paused: boolean;

	/** 动作是否应该反向运行 */
	reversed: boolean;

	/**
	 * 动作应该以何种速度运行
	 * 设置为1.0以获得正常速度，设置为2.0以获得两倍的速度
	 */
	speed: number;

	/** 暂停动作 */
	pause(): void;

	/** 恢复动作 */
	resume(): void;

	/**
	 * 更新动作的状态
	 * @param elapsed 更新动作所需的已过去的时间（以秒为单位）
	 * @param reversed 是否应该反向更新动作（默认为false）
	 */
	updateTo(elapsed: number, reversed?: boolean): void;
}

export namespace Action {
	export type Type = Action;
}

/** 用于创建可以在节点上运行的动作的类 */
interface ActionClass {
	/**
	 * 根据给定的定义创建新的动作
	 * @param actionDef 动作的定义
	 * @returns 新的动作对象
	 */
	(this: void, actionDef: ActionDef): Action;
}

export const actionClass: ActionClass;
export {actionClass as Action};

/** 缓动函数对象的类型。 */
export type EaseFunc = BasicType<'EaseFunc', number>;

/** 获取缓动函数对象的接口。 */
interface EaseClass {
	/** 应用线性变化率的缓动函数。 */
	Linear: EaseFunc;

	/** 开始慢，然后快速加速的缓动函数。 */
	InQuad: EaseFunc;

	/** 缓动函数，开始快，然后快速减速。 */
	OutQuad: EaseFunc;

	/** 缓动函数，开始慢，然后加速，然后减速。 */
	InOutQuad: EaseFunc;

	/** 缓动函数，开始快，然后减速，然后加速。 */
	OutInQuad: EaseFunc;

	/** 缓动函数，开始慢，然后逐渐加速。 */
	InCubic: EaseFunc;

	/** 缓动函数，开始快，然后逐渐减速。 */
	OutCubic: EaseFunc;

	/** 缓动函数，开始慢，然后加速，然后减速。 */
	InOutCubic: EaseFunc;

	/** 缓动函数，开始快，然后减速，然后加速。 */
	OutInCubic: EaseFunc;

	/** 缓动函数，开始慢，然后急剧加速。 */
	InQuart: EaseFunc;

	/** 缓动函数，开始快，然后急剧减速。 */
	OutQuart: EaseFunc;

	/** 缓动函数，开始慢，然后急剧加速，然后急剧减速。 */
	InOutQuart: EaseFunc;

	/** 缓动函数，开始快，然后急剧减速，然后急剧加速。 */
	OutInQuart: EaseFunc;

	/** 缓动函数，开始慢，然后极快地加速。 */
	InQuint: EaseFunc;

	/** 缓动函数，开始快，然后极快地减速。 */
	OutQuint: EaseFunc;

	/** 缓动函数，开始慢，然后极快地加速，然后极快地减速。 */
	InOutQuint: EaseFunc;

	/** 缓动函数，开始快，然后极快地减速，然后极快地加速。 */
	OutInQuint: EaseFunc;

	/** 缓动函数，开始慢，然后逐渐加速，然后再次减速。 */
	InSine: EaseFunc;

	/** 缓动函数，开始快，然后逐渐减速，然后再次减速。 */
	OutSine: EaseFunc;

	/** 缓动函数，开始慢，然后逐渐加速，然后逐渐减速。 */
	InOutSine: EaseFunc;

	/** 缓动函数，开始快，逐渐减速，然后逐渐加速。 */
	OutInSine: EaseFunc;

	/** 缓动函数，开始极慢，然后以指数方式加速。 */
	InExpo: EaseFunc;

	/** 缓动函数，开始极快，然后以指数方式减速。 */
	OutExpo: EaseFunc;

	/** 缓动函数，开始极慢，以指数方式加速，然后以指数方式减速。 */
	InOutExpo: EaseFunc;

	/** 缓动函数，开始极快，以指数方式减速，然后以指数方式加速。 */
	OutInExpo: EaseFunc;

	/** 缓动函数，开始慢，以圆形方式逐渐加速。 */
	InCirc: EaseFunc;

	/** 缓动函数，开始快，以圆形方式逐渐减速。 */
	OutCirc: EaseFunc;

	/** 缓动函数，开始慢，以圆形方式逐渐加速，然后以圆形方式逐渐减速。 */
	InOutCirc: EaseFunc;

	/** 缓动函数，开始快，以圆形方式逐渐减速，然后以圆形方式逐渐加速。 */
	OutInCirc: EaseFunc;

	/** 缓动函数，开始慢，以指数方式加速，超过目标然后返回。 */
	InElastic: EaseFunc;

	/** 缓动函数，开始快，以指数方式减速，超过目标然后返回。 */
	OutElastic: EaseFunc;

	/** 缓动函数，开始慢，以指数方式加速，超过目标然后返回，然后以指数方式减速，再次超过目标然后返回。 */
	InOutElastic: EaseFunc;

	/** 缓动函数，开始快速，指数级地减速，超过目标然后返回，然后指数级地加速，再次超过目标然后返回。 */
	OutInElastic: EaseFunc;

	/** 缓动函数，开始慢，然后急剧向后加速，最后返回到目标。 */
	InBack: EaseFunc;

	/** 缓动函数，开始快，然后急剧向后减速，最后返回到目标。 */
	OutBack: EaseFunc;

	/** 缓动函数，开始慢，急剧向后加速，然后急剧向前减速，最后返回到目标。 */
	InOutBack: EaseFunc;

	/** 缓动函数，开始快，急剧向后减速，然后急剧向前加速，最后返回到目标。 */
	OutInBack: EaseFunc;

	/** 缓动函数，开始慢，然后在弹跳的动作中加速，最后在目标上稳定下来。 */
	InBounce: EaseFunc;

	/** 缓动函数，开始快，然后在弹跳的动作中减速，最后在目标上稳定下来。 */
	OutBounce: EaseFunc;

	/** 缓动函数，开始慢，在弹跳的动作中加速，然后在弹跳的动作中减速，最后在目标上稳定下来。 */
	InOutBounce: EaseFunc;

	/** 缓动函数，开始快，在弹跳的动作中减速，然后在弹跳的动作中加速，最后在目标上稳定下来。 */
	OutInBounce: EaseFunc;

	/**
	 * 在给定的时间内对给定的值应用缓动函数。
	 * @param easing 要应用的缓动函数。
	 * @param time 要应用缓动函数的时间，应在0和1之间。
	 * @returns 将缓动函数应用于值的结果。
	 */
	func(easing: EaseFunc, time: number): number;
}

export const Ease: EaseClass;

/**
 * 创建动作定义，该动作将持续改变节点的X锚点。
 * @param duration 动画的持续时间（以秒为单位）。
 * @param from 锚点的起始值。
 * @param to 锚点的结束值。
 * @param easing [可选] 用于动画的缓动函数。如果未指定，默认为Ease.Linear。
 * @returns 可用于在节点上运行动画的动作定义对象。
 */
export function AnchorX(
	this: void,
	duration: number,
	from: number,
	to: number,
	easing?: EaseFunc // 默认为Ease.Linear
): ActionDef;

/**
 * 创建动作定义，该动作将持续改变节点的Y锚点。
 * @param duration 动画的持续时间（以秒为单位）。
 * @param from 锚点的起始值。
 * @param to 锚点的结束值。
 * @param easing [可选] 用于动画的缓动函数。如果未指定，默认为Ease.Linear。
 * @returns 可用于在节点上运行动画的动作定义对象。
 */
export function AnchorY(
	this: void,
	duration: number,
	from: number,
	to: number,
	easing?: EaseFunc // 默认为Ease.Linear
): ActionDef;

/**
 * 创建动作定义，该动作将持续改变节点的角度。
 * @param duration 动画的持续时间（以秒为单位）。
 * @param from 角度的起始值（以度为单位）。
 * @param to 角度的结束值（以度为单位）。
 * @param easing [可选] 用于动画的缓动函数。如果未指定，默认为Linear。
 * @returns 可用于在节点上运行动画的动作定义对象。
 */
export function Angle(
	this: void,
	duration: number,
	from: number,
	to: number,
	easing?: EaseFunc // 默认为Linear
): ActionDef;

/**
 * 创建动作定义，该动作将持续改变节点的x轴旋转角度。
 * @param duration 动画的持续时间（以秒为单位）。
 * @param from X轴旋转角度的起始值（以度为单位）。
 * @param to X轴旋转角度的结束值（以度为单位）。
 * @param easing [可选] 用于动画的缓动函数。如果未指定，默认为Ease.Linear。
 * @returns 可用于在节点上运行动画的动作定义对象。
 */
export function AngleX(
	this: void,
	duration: number,
	from: number,
	to: number,
	easing?: EaseFunc // Ease.Linear
): ActionDef;

/**
 * 创建动作定义，该动作将持续改变节点的y轴旋转角度。
 * @param duration 动画的持续时间（以秒为单位）。
 * @param from Y轴旋转角度的起始值（以度为单位）。
 * @param to Y轴旋转角度的结束值（以度为单位）。
 * @param easing [可选] 用于动画的缓动函数。如果未指定，默认为Ease.Linear。
 * @returns 可用于在节点上运行动画的动作定义对象。
 */
export function AngleY(
	this: void,
	duration: number,
	from: number,
	to: number,
	easing?: EaseFunc // Ease.Linear
): ActionDef;

/**
 * 创建动作定义，该动作在动画时间线中产生延迟。
 * @param duration 延迟的持续时间（以秒为单位）。
 * @returns 代表动画时间线中延迟的动作定义对象。
 */
export function Delay(this: void, duration: number): ActionDef;

/**
 * 创建动作定义，该动作将触发事件。
 * @param name 要触发的事件的名称。
 * @param param 传递给事件的参数。 (默认: "")
 * @returns 创建的 `ActionDef`。
 * @example
 * 通过从执行动作的节点注册事件来获取此事件。
 * ```
 * node.slot("EventName", function(param: string) {
 * 	print("EventName triggered with param", param);
 * });
 * node.perform(Sequence(
 * 	Delay(3),
 * 	Event("EventName", "Hello")
 * ));
 * ```
 */
export function Event(this: void, name: string, param?: string): ActionDef;

/**
* 创建动作定义，该动作将持续改变节点的宽度。
* @param duration 动画的持续时间（以秒为单位）。
* @param from 节点的起始宽度值。
* @param to 节点的结束宽度值。
* @param easing [可选] 用于动画的缓动函数。如果未指定，默认为Ease.Linear。
* @returns 可用于在节点上运行动画的动作定义对象。
*/
export function Width(
	this: void,
	duration: number,
	from: number,
	to: number,
	easing?: EaseFunc
): ActionDef;

/**
 * 创建动作定义，该动作将持续改变节点的高度。
 * @param duration 动画的持续时间（以秒为单位）。
 * @param from 节点的起始高度值。
 * @param to 节点的结束高度值。
 * @param easing [可选] 用于动画的缓动函数。如果未指定，默认为Ease.Linear。
 * @returns 可用于在节点上运行动画的动作定义对象。
 */
export function Height(this: void, duration: number, from: number, to: number, easing?: EaseFunc): ActionDef;

/**
 * 创建动作定义，该动作将隐藏节点。
 * @returns 可用于隐藏节点的动作定义对象。
 */
export function Hide(this: void): ActionDef;

/**
* 创建动作定义，该动作将显示节点。
* @returns 可用于显示节点的动作定义对象。
*/
export function Show(this: void): ActionDef;

/**
 * 创建动作定义，该动作将持续改变节点的位置。
 * @param duration 动画的持续时间（以秒为单位）。
 * @param from 节点的起始位置。
 * @param to 节点的结束位置。
 * @param easing [可选] 用于动画的缓动函数。如果未指定，默认为Ease.Linear。
 * @returns 可用于在节点上运行动画的动作定义对象。
 */
export function Move(this: void, duration: number, from: Vec2, to: Vec2, easing?: EaseFunc): ActionDef;

/**
 * 创建动作定义，该动作将持续改变节点的不透明度。
 * @param duration 动画的持续时间（以秒为单位）。
 * @param from 节点的起始不透明度值（0-1.0）。
 * @param to 节点的结束不透明度值（0-1.0）。
 * @param easing [可选] 用于动画的缓动函数。如果未指定，默认为Ease.Linear。
 * @returns 可用于在节点上运行动画的动作定义对象。
 */
export function Opacity(this: void, duration: number, from: number, to: number, easing?: EaseFunc): ActionDef;

/**
 * 创建动作定义，该动作将持续改变节点的旋转。
 * 滚动动画将确保节点通过最小旋转角度旋转到目标角度。
 * @param duration 动画的持续时间（以秒为单位）。
 * @param from 节点的起始滚动值（以度为单位）。
 * @param to 节点的结束滚动值（以度为单位）。
 * @param easing [可选] 用于动画的缓动函数。如果未指定，默认为Ease.Linear。
 * @returns 可用于在节点上运行动画的动作定义对象。
 */
export function Roll(this: void, duration: number, from: number, to: number, easing?: EaseFunc): ActionDef;

/**
 * 创建动作定义，该动作将持续改变节点的x轴和y轴缩放。
 * @param duration 动画的持续时间（以秒为单位）。
 * @param from x轴和y轴缩放的起始值。
 * @param to x轴和y轴缩放的结束值。
 * @param easing [可选] 用于动画的缓动函数。如果未指定，默认为Ease.Linear。
 * @returns 可用于在节点上运行动画的动作定义对象。
 */
export function Scale(this: void, duration: number, from: number, to: number, easing?: EaseFunc): ActionDef;

/**
 * 创建动作定义，该动作将持续改变节点的X轴缩放。
 * @param duration 动画的持续时间（以秒为单位）。
 * @param from x轴缩放的起始值。
 * @param to x轴缩放的结束值。
 * @param easing [可选] 用于动画的缓动函数。如果未指定，默认为Ease.Linear。
 * @returns 可用于在节点上运行动画的动作定义对象。
 */
export function ScaleX(this: void, duration: number, from: number, to: number, easing?: EaseFunc): ActionDef;

/**
 * 创建动作定义，该动作将持续改变节点的Y轴缩放。
 * @param duration 动画的持续时间（以秒为单位）。
 * @param from y轴缩放的起始值。
 * @param to y轴缩放的结束值。
 * @param easing [可选] 用于动画的缓动函数。如果未指定，默认为Ease.Linear。
 * @returns 可用于在节点上运行动画的动作定义对象。
 */
export function ScaleY(
	this: void,
	duration: number,
	from: number,
	to: number,
	easing?: EaseFunc
): ActionDef;

/**
* 创建动作定义，该动作将持续改变节点沿X轴的倾斜。
* @param duration 动画的持续时间（以秒为单位）。
* @param from 节点在x轴上的起始倾斜值（以度为单位）。
* @param to 节点在x轴上的结束倾斜值（以度为单位）。
* @param easing [可选] 用于动画的缓动函数。如果未指定，默认为Ease.Linear。
* @returns 可用于在节点上运行动画的动作定义对象。
*/
export function SkewX(
	this: void,
	duration: number,
	from: number,
	to: number,
	easing?: EaseFunc
): ActionDef;

/**
* 创建动作定义，该动作将持续改变节点沿Y轴的倾斜。
* @param duration 动画的持续时间（以秒为单位）。
* @param from 节点在y轴上的起始倾斜值（以度为单位）。
* @param to 节点在y轴上的结束倾斜值（以度为单位）。
* @param easing [可选] 用于动画的缓动函数。如果未指定，默认为Ease.Linear。
* @returns 可用于在节点上运行动画的动作定义对象。
*/
export function SkewY(
	this: void,
	duration: number,
	from: number,
	to: number,
	easing?: EaseFunc
): ActionDef;

/**
 * 创建动作定义，该动作将持续改变节点的X坐标位置。
 * @param duration 动画的持续时间（以秒为单位）。
 * @param from 节点的起始X坐标位置。
 * @param to 节点的结束X坐标位置。
 * @param easing [可选] 用于动画的缓动函数。如果未指定，默认为Ease.Linear。
 * @returns 可用于在节点上运行动画的动作定义对象。
 */
export function X(
	this: void,
	duration: number,
	from: number,
	to: number,
	easing?: EaseFunc // 默认值: Ease.Linear
): ActionDef;

/**
 * 创建动作定义，该动作将持续改变节点的Y坐标位置。
 * @param duration 动画的持续时间（以秒为单位）。
 * @param from 节点的起始Y坐标位置。
 * @param to 节点的结束Y坐标位置。
 * @param easing [可选] 用于动画的缓动函数。如果未指定，默认为Ease.Linear。
 * @returns 可用于在节点上运行动画的动作定义对象。
 */
export function Y(
	this: void,
	duration: number,
	from: number,
	to: number,
	easing?: EaseFunc // 默认值: Ease.Linear
): ActionDef;

/**
 * 创建动作定义，该动作将持续改变节点的Z坐标位置。
 * @param duration 动画的持续时间（以秒为单位）。
 * @param from 节点的起始Z坐标位置。
 * @param to 节点的结束Z坐标位置。
 * @param easing [可选] 用于动画的缓动函数。如果未指定，默认为Ease.Linear。
 * @returns 可用于在节点上运行动画的动作定义对象。
 */
export function Z(
	this: void,
	duration: number,
	from: number,
	to: number,
	easing?: EaseFunc // 默认值: Ease.Linear
): ActionDef;

/**
* 创建动作定义，该动作并行运行一组动作。
* @param actions 要并行运行的一组动作定义对象。
* @returns 可用于在节点上运行动作组的动作定义对象。
*/
export function Spawn(this: void, ...actions: ActionDef[]): ActionDef;

/**
 * 创建动作定义，该动作顺序执行一系列其它动作。
 * @param actions 要按顺序执行的一组动作定义对象。
 * @returns 可用于在节点上运行动作序列的动作定义对象。
 */
export function Sequence(this: void, ...actions: ActionDef[]): ActionDef;

/**
 * 用于创建一个帧动画，可以指定每个动画帧的持续帧数。只能在 Sprite 节点上使用。
 * @param clipStr 包含加载纹理文件格式的字符串，可以是 "Image/file.png" 和 "Image/items.clip|itemA"，支持的图片文件格式有：jpg、png、webp（静态）、dds、pvr、ktx。
 * @param duration 动画的持续时间。
 * @param frames [可选] 每个动画帧的持续帧数。每个动画帧的持续帧数应该与图片序列中的帧数相匹配。
 * @returns 返回新的动作定义。
 */
export function Frame(this: void, clipStr: string, duration: number, frames?: number[]): ActionDef

/**
 * 支持在数组对象存储数据类型。
 * 可以是整数，数字，布尔值，字符串，线程，继承自`ContainerItem`的对象。
 */
export type Item = number | boolean | string | LuaThread | ContainerItem;

/**
 * 支持各种操作的数组数据结构。
 * 数组类设计为基于1的索引，这意味着数组中的第一个项目的索引为1。
 * 这与作为数组使用的Lua表容器的行为相同。
 */
class Array extends Object {
	private constructor();

	/** 数组中的元素数量。 */
	readonly count: number;

	/** 数组是否为空。 */
	readonly empty: boolean;

	/**
	 * 将另数组中的所有元素添加到此数组的末尾。
	 * @param other 另数组对象。
	 */
	addRange(other: Array): void;

	/**
	 * 从此数组中移除所有也在另数组中的元素。
	 * @param other 另数组对象。
	 */
	removeFrom(other: Array): void;

	/** 从数组中移除所有元素。 */
	clear(): void;

	/** 反转数组中元素的顺序。 */
	reverse(): void;

	/** 从数组末尾移除预留内存空间。用于释放此数组持有的未使用的内存。 */
	shrink(): void;

	/**
	 * 交换两个给定索引处的元素。
	 * @param indexA 第一个索引。
	 * @param indexB 第二个索引。
	 */
	swap(indexA: number, indexB: number): void;

	/**
	 * 移除给定索引处的元素。
	 * @param index 要移除的索引。
	 * @returns 如果移除了元素，则返回true，否则返回false。
	 */
	removeAt(index: number): boolean;

	/**
	 * 移除给定索引处的元素，可能会改变剩余元素的顺序。
	 * @param index 要移除的索引。
	 * @returns 如果移除了元素，则返回true，否则返回false。
	 */
	fastRemoveAt(index: number): boolean;

	/**
	 * 对数组中的每个元素调用给定的函数。
	 * 应返回false以继续迭代，返回true以停止。
	 * 在迭代过程中，数组中的元素不能被添加或删除。
	 * @param func 要为每个元素调用的函数。
	 * @returns 如果迭代完成，则返回false，如果被函数中断，则返回true。
	 */
	each(func: (this: void, item: Item) => boolean): boolean;

	/** 数组中的第一个元素。 */
	readonly first: Item;

	/** 数组中的最后一个元素。 */
	readonly last: Item;

	/** 数组中的随机元素。 */
	readonly randomObject: Item;

	/**
	 * 设置给定索引处的元素。
	 * @param index 要设置的索引，从1开始。
	 * @param item 新的元素值。
	 */
	set(index: number, item: Item): void;

	/**
	 * 获取给定索引处的元素。
	 * @param index 要获取的索引，从1开始。
	 * @returns 元素的值。
	 */
	get(index: number): Item;

	/**
	 * 将元素添加到数组的末尾。
	 * @param item 要添加的元素。
	 */
	add(item: Item): void;

	/**
	 * 在给定索引处插入元素，将其他元素向右移动。
	 * @param index 要插入的索引。
	 * @param item 要插入的元素。
	 */
	insert(index: number, item: Item): void;

	/**
	 * 检查数组是否包含给定的元素。
	 * @param item 要检查的元素。
	 * @returns 如果找到元素，则返回true，否则返回false。
	 */
	contains(item: Item): boolean;

	/**
	 * 获取给定元素的索引。
	 * @param item 要搜索的元素。
	 * @returns 元素的索引，如果未找到，则为0。
	 */
	index(item: Item): number;

	/**
	 * 移除并返回数组中的最后一个元素。
	 * @returns 数组中的最后一个元素。
	 */
	removeLast(): Item;

	/**
	 * 从数组中移除第一次出现的特定元素，会改变剩余元素的顺序。
	 * @param item 要移除的元素。
	 * @returns 如果找到并移除了元素，则返回true，否则返回false。
	 */
	fastRemove(item: Item): boolean;

	/**
	 * 使用[]运算符获取给定索引处的元素。
	 * @param index 要访问的索引，从1开始。
	 * @returns 元素的值。
	 */
	[index: number]: Item | undefined;
}

export namespace Array {
	export type Type = Array;
}

/**
 * 用于创建数组对象的类。
 */
interface ArrayClass {
	/**
	 * 创建新的空数组对象。
	 * @returns 新的数组对象。
	*/
	(this: void): Array;

	/**
	 * 以Lua数组表初始化创建新的数组对象。
	 * @param items 用于初始化数组对象的数组表。
	 * @returns 新的数组对象。
	*/
	(this: void, items: Item[]): Array;
}

const arrayClass: ArrayClass;
export {arrayClass as Array};

/**
 * 表示音频播放器单例对象。
 */
class Audio {
	private constructor();

	/** 声音速度。 */
	soundSpeed: number;

	/** 全局音量。 */
	globalVolume: number;

	/** 3D 声源的聆听者节点。 */
	listener?: Node;

	/**
	 * 播放音效并返回音频的处理器。
	 *
	 * @param filename 音效文件的路径（必须是WAV文件）。
	 * @param loop 是否循环播放音效。默认为false。
	 * @returns 音频的处理器，可以用来停止音效。
	 */
	play(filename: string, loop?: boolean): number;

	/**
	 * 停止当前正在播放的音效。
	 *
	 * @param handler 由 `play` 函数返回的音频处理器。
	 */
	stop(handler: number): void;

	/**
	 * 播放流式音频文件。
	 *
	 * @param filename 流式音频文件的路径（可以是OGG、WAV、MP3或FLAC）。
	 * @param loop 是否循环播放流式音频。默认为false。
	 * @param crossFadeTime 在前和新的流式音频之间交叉淡入淡出的时间（以秒为单位）。默认为0.0。
	 */
	playStream(filename: string, loop?: boolean, crossFadeTime?: number): void;

	/**
	 * 停止当前正在播放的流式音频文件。
	 *
	 * @param fadeTime 淡出流式音频的时间（以秒为单位）。默认为0.0。
	 */
	stopStream(fadeTime?: number): void;

	/**
	 * 停止所有正在播放的音频。
	 *
	 * @param fadeTime 淡出音频的时间（以秒为单位）。默认为0.0。
	 */
	stopAll(fadeTime?: number): void;

	/**
	 * 暂停所有当前正在播放的音频。
	 *
	 * @param pause 暂停状态。
	 */
	setPauseAllCurrent(pause: boolean): void;

	/**
	 * 设置聆听者的位置。
	 *
	 * @param atX x 轴位置。
	 * @param atY y 轴位置。
	 * @param atZ z 轴位置。
	 */
	setListenerAt(atX: number, atY: number, atZ: number): void;

	/**
	 * 设置聆听者的上方向。
	 *
	 * @param upX x 轴上方向。
	 * @param upY y 轴上方向。
	 * @param upZ z 轴上方向。
	 */
	setListenerUp(upX: number, upY: number, upZ: number): void;

	/**
	 * 设置聆听者的速度。
	 *
	 * @param velocityX x 轴速度。
	 * @param velocityY y 轴速度。
	 * @param velocityZ z 轴速度。
	 */
	setListenerVelocity(velocityX: number, velocityY: number, velocityZ: number): void;

	/**
	 * 根据编码后的请求运行内部音乐生成器。
	 * 工程代码应使用 `Agent/Gen/Music.generateMusicAsync`，以获得类型安全的参数和结果。
	 *
	 * @param request 编码后的音乐生成请求。
	 * @param progress 生成进度回调，取值范围为 0 到 1。
	 * @returns 编码后的生成结果。
	 * @internal
	 */
	renderMusicAsync(
		request: string,
		progress: (this: void, value: number) => void
	): string;
	/** 使用原生引擎将 16 位 PCM WAV 编码为 Ogg Vorbis。两个路径均须为绝对路径。编码质量为 0 到 1，默认为 0.5。失败时返回错误消息。 */
	encodeOgg(inputPath: string, outputPath: string, quality?: number): LuaMultiReturn<[boolean, string?]>;
}

const audio: Audio;
export {audio as Audio};

/**
 * 用于渲染的混合函数对象。
 */
type BlendFunc = BasicType<'BlendFunc'>;

/**
 * 定义混合函数的枚举。
 */
export const enum BlendOp {
	/**
	 * 源颜色乘以 1 并加到目标颜色上（源颜色绘制在目标颜色之上）。
	 */
	One = "One",

	/**
	 * 源颜色乘以 0 并加到目标颜色上（源颜色对目标颜色没有影响）。
	 */
	Zero = "Zero",

	/**
	 * 源颜色乘以源 alpha 值，加到目标颜色乘以（1 - 源 alpha 值）上。
	 */
	SrcColor = "SrcColor",

	/**
	 * 源 alpha 值乘以源颜色，加到目标 alpha 值乘以（1 - 源 alpha 值）上。
	 */
	SrcAlpha = "SrcAlpha",

	/**
	 * 目标颜色乘以目标 alpha 值，加到源颜色乘以（1 - 目标 alpha 值）上。
	 */
	DstColor = "DstColor",

	/**
	 * 目标 alpha 值乘以源 alpha 值，加到源 alpha 值乘以（1 - 目标 alpha 值）上。
	 */
	DstAlpha = "DstAlpha",

	/**
	 * 类似于 "SrcColor"，但是交换源颜色和目标颜色做计算。
	 */
	InvSrcColor = "InvSrcColor",

	/**
	 * 类似于 "SrcAlpha"，但是交换源 alpha 值和目标 alpha 值做计算。
	 */
	InvSrcAlpha = "InvSrcAlpha",

	/**
	 * 类似于 "DstColor"，但是交换源颜色和目标颜色做计算。
	 */
	InvDstColor = "InvDstColor",

	/**
	 * 类似于 "DstAlpha"，但是交换源 alpha 值和目标 alpha 值做计算。
	 */
	InvDstAlpha = "InvDstAlpha"
}

export namespace BlendFunc {
	export type Type = BlendFunc;
}

/**
 * 用于创建混合函数对象的类。
 */
interface BlendFuncClass {
	/**
	 * 获取混合函数的参数值。
	 * @param func 要获取参数值的混合函数。
	 * @returns 混合函数的参数值。
	 */
	get(func: BlendOp): number;

	/**
	 * 创建新的混合函数对象。
	 * @param src 源混合函数。
	 * @param dst 目标混合函数。
	 * @returns 新的混合函数对象。
	 */
	(this: void, src: BlendOp, dst: BlendOp): BlendFunc;

	/**
	 * 创建新的混合函数对象。
	 * @param srcColor 颜色通道的源混合因子。
	 * @param dstColor 颜色通道的目标混合因子。
	 * @param srcAlpha alpha通道的源混合因子。
	 * @param dstAlpha alpha通道的目标混合因子。
	 * @returns 新的混合函数对象。
	 */
	(this: void, srcColor: BlendOp, dstColor: BlendOp, srcAlpha: BlendOp, dstAlpha: BlendOp): BlendFunc;

	/**
	 * 默认的混合函数。
	 * 等于 `BlendFunc(BlendOp.SrcAlpha, BlendOp.InvSrcAlpha, BlendOp.One, BlendOp.InvSrcAlpha)`。
	 */
	readonly default: BlendFunc;
}

const blendFuncClass: BlendFuncClass;
export {blendFuncClass as BlendFunc};

/**
* 表示协程作业类型。
*/
export type Job = BasicType<"Job", LuaThread>;

/**
 * 用于管理协程作业的单例接口。
 */
interface Routine {
	/**
	 * 从集合中移除协程作业，并关闭仍在运行状态的作业。
	 * @param job 要移除的Job实例。
	 * @returns 如果作业被移除，则返回true，否则返回false。
	 */
	remove(job: Job): boolean;

	/**
	 * 移除所有协程作业，并关闭仍在运行状态的作业。
	 */
	clear(): void;

	/**
	 * 用于添加新的协程作业。
	 * @param job 要添加的协程作业实例。
	 * @returns 被添加的协程作业实例。
	 */
	(this: void, job: Job): Job;
}

const routine: Routine;
export {routine as Routine};

/**
 * 从函数创建新的协程并执行它。
 * @param routine 作为协程执行的函数。
 * @returns 创建的协程作业对象。
 */
export function thread(this: void, routine: (this: void) => void): Job;

/**
 * 从函数创建新的协程，该函数会反复运行。
 * @param routine 作为协程反复执行的函数。函数可以返回 false 以继续运行，或返回 true 以停止。
 * @returns 创建的协程作业对象。
 */
export function threadLoop(this: void, routine: (this: void) => boolean): Job;

/**
 * 使另一个函数在一段时间内每帧重复执行。
 * @param duration 周期的持续时间，以秒为单位。
 * @param work 在周期内每帧反复执行的函数，接收从0到1的时间值，表示执行进度。
 */
export function cycle(this: void, duration: number, work: (this: void, time: number) => void): void;

/**
 * 创建只运行一次的协程作业。
 * @param routine 当协程恢复时执行一次的例程函数。
 * 在例程函数内部产生或返回true以在半途停止作业执行。
 * @returns 运行给定例程函数一次的协程。
 */
export function once(this: void, routine: (this: void) => void): Job;

/**
 * 创建协程作业，该作业将重复运行，直到满足某个条件为止。
 * @param routine 作业处理函数，将重复执行，直到它返回true以停止作业执行。
 * @returns 重复运行给定例程函数的协程。
 */
export function loop(this: void, routine: (this: void) => boolean): Job;

/**
 * 在协程中等待，直到条件为真。
 * @param condition 当条件满足时返回true的函数。
 */
export function wait(this: void, condition: (this: void) => boolean): void;

/**
 * 使协程暂停指定的持续时间。
 * @param duration 要暂停的持续时间，以秒为单位。如果未提供，协程将暂停到下一帧。
 */
export function sleep(this: void, duration?: number): void;

/**
 * 用于管理调度任务执行的调度器类。
 * 继承自 `Object`。
 */
class Scheduler extends Object {
	private constructor();

	/**
	 * 调度器的时间缩放因子。
	 * 该系数会作用于动作（Action）和固定更新所使用的deltaTime。
	 * 通过schedule注册的普通调度函数仍会接收到未缩放的帧间隔时间。
	 */
	timeScale: number;

	/**
	 * 固定更新模式的目标帧率（以每秒帧数表示）。
	 * 固定更新将确保恒定的帧率，处理在固定更新中的操作可以使用恒定的delta时间值。
	 * 它用于防止物理引擎产生奇怪的行为或者通过网络通信来同步一些状态。
	 */
	fixedFPS: number;

	/**
	 * 安排函数在每一帧被调用。
	 * @param handler 要调用的函数。它应该接受数值的参数，表示自上一帧以来的时间间隔。
	 * 如果函数返回true，它将不再被调度。
	 */
	schedule(handler: (this: void, deltaTime: number) => boolean): void;

	/**
	 * 安排协程作业在每一帧被调度。
	 * @param job 要调度的协程作业。
	 */
	schedule(job: Job): void;

	/**
	 * 如果调度器是由用户手动创建的，则用该方法手动更新调度器。
	 * @param deltaTime 自上一次更新以来的时间间隔。
	 * @returns 如果调度器已停止，则返回true，否则返回false。
	 */
	update(deltaTime: number): boolean;
}

export namespace Scheduler {
	export type Type = Scheduler;
}

/**
* 用于创建调度器对象的类。
*/
interface SchedulerClass {
	/**
	 * 创建新的调度器对象。
	 * @returns 新创建的调度器对象。
	 */
	(this: void): Scheduler;
}

const scheduler: SchedulerClass;
export {scheduler as Scheduler};

/**
 * 用字符串键和对应值存储数据的字典类。
 */
class Dictionary extends Object {
	private constructor();

	/**
	 * 字典储存的键值对总数。
	 */
	readonly count: number;

	/**
	 * 字典中所有键的列表。
	 */
	readonly keys: string[];

	/**
	 * 访问字典数据的方法。
	 * @param key 要检索的字典的键。
	 * @returns 字典里存储的值，如果不存在则为undefined。
	 */
	get(key: string): Item | undefined;

	/**
	 * 设置字典里的值的方法。
	 * @param key 要设置的字典的键。
	 * @param item 要在字典里存储的值，设置为 undefined 以删除此键值对。
	 */
	set(key: string, item: Item | undefined): void;

	/**
	 * 遍历字典中每个键值对并调用处理函数。
	 * 在迭代过程中，字典中的键值对不能被添加或删除。
	 * @param func 对字典中每个键值对调用的函数。
	 * 此函数会接收值对象Item和字符串的键作为参数，并需要返回布尔值。返回true停止遍历，false继续。
	 * @returns 如果遍历成功完成，则返回false，否则返回true。
	 */
	each(func: (this: void, item: Item, key: string) => boolean): boolean;

	/**
	 * 从字典中删除所有键值对。
	 */
	clear(): void;

	/**
	 * 允许使用索引表示法访问字典中的项目，例如 "dict['key']" 或 "dict.key"。
	 * @param key 要检索的字典的键。
	 * @returns 字典里存储的值，如果不存在则为 undefined。
	 */
	[key: string]: Item | undefined;
}

export namespace Dictionary {
	export type Type = Dictionary;
}

/**
 * 用于创建Dictionary的类
 * @example
 * ```
 * import { Dictionary } from "Dora";
 * const dict = Dictionary();
 * ```
 */
interface DictionaryClass {
	/**
	 * 创建"Dictionary"类型的实例。
	 * @returns Dictionary类型的新实例。
	 */
	(this: void): Dictionary;
}

const dictionaryClass: DictionaryClass;
export {dictionaryClass as Dictionary};

/**
 * 用于监听处理节点事件的信号槽对象类。
 */
class Slot extends Object {
	private constructor();

	/**
	 * 向此信号槽添加新的处理函数。
	 * @param handler 要添加的处理函数。
	 */
	add(handler: (this: void, ...args: any[]) => void): void;

	/**
	 * 为此信号槽设置新的处理函数，替换任何现有的处理程序。
	 * @param handler 要设置的处理函数。
	 */
	set(handler: (this: void, ...args: any[]) => void): void;

	/**
	 * 从此信号槽中移除先前添加的处理函数。
	 * @param handler 要移除的处理函数。
	 */
	remove(handler: (this: void, ...args: any[]) => void): void;

	/**
	 * 清除此信号槽中的所有处理函数。
	 */
	clear(): void;
}

/**
 * 用于监听处理全局事件信号槽对象
 */
class GSlot extends Object {
	private constructor();

	/** 全局事件信号槽的名称 */
	readonly name: string;

	/** 全局事件信号槽当前是否启用或禁用 */
	enabled: boolean;
}

/**
 * 代表触摸输入或鼠标点击事件的类。
 */
class Touch extends Object {
	private constructor();

	/**
	 * 是否启用该触摸输入。
	 */
	enabled: boolean;

	/**
	 * 当存在多个触摸时，此触摸事件是否为第一个。
	 */
	readonly first: boolean;

	/** 此事件是否来自鼠标按键。 */
	readonly fromMouse: boolean;
	/** 鼠标按键编号；触摸输入为 0。 */
	readonly mouseButton: number;
	/** 连续点击次数；触摸输入为 1。 */
	readonly clickCount: number;

	/**
	 * 分配给此触摸事件的唯一标识符。
	 */
	readonly id: number;

	/**
	 * 自上次触摸事件以来的移动量和方向。
	 */
	readonly delta: Vec2;

	/**
	 * 触摸事件在节点的本地坐标系统中的位置。
	 */
	readonly location: Vec2;

	/**
	 * 触摸事件在当前视图逻辑坐标系中的位置。
	 */
	readonly viewLocation: Vec2;

	/**
	 * 触摸事件在世界坐标系中的位置。
	 */
	readonly worldLocation: Vec2;
}

export namespace Touch {
	export type Type = Touch;
}

/**
 * 游戏引擎中的摄像机对象的类。
 */
class Camera extends Object {
	protected constructor();

	/**
	 * 摄像机的名称。
	 */
	readonly name: string;
}

export {Camera as CameraType};
export namespace Camera {
	export type Type = Camera;
}

/**
 * 游戏引擎中的2D摄像机对象的类。
 */
class Camera2D extends Camera {
	private constructor();

	/**
	 * 摄像机的旋转角度，单位为度。
	 */
	rotation: number;

	/**
	 * 缩放摄像机的因子。如果设置为1.0，视图大小为正常。如果设置为2.0，物品将以双倍大小显示。
	 */
	zoom: number;

	/**
	 * 摄像机在游戏世界中的位置。
	 */
	position: Vec2;
}

export namespace Camera2D {
	export type Type = Camera2D;
}

/**
* 用于创建2D摄像机对象的类。
*/
interface Camera2DClass {
	/**
	 * 使用给定的名称创建新的2D摄像机对象。
	 * @param name 2D摄像机对象的名称。默认为空字符串。
	 * @returns 2D摄像机对象的新实例。
	 */
	(this: void, name?: string): Camera2D;
}

const camera2DClass: Camera2DClass;
export {camera2DClass as Camera2D};

/**
 * 游戏引擎中的正交摄像机对象的类。
 */
class CameraOtho extends Camera {
	private constructor();

	/**
	 * 摄像机在游戏世界中的位置。
	 */
	position: Vec2;
}

export namespace CameraOtho {
	export type Type = CameraOtho;
}

/**
* 用于创建正交摄像机对象的类。
*/
interface CameraOthoClass {
	/**
	 * 使用给定的名称创建新的正交摄像机对象。
	 * @param name 正交摄像机对象的名称。默认为空字符串。
	 * @returns 正交摄像机对象的新实例。
	 */
	(this: void, name?: string): CameraOtho;
}

const cameraOthoClass: CameraOthoClass;
export {cameraOthoClass as CameraOtho};

/**
 * 游戏引擎中的3D摄像机对象的类。
 */
class Camera3D extends Camera {
	private constructor();

	/** 摄像机位置。 */
	position: Vec3;

	/** 摄像机目标点。 */
	target: Vec3;

	/** 摄像机向上方向。 */
	up: Vec3;

	/**
	 * 设置摄像机位置、目标点和向上方向。
	 * 向上方向默认是 (0, 1, 0)。
	 */
	lookAt(position: Vec3, target: Vec3, up?: Vec3): void;
}

export namespace Camera3D {
	export type Type = Camera3D;
}

/**
* 用于创建3D摄像机对象的类。
*/
interface Camera3DClass {
	/**
	 * 使用给定的名称创建新的3D摄像机对象。
	 * @param name 3D摄像机对象的名称。默认为空字符串。
	 * @returns 3D摄像机对象的新实例。
	 */
	(this: void, name?: string): Camera3D;
}

const camera3DClass: Camera3DClass;
export {camera3DClass as Camera3D};

/**
 * 代表着色器渲染流程的类。
 */
class Pass extends Object {
	private constructor();

	/**
	 * 是否应该是采样流程。
	 * 采样流程将会把游戏场景渲染到纹理缓存中。
	 * 然后将该纹理帧缓存用作下一次渲染流程的输入。
	 */
	grabPass: boolean;

	/**
	 * 用于设置着色器参数值的函数。
	 *
	 * @param name 要设置的参数的名称。
	 * @param var1 要设置的第一个数值。
	 * @param var2 可选的要设置的第二个数值（默认为0）。
	 * @param var3 可选的要设置的第三个数值（默认为0）。
	 * @param var4 可选的要设置的第四个数值（默认为0）。
	 */
	set(name: string, var1: number, var2?: number, var3?: number, var4?: number): void;

	/**
	 * 另一个设置着色器参数值的函数。
	 * 等同于 `pass.set("varName", color.r / 255.0, color.g / 255.0, color.b / 255.0, color.opacity)`
	 *
	 * @param name 要设置的参数的名称。
	 * @param cvar 要设置的Color对象。
	 */
	set(name: string, cvar: Color): void;

	/**
	 * 绑定一个纹理到指定采样器和纹理槽位。
	 *
	 * @param name 着色器中的采样器名称。
	 * @param texture 要绑定的纹理。
	 * @param slot 纹理槽位索引。
	 */
	set(name: string, texture: Texture2D, slot: number): void;

	/**
	 * 移除指定名称的 uniform 或采样器绑定。
	 *
	 * @param name 着色器中的 uniform 名称。
	 */
	remove(name: string): void;
}

export namespace Pass {
	export type Type = Pass;
}

/**
* 用于创建着色器渲染流程对象的类。
*/
interface PassClass {
	/**
	 * 用于创建新的渲染流程对象的方法。
	 *
	 * @param vertShader 顶点着色器文件字符串。
	 * @param fragShader 片段着色器文件字符串。
	 * 着色器文件字符串必须是以下格式之一：
	 * `builtin:` + 内置着色器名称
	 * `shader_compiled_file.bin`
	 * `Shader/shader_source_file.sc`
	 * 详细说明：
	 * 1. `"builtin:" + 名称` 会加载内嵌的内置着色器。
	 * 2. 对于 `.sc` 文件，会把给定路径当作着色器源码直接加载并立即编译。
	 * 3. 对于 `.bin` 文件，如果给定路径存在，则直接加载该文件。
	 * 4. 否则引擎会尝试加载 `renderer_dir/filename.bin`，其中 `renderer_dir` 取决于当前渲染后端，例如 `dx11`、`metal`、`glsl`、`essl` 或 `spirv`。
	 * @returns 新的着色器渲染流程对象。
	 */
	(this: void, vertShader: string, fragShader: string): Pass;
}

const passClass: PassClass;
export {passClass as Pass};

/**
 * 用于管理多个渲染通道对象的类。
 * Effect对象允许你组合多个通道以创建更复杂的着色器效果。
 */
class Effect extends Object {
	protected constructor();

	/**
	 * 函数，将Pass对象添加到此Effect。
	 * @param pass 要添加的Pass对象。
	 */
	add(pass: Pass): void;

	/**
	 * 函数，通过索引从此Effect中检索Pass对象。
	 * @param index 要检索的Pass对象的索引，索引从1开始。
	 * @returns 给定索引处的Pass对象。
	 */
	get(index: number): Pass;

	/**
	 * 函数，从此Effect中移除所有Pass对象。
	 */
	clear(): void;
}

export namespace Effect {
	export type Type = Effect;
}

/**
* 用于创建Effect对象的类。
*/
interface EffectClass {
	/**
	 * 创建新的Effect对象。
	 *
	 * @param vertShader 顶点着色器文件字符串。
	 * @param fragShader 片段着色器文件字符串。
	 * 着色器文件字符串必须是以下格式之一：
	 * `builtin:` + 内置着色器名称
	 * `shader_compiled_file.bin`
	 * `Shader/shader_source_file.sc`
	 * 详细说明：
	 * 1. `"builtin:" + 名称` 会加载内嵌的内置着色器。
	 * 2. 对于 `.sc` 文件，会把给定路径当作着色器源码直接加载并立即编译。
	 * 3. 对于 `.bin` 文件，如果给定路径存在，则直接加载该文件。
	 * 4. 否则引擎会尝试加载 `renderer_dir/filename.bin`，其中 `renderer_dir` 取决于当前渲染后端，例如 `dx11`、`metal`、`glsl`、`essl` 或 `spirv`。
	 * @returns 新的Effect对象。
	 */
	(this: void, vertShader: string, fragShader: string): Effect;

	/**
	 * 创建新的空Effect对象。
	 * @returns 新的空Effect对象。
	 */
	(this: void): Effect;
}

const effectClass: EffectClass;
export {effectClass as Effect};

/**
 * 专门用于渲染2D图元的着色器特效类。
 */
class SpriteEffect extends Effect {}

export namespace SpriteEffect {
	export type Type = SpriteEffect;
}

/**
 * 用于创建新的2D图元着色器特效的类。
 */
interface SpriteEffectClass {
	/**
	 * 创建新的2D图元着色器特效对象。
	 *
	 * @param vertShader 顶点着色器文件字符串。
	 * @param fragShader 片段着色器文件字符串。
	 * 着色器文件字符串必须是以下格式之一：
	 * `builtin:` + 内置着色器名称
	 * `shader_compiled_file.bin`
	 * `Shader/shader_source_file.sc`
	 * 详细说明：
	 * 1. `"builtin:" + 名称` 会加载内嵌的内置着色器。
	 * 2. 对于 `.sc` 文件，会把给定路径当作着色器源码直接加载并立即编译。
	 * 3. 对于 `.bin` 文件，如果给定路径存在，则直接加载该文件。
	 * 4. 否则引擎会尝试加载 `renderer_dir/filename.bin`，其中 `renderer_dir` 取决于当前渲染后端，例如 `dx11`、`metal`、`glsl`、`essl` 或 `spirv`。
	 * @returns 新的2D图元着色器特效对象。
	 */
	(this: void, vertShader: string, fragShader: string): SpriteEffect;

	/**
	 * 创建空的2D图元着色器特效对象。
	 * @returns 新的2D图元着色器特效对象。
	 */
	(this: void): SpriteEffect;
}

const spriteEffectClass: SpriteEffectClass;
export {spriteEffectClass as SpriteEffect};

/**
 * 定义键盘按键的枚举。
 */
export const enum KeyName {
	Return = "Return",
	Escape = "Escape",
	BackSpace = "BackSpace",
	Tab = "Tab",
	Space = "Space",
	Exclamation = "!",
	DoubleQuote = "\"",
	Hash = "#",
	Percent = "%",
	Dollar = "$",
	Ampersand = "&",
	SingleQuote = "'",
	LeftParenthesis = "(",
	RightParenthesis = ")",
	Asterisk = "*",
	Plus = "+",
	Comma = ",",
	Minus = "-",
	Dot = ".",
	Slash = "/",
	Num1 = "1",
	Num2 = "2",
	Num3 = "3",
	Num4 = "4",
	Num5 = "5",
	Num6 = "6",
	Num7 = "7",
	Num8 = "8",
	Num9 = "9",
	Num0 = "0",
	Colon = ":",
	Semicolon = ";",
	LessThan = "<",
	Equal = "=",
	GreaterThan = ">",
	Question = "?",
	At = "@",
	LeftBracket = "[",
	Backslash = "\\",
	RightBracket = "]",
	Caret = "^",
	Underscore = "_",
	Backquote = "`",
	A = "A",
	B = "B",
	C = "C",
	D = "D",
	E = "E",
	F = "F",
	G = "G",
	H = "H",
	I = "I",
	J = "J",
	K = "K",
	L = "L",
	M = "M",
	N = "N",
	O = "O",
	P = "P",
	Q = "Q",
	R = "R",
	S = "S",
	T = "T",
	U = "U",
	V = "V",
	W = "W",
	X = "X",
	Y = "Y",
	Z = "Z",
	Delete = "Delete",
	CapsLock = "CapsLock",
	F1 = "F1",
	F2 = "F2",
	F3 = "F3",
	F4 = "F4",
	F5 = "F5",
	F6 = "F6",
	F7 = "F7",
	F8 = "F8",
	F9 = "F9",
	F10 = "F10",
	F11 = "F11",
	F12 = "F12",
	PrintScreen = "PrintScreen",
	ScrollLock = "ScrollLock",
	Pause = "Pause",
	Insert = "Insert",
	Home = "Home",
	PageUp = "PageUp",
	End = "End",
	PageDown = "PageDown",
	Right = "Right",
	Left = "Left",
	Down = "Down",
	Up = "Up",
	Application = "Application",
	LCtrl = "LCtrl",
	LShift = "LShift",
	LAlt = "LAlt",
	LGui = "LGui",
	RCtrl = "RCtrl",
	RShift = "RShift",
	RAlt = "RAlt",
	RGui = "RGui"
}

/**
 * 用于处理键盘输入的单例类接口。
 */
interface Keyboard {
	/** SDL 是否检测到键盘。支持热插拔更新。返回 false 时仍可能收到模拟输入事件。 */
	readonly connected: boolean;

	/**
	 * 检查在当前帧中是否按下了键。
	 * @param name 要检查的键的名称。
	 * @returns 键是否被按下。
	 */
	isKeyDown(name: KeyName): boolean;

	/**
	 * 检查在当前帧中是否释放了键。
	 * @param name 要检查的键的名称。
	 * @returns 键是否被释放。
	 */
	isKeyUp(name: KeyName): boolean;

	/**
	 * 检查键是否处于按下状态。
	 * @param name 要检查的键的名称。
	 * @returns 键是否处于按下状态。
	 */
	isKeyPressed(name: KeyName): boolean;

	/**
	 * 更新输入法编辑器（IME）位置提示。
	 * @param winPos 键盘窗口的位置。
	 */
	updateIMEPosHint(winPos: Vec2): void;
}

const keyboard: Keyboard;
export {keyboard as Keyboard};

/**
 * 用于处理鼠标输入的单例类接口。
 */
interface Mouse {
	/** SDL 是否检测到鼠标。支持热插拔更新。返回 false 时仍可能收到模拟输入事件。 */
	readonly connected: boolean;

	/**
	 * 鼠标在可视窗口逻辑坐标系中的位置，原点位于左上角。
	 * 在 2D 场景中，应先将其映射到 `View.size`，应用 Camera2D 的逆变换，再调用 `node.convertToNodeSpace()`。
	 * 摄像机缩放需要做除法而不是乘法。对于节点 3D 变换或自定义投影，请改用 `node.onMouseMove()` 并读取 `touch.location`。
	 * @example
	 * ```
	 * const node = Node();
	 * const camera = tolua.cast(Director.currentCamera, TypeName.Camera2D);
	 * if (camera) {
	 * 	const mouse = Mouse.position;
	 * 	const visualSize = App.visualSize;
	 * 	const viewSize = View.size;
	 * 	const viewPos = Vec2(
	 * 		mouse.x * viewSize.width / visualSize.width - viewSize.width / 2,
	 * 		viewSize.height / 2 - mouse.y * viewSize.height / visualSize.height
	 * 	).div(camera.zoom);
	 * 	const angle = math.rad(camera.rotation);
	 * 	const worldPos = Vec2(
	 * 		viewPos.x * math.cos(angle) - viewPos.y * math.sin(angle),
	 * 		viewPos.x * math.sin(angle) + viewPos.y * math.cos(angle)
	 * 	).add(camera.position);
	 * 	const nodePos = node.convertToNodeSpace(worldPos);
	 * }
	 * ```
	 */
	readonly position: Vec2
	/** 从上一帧开始累计的鼠标移动量。 */
	readonly delta: Vec2
	/** 是否启用相对鼠标模式。相对模式会隐藏并捕获鼠标光标。 */
	relativeMode: boolean
	/**
	 * 鼠标左键是否正在被按下。
	 */
	readonly leftButtonPressed: boolean
	/**
	 * 鼠标右键是否正在被按下。
	 */
	readonly rightButtonPressed: boolean
	/**
	 * 鼠标中键是否正在被按下。
	 */
	readonly middleButtonPressed: boolean
	/**
	 * 鼠标滚轮的滚动值。
	 */
	readonly wheel: Vec2
}

const mouse: Mouse;
export {mouse as Mouse};

/**
 * 用于定义控制器轴名称的枚举。
 */
export const enum AxisName {
	LeftX = "leftx",
	LeftY = "lefty",
	RightX = "rightx",
	RightY = "righty",
	LeftTrigger = "lefttrigger",
	RightTrigger = "righttrigger"
}

/**
* 用于定义控制器按钮名称的枚举。
*/
export const enum ButtonName {
	A = "a",
	B = "b",
	Back = "back",
	Down = "dpdown",
	Left = "dpleft",
	Right = "dpright",
	Up = "dpup",
	LeftShoulder = "leftshoulder",
	LeftStick = "leftstick",
	RightShoulder = "rightshoulder",
	RightStick = "rightstick",
	Start = "start",
	X = "x",
	Y = "y"
}

/**
 * 用于处理游戏控制器输入的单例类接口。
 */
interface Controller {
	/** 当前连接的手柄编号，按升序排列。 */
	getIds(): number[];
	/** 手柄名称，未连接时返回空字符串。 */
	getName(controllerId: number): string;
	/** 读取面键标识（A、B、X、Y、cross、circle、square、triangle）。没有标识时返回空字符串。仅用于提示，保持原有按键绑定。 */
	getButtonLabel(controllerId: number, name: ButtonName): string;
	/** 手柄连接方式。返回 wired、wireless 或 unknown。设备缺失或未提供信息时返回 unknown。 */
	getConnectionState(controllerId: number): "wired" | "wireless" | "unknown";
	/** 手柄自身的电池电量（0–100），无法获取时返回 -1。 */
	getBatteryPercent(controllerId: number): number;
	/** 设置左右马达强度（0 到 1），时长单位为秒。两个强度均设为零可停止，不支持时返回 false。 */
	vibrate(controllerId: number, left: number, right: number, duration: number): boolean;

	/**
	 * 键盘输入是否专用于模拟虚拟手柄。
	 * 在桌面平台启用后，普通按键与文本输入事件会被屏蔽。
	 */
	virtualGamepadEnabled: boolean;

	/**
	 * 检查在当前帧中是否按下了按钮。
	 * @param controllerId 控制器id，当连接多个控制器时从0开始递增。
	 * @param name 要检查的按钮的名称。
	 * @returns 按钮是否被按下。
	 */
	isButtonDown(controllerId: number, name: ButtonName): boolean;

	/**
	 * 检查在当前帧中是否释放了按钮。
	 * @param controllerId 控制器id，当连接多个控制器时从0开始递增。
	 * @param name 要检查的按钮的名称。
	 * @returns 按钮是否被释放。
	 */
	isButtonUp(controllerId: number, name: ButtonName): boolean;

	/**
	 * 检查按钮是否处于按下状态。
	 * @param controllerId 控制器id，当连接多个控制器时从0开始递增。
	 * @param name 要检查的按钮的名称。
	 * @returns 按钮是否处于按下状态。
	 */
	isButtonPressed(controllerId: number, name: ButtonName): boolean;

	/**
	 * 从给定的控制器获取轴值。
	 * @param controllerId 控制器id，当连接多个控制器时从0开始递增。
	 * @param name 要检查的控制器轴的名称。
	 * @returns 轴值的范围从-1.0到1.0。
	 */
	getAxis(controllerId: number, name: AxisName): number;
}

const controller: Controller;
export {controller as Controller};

/**
 * 将场景的一部分节点渲染到一张绑定到网格的纹理上的抓取器类。
 * @example
 * const node = Node();
 * node.size = Size(500, 500);
 * const grabber = node.grab();
 * grabber.moveUV(0, 0, Vec2(0, 0.1));
 */
class Grabber extends Object {
	private constructor();

	/**
	* 用于渲染网格的相机。
	*/
	camera: Camera;

	/**
	* 应用于网格的图元着色器特效。
	*/
	effect: SpriteEffect;

	/**
	* 应用于网格的混合函数。
	*/
	blendFunc: BlendFunc;

	/**
	* 用于清空纹理的清除颜色。
	*/
	clearColor: Color;

	/**
	* 设置抓取器网格中顶点的位置。
	* @param x 抓取器网格中顶点的x索引。
	* @param y 抓取器网格中顶点的y索引。
	* @param pos 顶点的新位置。
	* @param z [可选] 顶点的新z坐标（默认：0.0）。
	*/
	setPos(x: number, y: number, pos: Vec2, z?: number): void;

	/**
	* 获取抓取器网格中顶点的位置。
	* @param x 抓取器网格中顶点的x索引。
	* @param y 抓取器网格中顶点的y索引。
	* @returns 顶点的位置。
	*/
	getPos(x: number, y: number): Vec2;

	/**
	* 获取抓取器网格中顶点的颜色。
	* @param x 抓取器网格中顶点的x索引。
	* @param y 抓取器网格中顶点的y索引。
	* @returns 顶点的颜色。
	*/
	getColor(x: number, y: number): Color;

	/**
	* 设置抓取器网格中顶点的颜色。
	* @param x 抓取器网格中顶点的x索引。
	* @param y 抓取器网格中顶点的y索引。
	* @param color 顶点的新颜色。
	*/
	setColor(x: number, y: number, color: Color): void;
}

const enum NodeEvent {
	ActionEnd = "ActionEnd",
	TapFilter = "TapFilter",
	TapBegan = "TapBegan",
	TapEnded = "TapEnded",
	Tapped = "Tapped",
	TapMoved = "TapMoved",
	MouseMove = "MouseMove",
	MouseWheel = "MouseWheel",
	Gesture = "Gesture",
	Enter = "Enter",
	Exit = "Exit",
	Cleanup = "Cleanup",
	KeyDown = "KeyDown",
	KeyUp = "KeyUp",
	KeyPressed = "KeyPressed",
	AttachIME = "AttachIME",
	DetachIME = "DetachIME",
	TextInput = "TextInput",
	TextEditing = "TextEditing",
	ButtonDown = "ButtonDown",
	ButtonUp = "ButtonUp",
	ButtonPressed = "ButtonPressed",
	Axis = "Axis",
	AnimationEnd = "AnimationEnd",
	VideoEnd = "VideoEnd",
	BodyEnter = "BodyEnter",
	BodyLeave = "BodyLeave",
	ContactStart = "ContactStart",
	ContactEnd = "ContactEnd",
	Finished = "Finished",
	AlignLayout = "AlignLayout",
	EffekEnd = "EffekEnd",
}

export {NodeEvent as Slot};

interface NodeEventHandlerMap {
	/**
	 * ActionEnd事件会在节点执行完动作时触发。
	 * 在`node.runAction()`和`node.perform()`之后触发。
	 * @param action 执行完成的动作。
	 * @param target 执行完成动作的节点。
	 */
	ActionEnd(this: void, action: Action, target: Node): void;

	/**
	 * TapFilter事件在TapBegan插槽之前触发，可用于过滤某些点击事件。
	 * 在设置`node.touchEnabled = true`之后才会触发。
	 * @param touch 点击事件的消息对象。
	*/
	TapFilter(this: void, touch: Touch): void;

	/**
	 * TapBegan事件在检测到点击时触发。
	 * 在设置`node.touchEnabled = true`之后才会触发。
	 * @param touch 点击事件的消息对象。
	*/
	TapBegan(this: void, touch: Touch): void;

	/**
	 * TapEnded事件在点击结束时触发。
	 * 在设置`node.touchEnabled = true`之后才会触发。
	 * @param touch 点击事件的消息对象。
	*/
	TapEnded(this: void, touch: Touch): void;

	/**
	 * Tapped事件在检测到并结束点击时触发。
	 * 在设置`node.touchEnabled = true`之后才会触发。
	 * @param touch 点击事件的消息对象。
	*/
	Tapped(this: void, touch: Touch): void;

	/**
	 * TapMoved事件在点击移动时触发。
	 * 在设置`node.touchEnabled = true`之后才会触发。
	 * @param touch 点击事件的消息对象。
	*/
	TapMoved(this: void, touch: Touch): void;

	/**
	 * MouseMove 插槽在鼠标移动时触发，无需按下鼠标按键。
	 * 该插槽仅响应鼠标移动。如需同时处理触摸和鼠标输入，请改用`TapBegan`、`TapMoved`和`TapEnded`事件。
	 * 在设置`node.touchEnabled = true`之后才会触发。
	 * @param touch 已转换到节点局部空间的鼠标指针数据。
	*/
	MouseMove(this: void, touch: Touch): void;

	/**
	 * MouseWheel事件在滚动鼠标滚轮时触发。
	 * 在设置`node.touchEnabled = true`之后才会触发。
	 * @param delta 滚动的向量。
	*/
	MouseWheel(this: void, delta: Vec2): void;

	/**
	 * Gesture事件在识别到多点手势时触发。
	 * 在设置`node.touchEnabled = true`之后才会触发。
	 * @param center 手势的中心点。
	 * @param numFingers 手势涉及的触摸点数量。
	 * @param deltaDist 手势移动的距离。
	 * @param deltaAngle 手势的变动角度。
	*/
	Gesture(this: void, center: Vec2, numFingers: number, deltaDist: number, deltaAngle: number): void;

	/**
	 * 当节点被添加到场景树中时，触发Enter事件。
	 * 当执行`node.addChild()`时触发。
	*/
	Enter(this: void): void;

	/**
	 * 当节点从场景树中移除时，触发Exit事件。
	 * 当执行`parent.removeChild()`时触发。
	*/
	Exit(this: void): void;

	/**
	 * 当节点被清理时，触发Cleanup事件。
	 * 仅当执行`parent.removeChild(node, true)`时触发。
	*/
	Cleanup(this: void): void;

	/**
	 * 当按下某个键盘按键时，触发KeyDown事件。
	 * 在设置`node.keyboardEnabled = true`后才会触发。
	 * @param keyName 被按下的键的名称。
	*/
	KeyDown(this: void, keyName: KeyName): void;

	/**
	 * 当释放某个键盘按键时，触发KeyUp事件。
	 * 在设置`node.keyboardEnabled = true`后才会触发。
	 * @param keyName 被释放的键的名称。
	*/
	KeyUp(this: void, keyName: KeyName): void;

	/**
	 * 当持续按下某个键时，触发KeyPressed事件。
	 * 在设置`node.keyboardEnabled = true`后才会触发。
	 * @param keyName 被持续按下的键的名称。
	*/
	KeyPressed(this: void, keyName: KeyName): void;

	/**
	 * 当系统输入法（IME）开启到节点（调用`node: attachIME()`）时，会触发AttachIME事件。
	*/
	AttachIME(this: void): void;

	/**
	 * 当系统输入法（IME）关闭（调用`node: detachIME()`或手动关闭IME）时，会触发DetachIME事件。
	*/
	DetachIME(this: void): void;

	/**
	 * 当接收到系统输入法文本输入时，会触发TextInput事件。
	 * 在调用`node.attachIME()`之后触发。
	 * @param text 输入的文本。
	*/
	TextInput(this: void, text: string): void;

	/**
	 * 当系统输入法文本正在被编辑时，会触发TextEditing事件。
	 * 在调用`node:attachIME()`之后触发。
	 * @param text 正在编辑的文本。
	 * @param startPos 正在编辑的文本的起始位置。
	*/
	TextEditing(this: void, text: string, startPos: number, length: number): void;

	/**
	 * 当游戏控制器按钮被按下时触发ButtonDown事件。
	 * 在设置`node.controllerEnabled = true`之后触发。
	 * @param controllerId 控制器ID，当有多个控制器连接时从0开始递增。
	 * @param buttonName 被按下的按钮名称。
	*/
	ButtonDown(this: void, controllerId: number, buttonName: ButtonName): void;

	/**
	 * 当游戏控制器按钮被释放时触发ButtonUp事件。
	 * 在设置`node.controllerEnabled = true`之后触发。
	 * @param controllerId 控制器ID，当有多个控制器连接时从0开始递增。
	 * @param buttonName 被释放的按钮名称。
	*/
	ButtonUp(this: void, controllerId: number, buttonName: ButtonName): void;

	/**
	 * 当游戏控制器按钮被持续按下时触发ButtonPressed事件。
	 * 在设置`node.controllerEnabled = true`之后触发。
	 * @param controllerId 控制器ID，当有多个控制器连接时从0开始递增。
	 * @param buttonName 被按下的按钮名称。
	*/
	ButtonPressed(this: void, controllerId: number, buttonName: ButtonName): void;

	/**
	 * 当游戏控制器轴发生变化时触发Axis事件。
	 * 在设置`node.controllerEnabled = true`之后触发。
	 * @param controllerId 控制器ID，当有多个控制器连接时从0开始递增。
	 * @param axisName 控制器轴的名称。
	 * @param axisValue 控制器轴的值，范围从 -1.0 到 1.0。
	*/
	Axis(this: void, controllerId: number, axisName: AxisName, axisValue: number): void;

	/**
	 * 当Playable动画模型播放结束动画后触发。
	 * @param animationName 播放结束的动画名称。
	 * @param target 播放该动画的动画模型实例。
	*/
	AnimationEnd(this: void, animationName: string, target: Playable): void;

	/** 非循环 VideoNode 自然播完视频及内嵌音轨后触发一次。 */
	VideoEnd(this: void): void;

	/**
	 * 当物理体对象与传感器对象碰撞时触发。
	 * 此事件当物理体附加了传感器时就会触发。
	 * @param other 当前发生碰撞的物理体对象。
	 * @param sensorTag 触发此碰撞事件的传感器的标签编号。
	*/
	BodyEnter(this: void, other: Body, sensorTag: number): void;

	/**
	 * 当物理体对象不再与传感器对象碰撞时触发。
	 * 此事件当物理体附加了传感器时就会触发。
	 * @param other 当前结束碰撞的物理体对象。
	 * @param sensorTag 触发此碰撞事件的传感器的标签。
	*/
	BodyLeave(this: void, other: Body, sensorTag: number): void;

	/**
	 * 当物理体对象开始与另物理体碰撞时触发。
	 * 在设置`body.receivingContact = true`之后触发。
	 * @param other 被碰撞的物理体对象。
	 * @param point 世界坐标系中的碰撞点。
	 * @param normal 世界坐标系中的接触表面法向量。
	 * @param enabled 该碰撞是否启用。被过滤的碰撞仍会触发此事件，但是启用状态为false。
	*/
	ContactStart(this: void, other: Body, point: Vec2, normal: Vec2, enabled: boolean): void;

	/**
	 * 当一个物理体对象停止与另一个物理体碰撞时触发。
	 * 在设置`body.receivingContact = true`之后触发。
	 * @param other 结束碰撞的物理体对象。
	 * @param point 世界坐标系中的碰撞点。
	 * @param normal 世界坐标系中的接触表面法向量。
	*/
	ContactEnd(this: void, other: Body, point: Vec2, normal: Vec2): void;

	/**
	 * 当粒子系统节点在启动之后又停止发射粒子，并等待所有已发射的粒子结束它们的生命周期时触发。
	*/
	Finished(this: void): void;

	/**
	 * 当`AlignNode`的布局更新时触发。
	 * @param width 节点的宽度。
	 * @param height 节点的高度。
	 */
	AlignLayout(this: void, width: number, height: number): void;

	/**
	 * 当一个 Effekseer 特效结束时触发。
	 * @param handle 结束的特效的句柄。
	 */
	EffekEnd(this: void, handle: number): void;
}

const enum GlobalEvent {
	AppEvent = "AppEvent",
	AppChange = "AppChange",
	AppWS = "AppWS",
}

export {GlobalEvent as GSlot};

type AppEventType = "Quit" | "LowMemory" | "WillEnterBackground" | "DidEnterBackground" | "WillEnterForeground" | "DidEnterForeground" | "Shutdown" | "BackButton" | "WindowFocusLost" | "WindowFocusGained" | "WindowHidden" | "WindowShown";
type AppSettingName = "Locale" | "Theme" | "FullScreen" | "Position" | "Size";
type AppWSEventType = "Open" | "Close" | "Send" | "Receive";
type AppWSMessage = {
	type: AppWSEventType;
	msg: string;
};

type GlobalEventHandlerMap = {
	/** 异步脚本回调抛出未处理错误后触发。 */
	ScriptError(this: void, message: string): void;

	/** 应用接收到各种系统事件时触发。 */
	AppEvent(this: void, eventType: AppEventType): void;

	/** 应用设置发生变化时触发。 */
	AppChange(this: void, settingName: AppSettingName): void;

	/** 当一个客户端和应用建立 Websocket 连接并收发消息时触发。 */
	AppWS(this: void, event: AppWSMessage): void;
};

/**
 * 用于构建游戏对象的层级树结构的类。
 */
class Node extends Object {
	protected constructor();

	/** 节点在父节点的子节点数组中的顺序。 */
	order: number;

	/** 节点的旋转角度，单位为度。 */
	angle: number;

	/** 节点的X轴旋转角度，单位为度。 */
	angleX: number;

	/** 节点的Y轴旋转角度，单位为度。 */
	angleY: number;

	/** 节点的X轴缩放因子。 */
	scaleX: number;

	/** 节点的Y轴缩放因子。 */
	scaleY: number;

	/** 节点的Z轴缩放因子。 */
	scaleZ: number;

	/** 节点的X轴位置。 */
	x: number;

	/** 节点的Y轴位置。 */
	y: number;

	/** 节点的Z轴位置。 */
	z: number;

	/** 节点的位置，为Vec2对象。 */
	position: Vec2;

	/** 节点的X轴倾斜角度，单位为度。 */
	skewX: number;

	/** 节点的Y轴倾斜角度，单位为度。 */
	skewY: number;

	/** 节点是否可见。 */
	visible: boolean;

	/** 节点的锚点，为Vec2对象。 */
	anchor: Vec2;

	/** 节点的宽度。 */
	width: number;

	/** 节点的高度。 */
	height: number;

	/** 节点的大小，为Size对象。 */
	size: Size;

	/** 节点的标签，为字符串类型。 */
	tag: string;

	/** 节点的透明度，应在0到1.0之间。 */
	opacity: number;

	/** 节点的颜色，为Color对象。 */
	color: Color;

	/** 节点的颜色，为Color3对象。 */
	color3: Color3;

	/** 是否将透明度值传递给子节点。 */
	passOpacity: boolean;

	/** 是否将颜色值传递给子节点。 */
	passColor3: boolean;

	/** 用于继承矩阵变换的目标节点。 */
	transformTarget?: Node;

	/** 用于调度更新和动作回调的调度器。 */
	scheduler: Scheduler;

	/** 节点是否有子节点。 */
	readonly hasChildren: boolean;

	/** 节点的子节点，为Array对象，可能为undefined。 */
	readonly children?: Array;

	/** 节点的父节点，，可能为undefined。 */
	readonly parent?: Node;

	/** 节点当前是否在场景树中运行。 */
	readonly running: boolean;

	/** 节点当前是否正在调度函数或协程进行更新。 */
	readonly scheduled: boolean;

	/** 当前在节点上运行的动作的数量。 */
	readonly actionCount: number;

	/** 以Dictionary对象形式存储在节点上的附加数据。 */
	readonly data: Dictionary;

	/** 节点上是否启用触摸事件。 */
	touchEnabled: boolean;

	/** 节点是否独占触摸事件。 */
	swallowTouches: boolean;

	/** 节点是否独占鼠标滚轮事件。 */
	swallowMouseWheel: boolean;

	/** 节点上是否启用键盘事件。 */
	keyboardEnabled: boolean;

	/** 节点上是否启用控制器事件。 */
	controllerEnabled: boolean;

	/** 是否将节点的渲染与其所有递归子项分组。 */
	renderGroup: boolean;

	/** 是否显示节点的调试信息。 */
	showDebug: boolean;

	/** 组渲染的渲染顺序号。渲染顺序较低的节点将更早渲染。 */
	renderOrder: number;

	/**
	 * 向当前节点添加子节点。
	 * @param child 要添加的子节点。
	 * @param order [可选] 子节点的绘制顺序。默认为0。
	 * @param tag [可选] 子节点的标签。默认为空字符串。
	 */
	addChild(child: Node, order?: number, tag?: string): void;

	/**
	 * 将当前节点添加到父节点。
	 * @param parent 要添加当前节点的父节点。
	 * @param order [可选] 当前节点的绘制顺序。默认为0。
	 * @param tag [可选] 当前节点的标签。默认为空字符串。
	 * @returns 当前节点。
	 */
	addTo<T>(this: T, parent: Node, order?: number, tag?: string): T;

	/**
	 * 从当前节点中移除子节点。
	 * @param child 要移除的子节点。
	 * @param cleanup [可选] 是否清理子节点。默认为true。
	 */
	removeChild(child: Node, cleanup?: boolean): void;

	/**
	 * 通过标签从当前节点中移除子节点。
	 * @param tag 要移除的子节点的标签。
	 * @param cleanup [可选] 是否清理子节点。默认为true。
	 */
	removeChildByTag(tag: string, cleanup?: boolean): void;

	/**
	 * 从当前节点中移除所有子节点。
	 * @param cleanup [可选] 是否清理子节点。默认为true。
	 */
	removeAllChildren(cleanup?: boolean): void;

	/**
	 * 从其父节点中移除当前节点。
	 * @param cleanup [可选] 是否清理当前节点。默认为true。
	 */
	removeFromParent(cleanup?: boolean): void;

	/**
	 * 将当前节点移动到新的父节点，而不触发节点事件。
	 * @param parent 要移动当前节点的新父节点。
	 */
	moveToParent(parent: Node): void;

	/**
	 * 清理当前节点。
	 */
	cleanup(): void;

	/**
	 * 通过标签获取子节点。
	 * @param tag 要获取的子节点的标签。
	 * @returns 子节点，如果未找到则为 undefined。
	 */
	getChildByTag(tag: string): Node | undefined;

	/**
	 * 调度一个主更新函数在每一帧运行。重复调用会覆盖被调度的主更新函数或协程任务。
	 * @param func 要调用的函数。它应该接受数值的参数，表示自上一帧以来的时间间隔。如果函数返回true，它将不再被调度。
	 */
	schedule(func: (this: void, deltaTime: number) => boolean): void;

	/**
	 * 调度执行一个主协程任务。重复调用会覆盖被调度的主更新函数或协程任务。
	 * @param job 要运行的主协程，用`return true`或`coroutine.yield(true)`停止运行。
	 */
	schedule(job: Job): void;

	/**
	 * 取消当前节点在调度的函数或协程。
	 */
	unschedule(): void;

	/**
	 * 调度一个函数，该函数会在协程中运行一次。调用该函数会覆盖被调度的主更新函数或协程任务。
	 * @param func 要在协程运行一次的函数。
	 */
	once(func: (this: void) => void): void;

	/**
	 * 调度一个函数，该函数会在协程中循环执行。调用该函数会覆盖被调度的主更新函数或协程任务。
	 * @param func 要在循环执行的函数，返回true以停止。
	 */
	loop(func: (this: void) => boolean): void;

	/**
	 * 将世界空间中的坐标点转换为节点空间的坐标。
	 * @param worldPoint 要转换的点。
	 * @returns 转换后的点。
	 */
	convertToNodeSpace(worldPoint: Vec2): Vec2;

	/**
	 * 将世界空间中的坐标点转换为节点空间的坐标。
	 * @param worldPoint 要转换的点。
	 * @param z 点的z坐标。
	 * @returns 转换后的点和z坐标。
	 */
	convertToNodeSpace(worldPoint: Vec2, z: number): LuaMultiReturn<[Vec2, number]>;

	/**
	 * 将节点空间中的坐标点转换为世界空间的坐标。
	 * @param nodePoint 节点空间中的点。
	 * @returns 转换后的世界空间中的点。
	 */
	convertToWorldSpace(nodePoint: Vec2): Vec2;

	/**
	 * 将坐标点从节点空间转换到世界空间。
	 * @param nodePoint 节点空间中的点。
	 * @param z 节点空间中的z坐标。
	 * @returns 转换后的点和世界空间中的z坐标。
	 */
	convertToWorldSpace(nodePoint: Vec2, z: number): LuaMultiReturn<[Vec2, number]>;

	/**
	 * 将坐标点从节点空间转换到窗口空间。
	 * @param nodePoint 节点空间中的点。
	 * @param callback 接收窗口空间中转换后的点的回调函数。
	 */
	convertToWindowSpace(nodePoint: Vec2, callback: (this: void, windowPoint: Vec2) => void): void;

	/**
	 * 为此节点的每个子节点调用给定的函数。在迭代过程中，子节点不能被添加或删除。
	 * @param func 为每个子节点调用的函数。该函数应返回布尔值，表示是否继续迭代。返回true以停止迭代。
	 * @returns 如果所有子节点都已访问，则为False，如果函数中断了迭代，则为true。
	 */
	eachChild(func: (this: void, child: Node) => boolean): boolean;

	/**
	 * 从此节点开始遍历节点层次结构，并为每个访问的节点调用给定的函数。没有`TraverseEnabled`标志的节点不会被访问。在迭代过程中，子节点不能被添加或删除。
	 * @param func 为每个访问的节点调用的函数。该函数应返回布尔值，表示是否继续遍历。返回true以停止迭代。
	 * @returns 如果所有节点都已访问，则为False，如果函数中断了遍历，则为true。
	 */
	traverse(func: (this: void, node: Node) => boolean): boolean;

	/**
	 * 遍历从此节点开始的整个节点层次结构，并为每个访问的节点调用给定的函数。没有设置 `TraverseEnabled` 标志的节点也会被访问。在迭代过程中，子节点不能被添加或删除。
	 * @param func 为每个访问的节点调用的函数。该函数应返回布尔值，表示是否继续遍历。
	 * @returns 如果所有节点都已访问，则为True，如果函数中断了遍历，则为false。
	 */
	traverseAll(func: (this: void, node: Node) => boolean): boolean;

	/**
	 * 在此节点上执行给定的动作。
	 * @param action 要执行的动作。
	 * @param loop [可选] 是否循环执行动作。默认为false。
	 * @returns 新执行的动作的持续时间（以秒为单位）。
	 */
	runAction(action: Action, loop?: boolean): number;

	/**
	 * 在此节点上执行由给定动作定义的动作。
	 * @param actionDef 要执行的动作定义。
	 * @param loop [可选] 是否循环执行动作。默认为false。
	 * @returns 新执行的动作的持续时间（以秒为单位）。
	 */
	runAction(actionDef: ActionDef, loop?: boolean): number;

	/**
	 * 停止在此节点上执行的所有动作。
	 */
	stopAllActions(): void;

	/**
	 * 立即执行给定的动作，而不将其添加到动作队列中。
	 * @param action 要执行的动作。
	 * @param loop [可选] 是否循环执行动作。默认为false。
	 * @returns 新执行的动作的持续时间。
	 */
	perform(action: Action, loop?: boolean): number;

	/**
	 * 在清除所有之前执行的动作后，立即执行由给定动作定义的动作。
	 * @param actionDef 要执行的动作定义。
	 * @param loop [可选] 是否循环执行动作。默认为false。
	 * @returns 新执行的动作的持续时间。
	 */
	perform(actionDef: ActionDef, loop?: boolean): number;

	/**
	 * 停止在此节点上执行的特定动作。
	 * @param action 要停止的动作。
	 */
	stopAction(action: Action): void;

	/**
	 * 使用特定的填充间隔垂直对齐排布此节点的所有子节点。
	 * @param padding [可选] 子节点之间的填充间隔。默认为10。
	 * @returns 排布后的区域大小。
	 */
	alignItemsVertically(padding?: number): Size;

	/**
	 * 使用特定的区域大小填充和垂直对齐排布节点内的所有子节点。
	 * @param size 填充区域的大小。
	 * @param padding [可选] 每个子节点之间使用的填充间隔（默认为10）。
	 * @returns 排布后的区域大小。
	 */
	alignItemsVertically(size: Size, padding?: number): Size;

	/**
	 * 使用特定的填充间隔横向对齐节点内的所有子节点。
	 * @param padding [可选] 每个子节点之间使用的填充间隔（默认为10）。
	 * @returns 排布后的区域大小。
	 */
	alignItemsHorizontally(padding?: number): Size;

	/**
	 * 使用特定的区域大小来填充并水平对齐排布节点内的所有子节点。
	 * @param size 填充区域的大小。
	 * @param padding [可选] 每个子节点之间使用的填充间隔（默认为10）。
	 * @returns 排布后的区域大小。
	 */
	alignItemsHorizontally(size: Size, padding?: number): Size;

	/**
	 * 使用特定的间隔来对齐排布节点内的所有子节点。
	 * @param padding [可选] 每个子节点之间使用的填充间隔（默认为10）。
	 * @returns 排布后的区域大小。
	 */
	alignItems(padding?: number): Size;

	/**
	 * 使用特定的区域大小来对齐和填充排布节点内的所有子节点。
	 * @param size 填充区域的大小。
	 * @param padding [可选] 每个子节点之间使用的填充间隔（默认为10）。
	 * @returns 排布后的区域大小。
	 */
	alignItems(size: Size, padding?: number): Size;

	/**
	 * 移动子节点，并根据它们是否超出父节点区域更改可见性。
	 * @param delta 移动其子节点的距离。
	 */
	moveAndCullItems(delta: Vec2): void;

	/**
	 * 将输入法编辑器（IME）附加到节点。
	 * 使节点接收 Slot.AttachIME，Slot.DetachIME，Slot.TextInput，Slot.TextEditing 事件。
	 */
	attachIME(): void;

	/**
	 * 从节点分离输入法编辑器（IME）。
	 */
	detachIME(): void;

	/**
	 * 获取与此节点中特定事件名称关联的全局事件监听器。
	 * @param eventName 全局事件的名称。
	 * @returns 与事件关联的所有全局事件监听器。
	 */
	gslot(eventName: string): GSlot[];

	/**
	 * 将特定的事件处理函数与全局事件关联。
	 * @param eventName 全局事件的名称。
	 * @param handler 要与事件关联的处理函数。
	 * @returns 与此节点中的事件关联的全局事件监听器。
	 * @example
	 * 注册内置全局事件：
	 * ```
	 * const node = Node()
	 * node.gslot(GSlot.AppEvent, (eventType) => {
	 * 	print("收到应用事件：" + eventType);
	 * });
	 * ```
	 */
	gslot<K extends keyof GlobalEventHandlerMap>(eventName: K, handler: GlobalEventHandlerMap[K]): void;

	/**
	 * 将特定的事件处理函数与全局事件关联。
	 * @param eventName 全局事件的名称。
	 * @param handler 要与事件关联的处理函数。
	 * @returns 与此节点中的事件关联的全局事件监听器。
	 */
	gslot(eventName: string, handler: (this: void, ...args: any[]) => void): GSlot;

	/**
	 * 获取与特定节点事件名称关联的节点事件监听器。
	 * @param eventName 节点事件的名称。
	 * @returns 与节点事件关联的节点事件监听器。
	 */
	slot(eventName: string): Slot;

	/**
	 * 将特定的处理函数与节点事件关联。
	 * @param eventName 节点事件的名称。
	 * @param handler 要与节点事件关联的处理函数。
	 * @example
	 * 注册内置节点事件：
	 * ```
	 * const node = Node()
	 * node.slot(Slot.Cleanup, () => {
	 * 	print("Node is cleaning up!");
	 * });
	 * ```
	 */
	slot<K extends keyof NodeEventHandlerMap>(eventName: K, handler: NodeEventHandlerMap[K]): void;

	/**
	 * 将特定的处理函数与节点事件关联。
	 * @param eventName 节点事件的名称。
	 * @param handler 要与节点事件关联的处理函数。
	 */
	slot(eventName: string, handler: (this: void, ...args: any[]) => void): void;

	/**
	 * 发出具有特定事件名称和参数的节点事件。
	 * @param eventName 节点事件的名称。
	 * @param args 要传递给节点事件处理函数的参数。
	 */
	emit(eventName: string, ...args: any[]): void;

	/**
	 * 为指定节点创建纹理抓取器。
	 * @returns 启用抓取器时获取的 Grabber 对象（gridX 和 gridY 均为1）。
	 */
	grab(): Grabber;

	/**
	 * 为指定节点创建纹理抓取器。
	 * @param enabled 设置为true以启用抓取器。
	 * @returns 启用抓取器时获取的 Grabber 对象（gridX 和 gridY 均为1）。
	 */
	grab(enabled: true): Grabber;

	/**
	 * 为指定节点删除纹理抓取器。
	 * @param enabled 设置为false以禁用抓取器。
	 */
	grab(enabled: false): void;

	/**
	 * 为指定节点创建具有指定网格大小的纹理抓取器。
	 * @param gridX 将抓取器划分为的水平网格单元数。
	 * @param gridY 将抓取器划分为的垂直网格单元数。
	 * @returns Grabber对象。
	 */
	grab(gridX: number, gridY: number): Grabber;

	/**
	 * 调度一个函数，该函数会在每一帧运行。可以反复调用以同时调度多个函数。
	 * @param func 要在每一帧运行的函数，返回true以停止。
	 */
	onUpdate(func: (this: void, deltaTime: number) => boolean): void;

	/**
	 * 清理所有通过 `onUpdate` 调度的函数。
	 */
	clearUpdate(): void;

	/**
	 * 调度一个协程，该协程会在每一帧运行。可以反复调用以同时调度多个协程。
	 * @param job 要在每一帧运行的协程。
	 */
	onUpdate(job: Job): void;

	/**
	 * 注册一个回调函数，当节点进入渲染阶段时触发。该回调在每一帧都会被调用，并且能确保它的调用顺序与场景树的渲染顺序一致，如使子节点在父节点之后渲染。推荐用于调用矢量绘图的接口。
	 * @param func 要注册的渲染回调函数，返回true以停止。
	 */
	onRender(func: (this: void, deltaTime: number) => boolean): void;

	/**
	 * 清理所有通过 `onRender` 注册的函数。
	 */
	clearRender(): void;

	/**
	 * 注册一个回调函数，当动作结束时触发。
	 * @param callback 要注册的回调函数。
	 */
	onActionEnd(callback: (this: void, action: Action, target: Node) => void): void;

	/**
	 * 注册一个回调函数，当检测到轻触时触发，并可用于过滤掉某些触摸事件。
	 * 该函数还会设置`node.touchEnabled = true`。
	 * @param callback 要注册的回调函数。
	 */
	onTapFilter(callback: (this: void, touch: Touch) => void): void;

	/**
	 * 注册一个回调函数，当检测到触摸开始时触发。
	 * 该函数还会设置`node.touchEnabled = true`。
	 * @param callback 要注册的回调函数。
	 */
	onTapBegan(callback: (this: void, touch: Touch) => void): void;

	/**
	 * 注册一个回调函数，当检测到触摸事件停止时触发。
	 * 该函数还会设置`node.touchEnabled = true`。
	 * @param callback 要注册的回调函数。
	 */
	onTapEnded(callback: (this: void, touch: Touch) => void): void;

	/**
	 * 注册一个回调函数，当检测到触摸事件结束时触发。
	 * 该函数还会设置`node.touchEnabled = true`。
	 * @param callback 要注册的回调函数。
	 */
	onTapped(callback: (this: void, touch: Touch) => void): void;

	/**
	 * 注册一个回调函数，当检测到触摸事件移动时触发。
	 * 该函数还会设置`node.touchEnabled = true`。
	 * @param callback 要注册的回调函数。
	 */
	onTapMoved(callback: (this: void, touch: Touch) => void): void;

	/**
	 * 注册鼠标移动时触发的回调函数，无需按下鼠标按键。
	 * 该回调仅响应鼠标移动。如需同时处理触摸和鼠标输入，请改用`onTapBegan()`、`onTapMoved()`和`onTapEnded()`。
	 * 该函数还会设置`node.touchEnabled = true`。
	 * @param callback 接收已转换到节点局部空间的鼠标指针数据的回调函数。
	 */
	onMouseMove(callback: (this: void, touch: Touch) => void): void;

	/**
	 * 注册一个回调函数，当检测到鼠标滚轮滚动时触发。
	 * 该函数还会设置`node.touchEnabled = true`。
	 * @param callback 要注册的回调函数。
	 */
	onMouseWheel(callback: (this: void, delta: Vec2) => void): void;

	/**
	 * 注册一个回调函数，当检测到多指手势时触发。
	 * 该函数还会设置`node.touchEnabled = true`。
	 * @param callback 要注册的回调函数。
	 */
	onGesture(callback: (this: void, center: Vec2, numFingers: number, deltaDist: number, deltaAngle: number) => void): void;

	/**
	 * 注册一个回调函数，当节点被添加到场景树中时触发。
	 * @param callback 要注册的回调函数。
	 */
	onEnter(callback: (this: void) => void): void;

	/**
	 * 注册一个回调函数，当节点从场景树中移除时触发。
	 * @param callback 要注册的回调函数。
	 */
	onExit(callback: (this: void) => void): void;

	/**
	 * 注册一个回调函数，当节点被清理时触发。
	 * @param callback 要注册的回调函数。
	 */
	onCleanup(callback: (this: void) => void): void;

	/**
	 * 注册一个回调函数，当按下键盘按键时触发。
	 * 该函数还会设置`node.keyboardEnabled = true`。
	 * @param callback 要注册的回调函数。
	 */
	onKeyDown(callback: (this: void, keyName: KeyName) => void): void;

	/**
	 * 注册一个回调函数，当释放键盘按键时触发。
	 * 该函数还会设置`node.keyboardEnabled = true`。
	 * @param callback 要注册的回调函数。
	 */
	onKeyUp(callback: (this: void, keyName: KeyName) => void): void;

	/**
	 * 注册一个回调函数，当持续按下键盘按键时不断触发。
	 * 该函数还会设置`node.keyboardEnabled = true`。
	 * @param callback 要注册的回调函数。
	 */
	onKeyPressed(callback: (this: void, keyName: KeyName) => void): void;

	/**
	 * 注册一个回调函数，当打开输入法编辑器（IME）时触发。
	 * @param callback 要注册的回调函数。
	 */
	onAttachIME(callback: (this: void) => void): void;

	/**
	 * 注册一个回调函数，当关闭输入法编辑器（IME）时触发。
	 * @param callback 要注册的回调函数。
	 */
	onDetachIME(callback: (this: void) => void): void;

	/**
	 * 注册一个回调函数，当接收到确认的文本输入时触发。
	 * @param callback 要注册的回调函数。
	 */
	onTextInput(callback: (this: void, text: string) => void): void;

	/**
	 * 注册一个回调函数，当IME正在编辑文本时触发。
	 * @param callback 要注册的回调函数。
	 */
	onTextEditing(callback: (this: void, text: string, startPos: number, length: number) => void): void;

	/**
	 * 注册一个回调函数，当按下控制器上的按钮时触发。
	 * 该函数还会设置`node.controllerEnabled = true`。
	 * @param callback 要注册的回调函数。
	 */
	onButtonDown(callback: (this: void, controllerId: number, buttonName: ButtonName) => void): void;

	/**
	 * 注册一个回调函数，当释放控制器上的按钮时触发。
	 * 该函数还会设置`node.controllerEnabled = true`。
	 * @param callback 要注册的回调函数。
	 */
	onButtonUp(callback: (this: void, controllerId: number, buttonName: ButtonName) => void): void;

	/**
	 * 注册一个回调函数，当持续按下控制器上的按钮时不断触发。
	 * 该函数还会设置`node.controllerEnabled = true`。
	 * @param callback 要注册的回调函数。
	 */
	onButtonPressed(callback: (this: void, controllerId: number, buttonName: ButtonName) => void): void;

	/**
	 * 注册一个回调函数，当在控制器上移动轴时触发。
	 * 该函数还会设置`node.controllerEnabled = true`。
	 * @param callback 要注册的回调函数。
	 */
	onAxis(callback: (this: void, controllerId: number, axisName: AxisName, value: number) => void): void;

	/**
	 * 注册一个回调函数，当应用事件发生时触发。
	 * @param callback 要注册的回调函数。
	 */
	onAppEvent(callback: (this: void, eventType: AppEventType) => void): void;

	/**
	 * 注册一个回调函数，当应用设置更改时触发。
	 * @param callback 要注册的回调函数。
	 */
	onAppChange(callback: (this: void, settingName: AppSettingName) => void): void;

	/**
	 * 注册一个回调函数，当应用 Websocket 事件发生时触发。
	 * @param callback 要注册的回调函数。
	 */
	onAppWS(callback: (this: void, event: AppWSMessage) => void): void;
}

export {Node as NodeType};
export namespace Node {
	export type Type = Node;
}

/**
 * 用于创建`Node`类的类对象。
 */
interface NodeClass {
	/**
	 * 创建`Node`类的新实例。
	 *
	 * @example
	 * ```
	 * import {Node} from 'Dora';
	 * const node = Node();
	 * ```
	 * @returns `Node`类的新实例。
	 */
	(this: void): Node;
}

const nodeClass: NodeClass;
export {nodeClass as Node};

/**
 * 用于构建3D对象层级树的类。
 */
class Node3D extends Object {
	protected constructor();

	/** 节点在父节点子节点数组中的顺序。 */
	order: number;

	/** 节点的字符串标签。 */
	tag: string;

	/** 节点是否可见。 */
	visible: boolean;

	/** 父3D节点。 */
	readonly parent?: Node3D;

	/** 节点是否拥有3D子节点。 */
	readonly hasChildren: boolean;

	/** 节点位置。 */
	position: Vec3;

	/** 节点缩放。 */
	scale: Vec3;

	/** 节点旋转。 */
	rotation: any;

	/** 节点欧拉角旋转，单位为度。 */
	angles: Vec3;

	/** 节点的世界变换矩阵。 */
	readonly worldMatrix: any;

	/** 节点的X轴位置。 */
	x: number;

	/** 节点的Y轴位置。 */
	y: number;

	/** 节点的Z轴位置。 */
	z: number;

	/** 节点绕X轴的旋转角度，单位为度。 */
	angleX: number;

	/** 节点绕Y轴的旋转角度，单位为度。 */
	angleY: number;

	/** 节点绕Z轴的旋转角度，单位为度。 */
	angleZ: number;

	/** 节点的X轴缩放系数。 */
	scaleX: number;

	/** 节点的Y轴缩放系数。 */
	scaleY: number;

	/** 节点的Z轴缩放系数。 */
	scaleZ: number;

	/** 将本地坐标点转换到世界坐标空间。 */
	convertToWorldSpace(localPoint: Vec3): Vec3;

	/** 将世界坐标点转换到本地坐标空间。 */
	convertToNodeSpace(worldPoint: Vec3): Vec3;

	/** 添加子3D节点。 */
	addChild(child: Node3D, order?: number, tag?: string): void;

	/** 移除子3D节点。 */
	removeChild(child: Node3D, cleanup?: boolean): void;

	/** 移除所有子3D节点。 */
	removeAllChildren(cleanup?: boolean): void;

	/** 从父节点中移除此节点。 */
	removeFromParent(cleanup?: boolean): void;

	/** 清理节点并释放其3D资源。 */
	cleanup(): void;
}

export {Node3D as Node3DType};
export namespace Node3D {
	export type Type = Node3D;
}

/**
 * 用于创建`Node3D`类的类对象。
 */
interface Node3DClass {
	/**
	 * 创建`Node3D`类的新实例。
	 * @returns `Node3D`类的新实例。
	 */
	(this: void): Node3D;
}

const node3DClass: Node3DClass;
export {node3DClass as Node3D};

/** 面向相机的 3D 拖尾，记录节点在世界空间中的位置。可加入 View3D 场景，或挂在移动的 Node3D 下。发射器移动时，历史采样点留在世界空间。 */
class Trail3D extends Node3D {
	private constructor();
	/** 新生段的宽度。 */
	width: number;
	/** 末端宽度。 */
	endWidth: number;
	/** 采样点的寿命（秒）。 */
	lifetime: number;
	/** 固定采样点之间的最小距离，活动头部仍跟随发射器。 */
	minDistance: number;
	/** 初始 sRGB 颜色与不透明度。 */
	color: Color;
	/** 末端 sRGB 颜色与不透明度。 */
	endColor: Color;
	/** 线性辐射亮度倍率。 */
	emissiveIntensity: number;
	/** 是否自动采样节点位置。 */
	emitting: boolean;
	/** 使用加法混合而非 Alpha 混合。 */
	additive: boolean;
	/** 在指定世界坐标追加采样点，不受自动发射开关影响。 */
	addPoint(worldPos: Vec3): void;
	/** 清除全部采样点。 */
	clear(): void;
}

export {Trail3D as Trail3DType};
export namespace Trail3D { export type Type = Trail3D; }
interface Trail3DClass {
	(this: void, maxPoints?: number): Trail3D;
}
const trail3DClass: Trail3DClass;
export {trail3DClass as Trail3D};

/** 将全部存活粒子合入一次绘制的 3D 发射器。Orb 始终面向相机，Streak 沿速度方向拉伸，Ring 的平面垂直于速度方向。静止时 Ring 使用发射器的局部 −Z 轴。 */
class Particle3D extends Node3D {
	private constructor();
	/** 是否连续发射，不影响手动发射。 */
	emitting: boolean;
	/** 每秒发射的粒子数。 */
	rate: number;
	/** 新粒子的基础寿命（秒）。 */
	lifetime: number;
	/** 寿命的最大双向随机偏差。 */
	lifetimeVariance: number;
	/** 新生粒子的宽度或直径。 */
	startSize: number;
	/** 粒子消逝时的宽度或直径。 */
	endSize: number;
	/** 沿速度方向拉伸的基础长度倍率。 */
	streakLength: number;
	/** 形状，可选 Orb、Streak 或 Ring。 */
	shape: 0 | 1 | 2;
	/** 初始 sRGB 颜色与不透明度。 */
	startColor: Color;
	/** 末端 sRGB 颜色与不透明度。 */
	endColor: Color;
	/** 线性辐射亮度倍率。 */
	emissiveIntensity: number;
	/** 使用加法混合而非 Alpha 混合。 */
	additive: boolean;
	/** 使用世界空间，粒子不会随发射器移动。切换时会清空已有粒子。 */
	worldSpace: boolean;
	/** 模拟空间中的加速度。 */
	gravity: Vec3;
	/** 发射器局部坐标中的初速度。 */
	velocity: Vec3;
	/** 发射器局部坐标各轴上的最大随机速度偏差。 */
	velocityVariance: Vec3;
	/** 发射器局部坐标生成盒的完整尺寸。 */
	spawnBox: Vec3;
	/** 在发射器位置发射一批粒子。超出剩余池容量的粒子不会生成。 */
	emit(count: number): void;
	/** 以指定世界坐标为中心发射一批粒子，不受模拟空间设置影响。 */
	emitAt(worldPos: Vec3, count: number): void;
	/** 移除所有存活粒子并清除连续发射的计数余量。 */
	clear(): void;
}

export {Particle3D as Particle3DType};
export namespace Particle3D { export type Type = Particle3D; }
interface Particle3DClass {
	(this: void, maxParticles?: number): Particle3D;
	readonly Orb: 0;
	readonly Streak: 1;
	readonly Ring: 2;
}
const particle3DClass: Particle3DClass;
export {particle3DClass as Particle3D};

/** Surface3D 使用的 Billboard 模式。 */
export const enum Billboard {
	None = "None",
	Screen = "Screen",
	YAxis = "YAxis",
}

/** 在 View3D 场景中显示 2D Node 子树。渲染器会自动选择共享深度路径或独立渲染目标。 */
class Surface3D extends Node3D {
	private constructor();
	content: Node;
	size: Size;
	pixelSize: Size;
	billboard: Billboard;
	readonly usingTexture: boolean;
}
export {Surface3D as Surface3DType};
export namespace Surface3D { export type Type = Surface3D; }
interface Surface3DClass {
	(this: void, content: Node, size: Size, pixelSize?: Size): Surface3D | undefined;
}
const surface3DClass: Surface3DClass;
export {surface3DClass as Surface3D};

/**
 * 用于在2D场景树中渲染3D内容的类。
 */
class View3D extends Node {
	private constructor();

	/** 3D场景根节点。 */
	readonly scene: Node3D;

	/** 最近一次3D渲染与当前3D资源注册表的统计信息。 */
	readonly stats: RenderStats3D;

	/** 是否绘制当前世界坐标 AABB 调试线框。 */
	showAABB: boolean;

	/** 阴影贴图边长。该值会归一化为 256、512、1024、2048 或 4096。 */
	shadowMapSize: number;
	/** 输出线性 HDR 颜色，跳过色调映射和 sRGB 转换。默认为 false。 */
	hdrOutput: boolean;

	/** 添加3D子节点到场景根节点。 */
	addChild(child: Node3D, order?: number, tag?: string): void;
	addChild(child: Node, order?: number, tag?: string): void;

	/** 返回穿过视图坐标点的拾取射线世界坐标起点。 */
	getRayOrigin(viewPoint: Vec2): Vec3;

	/** 返回穿过视图坐标点的拾取射线世界坐标方向。 */
	getRayDirection(viewPoint: Vec2): Vec3;

	/** 返回与视图坐标点相交的最近可见模型。 */
	pick(viewPoint: Vec2): Model3D | undefined;

	/** 加载用于基于图像照明的环境贴图。 */
	setEnvironmentMap(path: string): boolean;

	/** 设置环境光漫反射、镜面反射和曝光强度。 */
	setEnvironmentIntensity(diffuse: number, specular: number, exposure?: number): void;
	/** 为受光的 3D 材质设置距离雾和可选的高度雾。 */
	setFog(color: Color3, density: number, start?: number, heightFalloff?: number, heightBase?: number, sunColor?: Color3, sunScattering?: number, maxOpacity?: number): void;
	/** 关闭大气雾。 */
	clearFog(): void;
}

export {View3D as View3DType};
export namespace View3D {
	export type Type = View3D;
}

/**
 * 用于创建`View3D`类的类对象。
 */
interface View3DClass {
	/**
	 * 创建`View3D`类的新实例。
	 * @returns `View3D`类的新实例。
	 */
	(this: void): View3D;
}

const view3DClass: View3DClass;
export {view3DClass as View3D};

/** Motion type used by a 3D rigid body. */
export const enum BodyType3D {
	Static = 0,
	Kinematic = 1,
	Dynamic = 2,
}

/** A 3D rigid body node owned by a PhysicsWorld3D. */
class Body3D extends Node3D {
	private constructor();

	/** The owning world, or undefined after this body is destroyed. */
	readonly world?: PhysicsWorld3D;
	readonly bodyDef: BodyDef3D;

	/** The body's motion type. */
	readonly type: BodyType3D;

	/** World-space linear velocity. */
	linearVelocity: Vec3;

	/** World-space angular velocity in radians per second. */
	angularVelocity: Vec3;

	/** Collision layer in the range 0 through 31. */
	collisionLayer: number;

	/** Bit mask of collision layers accepted by this body. */
	collisionMask: number;

	/** Whether contacts generate events without collision response. */
	sensor: boolean;

	applyForce(force: Vec3): void;
	applyLinearImpulse(impulse: Vec3): void;
	onContactEnter(handler: (this: void, other: Body3D, point: Vec3, normal: Vec3) => void): void;
	onContactStay(handler: (this: void, other: Body3D, point: Vec3, normal: Vec3) => void): void;
	onContactExit(handler: (this: void, other: Body3D, point: Vec3, normal: Vec3) => void): void;
}

export {Body3D as Body3DType};
export namespace Body3D {
	export type Type = Body3D;
}

interface Body3DClass {
	(this: void, bodyDef: BodyDef3D, world: PhysicsWorld3D, position?: Vec3, angles?: Vec3): Body3D;
}

const body3DClass: Body3DClass;
export {body3DClass as Body3D};

/** 由 PhysicsWorld3D 持有的虚拟胶囊角色控制器。 */
class CharacterController3D extends Object {
	private constructor();
	readonly node?: Node3D;
	readonly world?: PhysicsWorld3D;
	/** 期望的水平移动速度；垂直分量会被忽略。 */
	desiredVelocity: Vec3;
	/** 包含重力和跳跃的当前速度。 */
	readonly velocity: Vec3;
	readonly groundNormal: Vec3;
	readonly grounded: boolean;
	collisionLayer: number;
	collisionMask: number;
	jump(speed: number): void;
	destroy(): void;
}

export {CharacterController3D as CharacterController3DType};
export namespace CharacterController3D {
	export type Type = CharacterController3D;
}

/** 可复用的不可变 Jolt 碰撞形状，或尚未冻结的复合形状构建器。 */
class FixtureDef3D extends Object {
	private constructor();
	/** 形状是否已冻结并可用于创建刚体。 */
	readonly built: boolean;
	/** 在 build() 前添加位于复合形状局部空间中的子形状。 */
	addChild(shape: FixtureDef3D, position: Vec3, angles?: Vec3): boolean;
	/** 冻结一个非空复合形状。 */
	build(): boolean;
}

export {FixtureDef3D as FixtureDef3DType};
export namespace FixtureDef3D {
	export type Type = FixtureDef3D;
}

interface FixtureDef3DClass {
	box(halfExtent: Vec3): FixtureDef3D;
	sphere(radius: number): FixtureDef3D;
	capsule(halfHeight: number, radius: number): FixtureDef3D;
	compound(): FixtureDef3D;
	/** 通过 Content 读取并在主线程外烘焙缓存的静态三角网格。 */
	loadMeshAsync(filename: string, handler: (this: void, shape: FixtureDef3D) => void): void;
	/** 通过 Content 读取模型顶点，并烘焙可用于动态刚体的缓存凸包。 */
	loadConvexHullAsync(filename: string, handler: (this: void, shape: FixtureDef3D) => void): void;
}

const fixtureDef3DClass: FixtureDef3DClass;
export {fixtureDef3DClass as FixtureDef3D};

/** 可复用的 3D 刚体定义。 */
class BodyDef3D extends Object {
	private constructor();
	type: BodyType3D;
	collisionLayer: number;
	collisionMask: number;
	sensor: boolean;
	attach(fixture: FixtureDef3D, position?: Vec3, angles?: Vec3): boolean;
}

export {BodyDef3D as BodyDef3DType};
export namespace BodyDef3D {
	export type Type = BodyDef3D;
}

interface BodyDef3DClass {
	(this: void): BodyDef3D;
}

const bodyDef3DClass: BodyDef3DClass;
export {bodyDef3DClass as BodyDef3D};

/** 由 PhysicsWorld3D 持有的双刚体约束。 */
class Constraint3D extends Object {
	private constructor();
	/** 所属物理世界；约束销毁后为 undefined。 */
	readonly world?: PhysicsWorld3D;
	/** 第一端刚体；约束销毁后为 undefined。 */
	readonly firstBody?: Body3D;
	/** 第二端刚体；约束销毁后为 undefined。 */
	readonly secondBody?: Body3D;
	/** 从物理世界移除约束并将对象置空。 */
	destroy(): void;
}

export {Constraint3D as Constraint3DType};
export namespace Constraint3D {
	export type Type = Constraint3D;
}

interface Constraint3DClass {
	fixed(firstBody: Body3D, secondBody: Body3D, anchor: Vec3): Constraint3D;
	distance(firstBody: Body3D, secondBody: Body3D, firstAnchor: Vec3, secondAnchor: Vec3, minDistance: number, maxDistance: number): Constraint3D;
	hinge(firstBody: Body3D, secondBody: Body3D, anchor: Vec3, axis: Vec3, minAngle?: number, maxAngle?: number): Constraint3D;
}

const constraint3DClass: Constraint3DClass;
export {constraint3DClass as Constraint3D};

/** A fixed-step 3D physics world backed by Jolt Physics. */
class PhysicsWorld3D extends Node {
	private constructor();

	gravity: Vec3;
	createCharacter(node: Node3D, halfHeight: number, radius: number, maxSlopeAngle?: number, stepHeight?: number): CharacterController3D;
	destroyCharacter(character: CharacterController3D): void;

	/** Casts a ray and invokes the handler for the nearest hit. */
	raycast(
		start: Vec3,
		stop: Vec3,
		handler: (this: void, body: Body3D, point: Vec3, normal: Vec3) => boolean
	): boolean;

	/** Visits overlapping bodies until the handler returns true. */
	querySphere(
		center: Vec3,
		radius: number,
		handler: (this: void, body: Body3D) => boolean
	): boolean;
}

export {PhysicsWorld3D as PhysicsWorld3DType};
export namespace PhysicsWorld3D {
	export type Type = PhysicsWorld3D;
}

interface PhysicsWorld3DClass {
	(this: void): PhysicsWorld3D;
	readonly Static: BodyType3D.Static;
	readonly Kinematic: BodyType3D.Kinematic;
	readonly Dynamic: BodyType3D.Dynamic;
}

const physicsWorld3DClass: PhysicsWorld3DClass;
export {physicsWorld3DClass as PhysicsWorld3D};

/** Material3D 支持的透明渲染模式。 */
export const enum MaterialAlphaMode3D {
	Opaque = 0,
	Mask = 1,
	Blend = 2,
}

/** 由 Model3D 实例持有的逐实例材质槽。 */
class Material3D extends Object {
	private constructor();
	baseColor: Color;
	emissive: Color3;
	/** 自发光颜色的强度倍率，默认为 1。 */
	emissiveIntensity: number;
	metallic: number;
	roughness: number;
	alphaMode: MaterialAlphaMode3D;
	alphaCutoff: number;
	setBaseColorTexture(texture: Texture2D): void;
	clearBaseColorTexture(): void;
	setMetallicRoughnessTexture(texture: Texture2D): void;
	clearMetallicRoughnessTexture(): void;
	setNormalTexture(texture: Texture2D): void;
	clearNormalTexture(): void;
	setEmissiveTexture(texture: Texture2D): void;
	clearEmissiveTexture(): void;
	setOcclusionTexture(texture: Texture2D): void;
	clearOcclusionTexture(): void;
}

export {Material3D as Material3DType};
export namespace Material3D {
	export type Type = Material3D;
}

interface Material3DClass {
	readonly Opaque: MaterialAlphaMode3D.Opaque;
	readonly Mask: MaterialAlphaMode3D.Mask;
	readonly Blend: MaterialAlphaMode3D.Blend;
}
const material3DClass: Material3DClass;
export {material3DClass as Material3D};


/** glTF/GLB 模型节点，动画和材质按实例管理。 */
class Model3D extends Node3D {
	private constructor();

	/** 默认为 false。设为 true 后，模型不可见或在视锥外时会跳过自动姿势、修饰器和网格更新。动画计时、事件和根运动仍会继续。 */
	updateWhenVisible: boolean;

	/** 播放速度倍率。 */
	speed: number;

	/** 当前动画片段的时长（秒）。 */
	readonly duration: number;

	/** 播放时间（秒）。赋值可跳转到指定时间。 */
	elapsed: number;

	/** 默认过渡时长（秒）。 */
	recovery: number;

	/** 当前动画的名称，没有时为空字符串。 */
	readonly current: string;

	/** 最近一次播完的动画名称，没有时为空字符串。 */
	readonly lastCompleted: string;

	/** 是否正在播放动画。 */
	readonly playing: boolean;

	/** 动画播放是否已暂停。 */
	readonly paused: boolean;

	/** 动画片段数。 */
	readonly animationCount: number;

	/** 当前实例的材质槽数量。 */
	readonly materialCount: number;

	/** 按从 0 开始的索引获取动画片段名称，无效时返回空字符串。 */
	getAnimationName(index: number): string;

	/** 获取指定动画片段的时长（秒），不存在时返回 0。 */
	getAnimationDuration(name: string): number;

	/** 检查导入的 glTF 节点是否存在。 */
	hasNode(name: string): boolean;

	/** 将用户创建的 Node3D 挂到导入节点下。 */
	attachToNode(name: string, child: Node3D): boolean;

	/** 获取模型空间包围盒的最小坐标。 */
	getLocalBoundsMin(): Vec3;

	/** 获取模型空间包围盒的最大坐标。 */
	getLocalBoundsMax(): Vec3;

	/** 获取世界空间包围盒的最小坐标。 */
	getWorldBoundsMin(): Vec3;

	/** 获取世界空间包围盒的最大坐标。 */
	getWorldBoundsMax(): Vec3;

	/** 按从 0 开始的索引获取当前实例的材质。 */
	getMaterial(index: number): Material3D | undefined;

	/** 播放指定片段，名称为空时播放默认片段。混合时间为负时使用 recovery。将 speed 设为负值即可倒放。返回片段时长（秒），失败时返回 0。 */
	play(name?: string, loop?: boolean, blendTime?: number): number;

	/** 停止播放。传入 true 可恢复静止姿势。 */
	stop(resetPose?: boolean): void;

	/** 暂停动画播放。 */
	pause(): void;

	/** 恢复动画播放。 */
	resume(): void;

	/** 在动画片段的指定时间（秒）添加命名标记。 */
	addAnimationEvent(clipName: string, time: number, eventName: string): boolean;

	/** 清除指定片段的所有标记。 */
	clearAnimationEvents(clipName: string): void;

	/** 设置结束回调，参数为片段名称。一次性叠加动画自然结束时也会触发。 */
	onAnimationEnd(handler: (this: void, clipName: string) => void): void;

	/** 设置循环回调，参数为片段名称。每次循环回绕时触发，倒放时也会触发。 */
	onAnimationLoop(handler: (this: void, clipName: string) => void): void;

	/** 设置标记事件回调，依次接收片段名称和事件名称。 */
	onAnimationEvent(handler: (this: void, clipName: string, eventName: string) => void): void;

	/** 导入兼容的动画片段并返回导入数量。自动将同名骨骼的动作适配到目标骨架的静止姿势、朝向及比例。静止姿势一致时，原始动画保持不变。 */
	loadAnimations(path: string): number;

	/** 在叠加层 1–8 上播放片段，返回时长（秒），失败时返回 0。 */
	playLayer(layer: number, name: string, loop?: boolean, blendTime?: number): number;

	/** 停止叠加层，可指定淡出时间（秒）。 */
	stopLayer(layer: number, blendTime?: number): void;

	/** 设置叠加层的混合权重。 */
	setLayerWeight(layer: number, weight: number): void;

	/** 设置叠加层是否采用加法混合。 */
	setLayerAdditive(layer: number, additive: boolean): void;

	/** 将叠加层限制到指定骨骼，可选包括其后代。传入空骨骼名称可清除遮罩。 */
	setLayerMask(layer: number, boneName: string, includeChildren?: boolean): boolean;

	/** 播放一次性叠加动画，可限制到指定骨骼及其后代。淡入淡出时间以秒为单位。返回时长，失败时返回 0。 */
	playOneShot(name: string, weight?: number, fadeIn?: number, fadeOut?: number, maskBone?: string): number;

	/** 停止一次性叠加动画，淡出时间以秒为单位。 */
	stopOneShot(fadeOut?: number): void;

	/** 清除基础移动层的一维混合空间。 */
	clearBlendSpace1D(): void;

	/** 在基础移动层的一维混合空间中添加一个动画采样点。所有片段共享同一个归一化相位。 */
	addBlendSpace1DPoint(clipName: string, position: number): boolean;

	/** 设置基础移动层一维混合空间的采样位置。 */
	setBlendSpace1DPosition(position: number): void;

	/** 获取骨骼在世界空间中的位置，骨骼不存在时返回零向量。 */
	getBoneWorldPosition(name: string): Vec3;

	/** 获取骨骼在世界空间中的 XYZ 欧拉角（度），骨骼不存在时返回零向量。 */
	getBoneWorldAngles(name: string): Vec3;

	/** 按名称获取形变目标的权重，未找到时返回 0。 */
	getMorphWeight(name: string): number;

	/** 按名称覆盖形变目标的权重。名称不存在或权重不是有限数值时返回 false。 */
	setMorphWeight(name: string, weight: number): boolean;

	/** 清除所有形态目标权重覆盖。 */
	clearMorphWeights(): void;

	/** 从指定骨骼提取根运动。锁定会从可见姿势中移除相应通道。传入空骨骼名称可关闭根运动提取。 */
	setRootMotionBone(boneName: string, lockXZ?: boolean, lockY?: boolean, lockRotation?: boolean): boolean;

	/** 获取最近一次根运动的位移增量，使用指定骨骼的父级空间。 */
	getRootMotionDeltaPosition(): Vec3;

	/** 获取最近一次根运动的旋转增量，以指定骨骼父级空间中的 XYZ 欧拉角（度）表示。 */
	getRootMotionDeltaAngles(): Vec3;

	/** 让骨骼的局部前向轴朝向世界空间目标，最大转角以度为单位。 */
	setLookAt(boneName: string, targetWorldPos: Vec3, weight?: number, maxAngleDeg?: number, forwardAxis?: Vec3): boolean;

	/** 清除指定骨骼的朝向修饰器。省略名称或传入空字符串可清除所有朝向修饰器。 */
	clearLookAt(boneName?: string): void;

	/** 根据世界空间中的目标位置和极点位置求解双骨骼 IK。 */
	setTwoBoneIK(endBoneName: string, targetWorldPos: Vec3, poleWorldPos: Vec3, weight?: number): boolean;

	/** 清除指定末端骨骼的 IK 修饰器。省略名称或传入空字符串可清除所有双骨 IK 修饰器。 */
	clearTwoBoneIK(endBoneName?: string): void;

	/** 为骨骼添加弹簧模拟，重力使用世界空间。 */
	addSpringBone(boneName: string, stiffness?: number, damping?: number, gravity?: Vec3, radius?: number): boolean;

	/** 添加附着在骨骼上的球形弹簧碰撞体，偏移量使用骨骼局部空间。 */
	addSpringCollider(boneName: string, offset: Vec3, radius: number): boolean;

	/** 清除所有弹簧骨骼和弹簧碰撞体。 */
	clearSpringBones(): void;
}

export {Model3D as Model3DType};
export namespace Model3D {
	export type Type = Model3D;
}

/** 创建 Model3D 实例。 */
interface Model3DClass {
	/** 从 glTF/GLB 文件路径创建模型。 */
	(this: void, path: string): Model3D;
}

const model3DClass: Model3DClass;
export {model3DClass as Model3D};

/** 由 Director 调度器自动运行的可组合 3D 补间。在第一帧运行前完成编排。每组在开始时读取属性起始值，目标对象仅以弱引用持有。 */
class Tween3D extends Object {
	private constructor();

	/** 播放速度，默认为 1，最小为 0。 */
	speed: number;

	/** 补间是否仍在调度中，暂停时也为 true。 */
	readonly running: boolean;

	/** 补间是否已暂停。 */
	readonly paused: boolean;

	/** 等待指定秒数。 */
	delay(seconds: number): Tween3D;

	/** 补间局部位置。 */
	toPosition(target: Node3D, endPos: Vec3, duration: number, easing?: EaseFunc): Tween3D;

	/** 对局部欧拉角（度）做补间，每个轴沿最短角度变化。 */
	toAngles(target: Node3D, endAngles: Vec3, duration: number, easing?: EaseFunc): Tween3D;

	/** 补间局部缩放。 */
	toScale(target: Node3D, endScale: Vec3, duration: number, easing?: EaseFunc): Tween3D;

	/** 补间相机位置和观察目标，并保留其向上方向。 */
	toCameraLookAt(camera: Camera3D, endPos: Vec3, endTarget: Vec3, duration: number, easing?: EaseFunc): Tween3D;

	/** 补间 RGBA 基础颜色。 */
	toBaseColor(material: Material3D, endColor: Color, duration: number, easing?: EaseFunc): Tween3D;

	/** 补间自发光颜色和强度。 */
	toEmissive(material: Material3D, endColor: Color3, endIntensity: number, duration: number, easing?: EaseFunc): Tween3D;

	/** 按名称补间形变目标的权重。 */
	toMorphWeight(model: Model3D, targetName: string, endWeight: number, duration: number, easing?: EaseFunc): Tween3D;

	/** 将从起点到终点的缓动数值传给更新回调。 */
	toNumber(start: number, stop: number, duration: number, updater: (this: void, value: number) => void, easing?: EaseFunc): Tween3D;

	/** 在此步骤开始时执行一次回调。 */
	call(callback: (this: void) => void): Tween3D;

	/** 将后续步骤加入当前并行组，直到调用 `chain()`。 */
	parallel(): Tween3D;

	/** 添加下一步时开启新组，并恢复顺序添加。 */
	chain(): Tween3D;

	/** 设置额外重复次数。0 表示只播放一次，负数表示无限重复。 */
	setLoops(count: number): Tween3D;

	/** 暂停播放。 */
	pause(): void;

	/** 恢复播放。 */
	resume(): void;

	/** 停止并释放此补间，不触发完成回调。 */
	kill(): void;

	/** 添加自然播放结束时触发的回调。 */
	onFinished(handler: (this: void) => void): void;
}

export {Tween3D as Tween3DType};
export namespace Tween3D {
	export type Type = Tween3D;
}

interface Tween3DClass {
	/** 创建一个自动调度的 Tween3D。 */
	(this: void): Tween3D;
}

const tween3DClass: Tween3DClass;
export {tween3DClass as Tween3D};

/** 方向由世界旋转决定的方向光。 */
class DirectionalLight3D extends Node3D {
	private constructor();

	/** sRGB空间中的灯光颜色。 */
	color: Color3;

	/** 灯光强度。 */
	intensity: number;

	/** 是否让该方向光投射阴影。 */
	castShadow: boolean;

	/** 阴影深度比较使用的固定偏移。 */
	shadowBias: number;

	/** 阴影深度比较使用的斜率相关法线偏移。 */
	shadowNormalBias: number;

	/** 以阴影贴图 texel 为单位的阴影过滤半径。设为零会关闭过滤。 */
	shadowSoftness: number;
	/** 阴影范围（世界单位），大于 30 时启用两级级联阴影。 */
	shadowDistance: number;
}

export {DirectionalLight3D as DirectionalLight3DType};
export namespace DirectionalLight3D {
	export type Type = DirectionalLight3D;
}

interface DirectionalLight3DClass {
	/** 创建方向光。 */
	(this: void): DirectionalLight3D;
}

const directionalLight3DClass: DirectionalLight3DClass;
export {directionalLight3DClass as DirectionalLight3D};

/** 位置由世界变换决定的点光源。 */
class PointLight3D extends Node3D {
	private constructor();

	/** sRGB空间中的灯光颜色。 */
	color: Color3;

	/** 灯光强度。 */
	intensity: number;

	/** 灯光的最大有效范围。 */
	range: number;
}

export {PointLight3D as PointLight3DType};
export namespace PointLight3D {
	export type Type = PointLight3D;
}

interface PointLight3DClass {
	/** 创建点光源。 */
	(this: void): PointLight3D;
}

const pointLight3DClass: PointLight3DClass;
export {pointLight3DClass as PointLight3D};

/** 沿节点局部 -Z 轴照射的聚光灯。 */
class SpotLight3D extends Node3D {
	private constructor();
	/** sRGB 光源颜色。 */
	color: Color3;
	/** 光照强度。 */
	intensity: number;
	/** 最大光照范围（世界单位）。 */
	range: number;
	/** 内锥半角（度）。 */
	innerAngle: number;
	/** 外锥半角（度）。 */
	outerAngle: number;
}

export {SpotLight3D as SpotLight3DType};
export namespace SpotLight3D { export type Type = SpotLight3D; }

interface SpotLight3DClass {
	(this: void): SpotLight3D;
}

const spotLight3DClass: SpotLight3DClass;
export {spotLight3DClass as SpotLight3D};

/**
 * ImGui控件使用的字符串缓冲区类。
 */
class Buffer extends Object {
	private constructor();

	/** 缓冲区的大小。 */
	readonly size: number;

	/** 设置或获取缓冲区存储的文本。 */
	text: string;

	/**
	 * 更改缓冲区的大小。
	 * @param size 缓冲区的新大小。
	 */
	resize(size: number): void;

	/** 将缓冲区中的所有字节设置为零。 */
	zeroMemory(): void;
}

export namespace Buffer {
	export type Type = Buffer;
}

/**
* 用于创建Buffer对象的类。
*/
interface BufferClass {
	/**
	 * 创建新的缓冲区实例。
	 * @param size 要创建的缓冲区的大小。
	 * @returns 具有特定大小的新的"Buffer"类型的实例。
	 */
	(this: void, size: number): Buffer;
}

const bufferClass: BufferClass;
export {bufferClass as Buffer};

/**
 * 可以根据其蒙版的alpha值剪切其子节点渲染结果的节点。
 */
class ClipNode extends Node {
	private constructor();

	/**
	 * 定义剪切形状的蒙版节点。
	 */
	stencil: Node | undefined;

	/**
	 * 使像素可见的最小alpha阈值。值的范围从0到1。
	 */
	alphaThreshold: number;

	/**
	 * 是否反转剪切区域。
	 */
	inverted: boolean;
}

export namespace ClipNode {
	export type Type = ClipNode;
}

/**
* 用于创建ClipNode对象的类。
*/
interface ClipNodeClass {
	/**
	 * 创建新的ClipNode对象。
	 * @param stencil 剪切形状的蒙版节点。
	 * @returns 新的ClipNode对象。
	 */
	(this: void, stencil?: Node): ClipNode;
}

const clipNodeClass: ClipNodeClass;
export {clipNodeClass as ClipNode};

export interface SearchFilesResult {
	file: string;
	pos: number;
	line: number;
	column: number;
	content: string;
}

/**
 * 用于管理文件搜索、加载和其他与资源相关的操作的单例对象。
 * 相对文件名依次在搜索路径、`assetPath` 和 `writablePath` 中查找。用 `save` 保存后，可以用同一相对文件名调用 `exist`、`load` 和 `remove`。Lua 的 `require` 不会自动搜索 `writablePath`。
 *
 * @example
 * ```
 * import {Content} from "Dora";
 * const text = Content.load("filename.txt");
 * ```
 */
class Content {
	private constructor();

	/** 用于搜索资源文件的目录数组。 */
	searchPaths: string[];

	/** 包含只读资源的目录的路径。只有在平台 Windows、MacOS 和 Linux 上能被设置为新路径。 */
	assetPath: string;

	/** 可以写入文件的目录的路径。只有在平台 Windows、MacOS 和 Linux 上能被设置为新路径。 默认与 `appPath` 相同。 */
	writablePath: string;

	/** 游戏引擎应用程序存储目录的路径。 */
	appPath: string;

	/**
	 * 加载具有指定文件名的文件的内容。
	 * @param filename 要加载的文件的名称。
	 * @returns 加载的文件的内容。
	 */
	load(filename: string): string;

	/**
	 * 按字节范围读取，支持二进制文件、ZIP 条目和 APK 资源，不会将整个文件读入内存。
	 * 压缩条目从头逐块解压，内存有界，但较大偏移可能较慢。
	 * @param filename 要读取的文件名。
	 * @param offset 解压后文件中从 0 开始的非负整数字节偏移。
	 * @param length 最多读取的字节数，必须为非负整数。
	 * @returns 二进制字符串；到末尾时可能短于请求长度。到达末尾、长度为 0、参数无效或读取失败时返回空字符串。
	 */
	read(filename: string, offset: number, length: number): string;

	/**
	 * 加载具有指定文件名和可选表名的 Excel 文件的内容。
	 * @param filename 要加载的 Excel 文件的名称。
	 * @param sheetNames 表示要加载的表的名称的字符串数组。如果未提供，将加载所有表。
	 * @returns 包含 Excel 文件中数据的表。键是表名，值是包含表的行和列的表。
	 */
	loadExcel(filename: string, sheetNames?: string[]): {
		[sheetName: string]: (/* column */ string | number)[][] | undefined
	} | undefined;

	/**
	 * 将指定的内容保存到具有指定文件名的文件中。
	 * 相对路径命中搜索路径或资源路径中的文件时覆盖该文件，否则保存到 writablePath 下。
	 * @param filename 要保存的文件的名称。
	 * @param content 要保存到文件的内容。
	 * @returns 如果内容成功保存到文件，则为`true`，否则为`false`。
	 */
	save(filename: string, content: string): boolean;

	/**
	 * 检查是否存在具有指定文件名的文件。
	 * @param filename 要检查的文件的名称。
	 * @returns 如果文件存在，则为`true`，否则为`false`。
	 */
	exist(filename: string): boolean;

	/**
	 * 创建具有指定路径的新目录。
	 * 相对写入目标优先使用搜索路径或资源路径的命中结果，未命中时使用 writablePath。
	 * @param path 要创建的目录的路径。
	 * @returns 如果目录已创建，则为`true`，否则为`false`。
	 */
	mkdir(path: string): boolean;

	/**
	 * 检查指定的路径是否为目录。
	 * @param path 要检查的路径。
	 * @returns 如果路径是目录，则为`true`，否则为`false`。
	 */
	isdir(path: string): boolean;

	/**
	 * 删除具有指定路径的文件或目录。
	 * @param path 要删除的文件或目录的路径。
	 * @returns 如果文件或目录已删除，则为`true`，否则为`false`。
	 */
	remove(path: string): boolean;

	/**
	 * 将指定路径中的文件或目录复制到目标路径。
	 * 相对源路径和目标路径优先使用搜索路径或资源路径的命中结果，未命中时回退到 writablePath。
	 * @param srcPath 要复制的文件或目录的路径。
	 * @param dstPath 要复制文件的路径。
	 * @returns 如果文件或目录已复制到目标路径，则为`true`，否则为`false`。
	 */
	copy(srcPath: string, dstPath: string): boolean;

	/**
	 * 将指定路径中的文件或目录移动到目标路径。
	 * 相对源路径和目标路径优先使用搜索路径或资源路径的命中结果，未命中时回退到 writablePath。
	 * @param srcPath 要移动的文件或目录的路径。
	 * @param dstPath 要移动文件的路径。
	 * @returns 如果文件或目录已移动到目标路径，则为`true`，否则为`false`。
	 */
	move(srcPath: string, dstPath: string): boolean;

	/**
	 * 检查指定路径是否为绝对路径。
	 * @param path 要检查的路径。
	 * @returns 如果路径是绝对路径，则为`true`，否则为`false`。
	 */
	isAbsolutePath(path: string): boolean;

	/**
	 * 获取具有指定文件名的文件的完整路径。
	 * @param filename 要获取其完整路径的文件的名称。
	 * @returns 文件的完整路径。
	 */
	getFullPath(filename: string): string;

	/**
	 * 获取文件属性，包括字节长度以及文件是否可能是二进制文件。
	 * @param filename 要检查的文件名。
	 * @returns 文件字节长度和二进制标记；找不到文件时返回 `undefined`。
	 */
	getAttr(filename: string): LuaMultiReturn<[number, boolean]> | LuaMultiReturn<[undefined, undefined]>;

	/**
	 * 在指定索引处插入搜索路径。
	 * @param index 要插入搜索路径的索引。
	 * @param path 要插入的搜索路径。
	 */
	insertSearchPath(index: number, path: string): void;

	/**
	 * 在列表的末尾添加新的搜索路径。
	 * @param path 要添加的搜索路径。
	 */
	addSearchPath(path: string): void;

	/**
	 * 从列表中删除指定的搜索路径。
	 * @param path 要删除的搜索路径。
	 */
	removeSearchPath(path: string): void;

	/**
	 * 异步加载具有指定文件名的文件的内容。
	 * @param filename 要加载的文件的名称。
	 * @returns 加载的文件的内容。
	 */
	loadAsync(filename: string): string;

	/**
	 * 异步加载具有指定文件名和可选表名的 Excel 文件的内容。
	 * @param filename 要加载的 Excel 文件的名称。
	 * @param sheetNames 表示要加载的表的名称的字符串数组。如果未提供，将加载所有表。
	 * @returns 包含 Excel 文件中数据的表。键是表名，值是包含表的行和列的表。
	 */
	loadExcelAsync(filename: string, sheetNames?: string[]): {
		[sheetName: string]: (/* column */ string | number)[][]
	} | undefined;

	/**
	 * 异步将指定的内容保存到具有指定文件名的文件中。
	 * 相对路径命中搜索路径或资源路径中的文件时覆盖该文件，否则保存到 writablePath 下。
	 * @param filename 要保存的文件的名称。
	 * @param content 要保存到文件的内容。
	 * @returns 如果内容成功保存到文件，则为 `true`，否则为 `false`。
	 */
	saveAsync(filename: string, content: string): boolean;

	/**
	 * 异步地将源路径的文件或文件夹复制到目标路径。
	 * 相对源路径和目标路径优先使用搜索路径或资源路径的命中结果，未命中时回退到 writablePath。
	 * @param src 要复制的文件或文件夹的路径。
	 * @param dst 复制文件的目标路径。
	 * @returns 如果文件或文件夹成功复制，则返回`true`，否则返回`false`。
	 */
	copyAsync(src: string, dst: string): boolean;

	/**
	 * 异步地将指定的文件夹压缩为具有指定文件名的ZIP存档。
	 * 相对源路径和目标路径优先使用搜索路径或资源路径的命中结果，未命中时回退到 writablePath。
	 * @param folderPath 要压缩的文件夹的路径，应在资产可写路径下。
	 * @param zipFile 要创建的ZIP存档的名称。
	 * @param filter 过滤器函数，用于过滤包含在存档中的文件。该函数接受文件名作为输入，并返回布尔值，表示是否包含该文件。如果未提供，将包含所有文件。
	 * @returns 如果文件夹成功压缩，则返回`true`，否则返回`false`。
	 */
	zipAsync(folderPath: string, zipFile: string, filter?: (this: void, filename: string) => boolean): boolean;

	/**
	 * 获取指定目录及其子目录中所有文件的名称。
	 * @param path 要搜索的目录的路径。
	 * @param globs 用于匹配文件名或相对路径的 glob 模式列表。示例：
	 * - 目标目录下（不包含子目录）的 .txt 文件和 .json 文件：["*.txt", "*.json"]
	 * - 目标目录下的所有文件，但排除 .txt 文件：["**", "!**.txt"]
	 * @param extensionLevels 可选的扩展名优先级映射，用于同名不同后缀时选择优先级最高的文件。
	 * @param followSymlinks 遍历时是否包含遇到的符号链接，默认为 true。
	 * @returns 指定目录及其子目录中所有文件的名称的数组。
	 */
	glob(path: string, globs: string[], extensionLevels?: Record<string, number>, followSymlinks?: boolean): string[];

	/**
	 * 异步地将ZIP存档解压缩到指定的文件夹。
	 * 相对源路径和目标路径优先使用搜索路径或资源路径的命中结果，未命中时回退到 writablePath。
	 * @param zipFile 要解压缩的ZIP存档的名称，应该是资产可写路径下的文件。
	 * @param folderPath 要解压缩到的文件夹的路径，应在资产可写路径下。
	 * @param filter 过滤器函数，用于过滤包含在存档中的文件。该函数接受文件名作为输入，并返回布尔值，表示是否包含该文件。如果未提供，将包含所有文件。
	 * @returns 如果文件夹成功解压缩，则返回`true`，否则返回`false`。
	 */
	/** 可选上限在解包前检查总字节数和文件数，0 表示不限。不安全的路径始终被拒绝。 */
	unzipAsync(zipFile: string, folderPath: string, filter?: (this: void, filename: string) => boolean, maxBytes?: number, maxFiles?: number): boolean;

	/**
	 * 异步搜索文件并返回匹配结果，应在协程线程中调用。
	 * @param path 搜索根路径，空字符串表示资源根目录。
	 * @param exts 需要包含的扩展名列表，空数组表示不过滤。
	 * @param extensionLevels 扩展名到优先级的映射，用于同名不同后缀时选择优先级最高的文件。
	 * @param globs 需要匹配的文件名通配符列表。
	 * @param pattern 搜索的匹配模式。
	 * @param useRegex 是否使用正则匹配（默认 false）。
	 * 正则通配符支持:
	 * '.'        点，匹配任意单个字符
	 * '^'        行首锚点，匹配字符串开始位置
	 * '$'        行尾锚点，匹配字符串结束位置
	 * '*'        星号，匹配前面的内容零次或多次（贪婪）
	 * '+'        加号，匹配前面的内容一次或多次（贪婪）
	 * '?'        问号，匹配前面的内容零次或一次（非贪婪）
	 * '[abc]'    字符集，匹配括号内的任意一个字符（如 'a'、'b'、'c'）
	 * '[^abc]'   反集，匹配不是括号内任意字符的内容
	 * '[a-zA-Z]' 字符范围，匹配 a 到 z 或 A 到 Z 范围内的字符
	 * '\s'       匹配任意空白字符（如：\t \f \r \n \v 和空格）
	 * '\S'       匹配任意非空白字符
	 * '\w'       匹配任意字母、数字或下划线（[a-zA-Z0-9_]）
	 * '\W'       匹配任意非字母、数字或下划线的字符
	 * '\d'       匹配任意数字（[0-9]）
	 * '\D'       匹配任意非数字字符
	 * @param caseSensitive 是否区分大小写（默认 false）。
	 * @param includeContent 是否返回匹配内容片段（默认 false）。
	 * @param contentWindow includeContent 为 true 时返回匹配附近的字符数量。
	 * @param callback 每条结果回调，返回 true 可中止搜索。
	 * @returns 搜索结果列表。
	 */
	searchFilesAsync(
		path: string,
		exts: string[],
		extensionLevels: Record<string, number>,
		globs: string[],
		pattern: string,
		useRegex?: boolean,
		caseSensitive?: boolean,
		includeContent?: boolean,
		contentWindow?: number,
		callback?: (this: void, result: SearchFilesResult) => boolean
	): SearchFilesResult[];

	/**
	 * 获取指定目录中所有子目录的名称。
	 * @param path 要搜索的目录的路径。
	 * @returns 指定目录中所有子目录的名称的数组。
	 */
	getDirs(path: string): string[];

	/**
	 * 获取指定目录中所有文件的名称。
	 * @param path 要搜索的目录的路径。
	 * @returns 指定目录中所有文件的名称的数组。
	 */
	getFiles(path: string): string[];

	/**
	 * 获取指定目录及其子目录中所有文件的名称。
	 * @param path 要搜索的目录的路径。
	 * @returns 指定目录及其子目录中所有文件的名称的数组。
	 */
	getAllFiles(path: string): string[];

	/**
	 * 清除相对路径到完整路径的映射的搜索路径缓存。
	 */
	clearPathCache(): void;
}

const content: Content;
export {content as Content};

/**
 * `Shader` 接受的着色器阶段名称。
 */
export type ShaderStageName = "Vertex" | "Fragment" | "Compute";

/**
 * 用于在运行时编译 Dora 着色器的单例对象。
 */
interface Shader {
	/**
	 * 编译着色器源码文件，并将编译后的字节码写入目标文件。
	 * @param sourceFile 着色器源码文件路径。
	 * @param targetFile 编译后着色器字节码的输出文件路径，请使用 `.bin` 后缀。
	 * @param stage 着色器阶段名称，只能是 `"Vertex"`、`"Fragment"` 或 `"Compute"`。
	 * @returns 成功时返回 `true`，失败时返回 `false` 和错误字符串。
	 */
	compile(
		sourceFile: string,
		targetFile: string,
		stage: ShaderStageName
	): LuaMultiReturn<[true, undefined]> | LuaMultiReturn<[undefined, string]>;

	/**
	 * 使用引擎内部的着色器队列异步编译着色器源码文件，并将编译后的字节码写入目标文件。
	 * 这个函数必须在协程线程中调用。
	 * @param sourceFile 着色器源码文件路径。
	 * @param targetFile 编译后着色器字节码的输出文件路径，请使用 `.bin` 后缀。
	 * @param stage 着色器阶段名称，只能是 `"Vertex"`、`"Fragment"` 或 `"Compute"`。
	 * @returns 成功时返回 `true`，失败时返回 `false` 和错误字符串。
	 */
	compileAsync(
		sourceFile: string,
		targetFile: string,
		stage: ShaderStageName
	): LuaMultiReturn<[true, undefined]> | LuaMultiReturn<[false, string]>;
}

const shader: Shader;
export {shader as Shader};

/**
 * 将日志消息打印到控制台。
 * @param level 要打印的日志级别。
 * @param msg 要打印的日志消息。
 */
export function Log(this: void, level: "Info" | "Warn" | "Error", msg: string): void;

/**
 * 数据库列的类型定义。
 * 布尔类型仅使用布尔值false表示数据库NULL值。
 */
type DBColumn = number | string | boolean;

/**
 * 数据库行的类型定义。
 */
type DBRow = DBColumn[];

/**
 * SQL查询的类型定义。
 * 可以是SQL命令或SQL命令和对应的参数数组。
 */
export type SQL = string | [string, DBRow[]];

/**
 * 代表数据库的接口。
 */
interface DB {
	/**
	 * 检查是否存在特定名称的附加数据库。
	 * @param dbName 要检查的附加数据库的名称。
	 * @returns 附加数据库是否存在。
	 */
	existDB(dbName: string): boolean;

	/**
	 * 检查数据库中是否存在表。
	 * @param tableName 要检查的表的名称。
	 * @param schema [可选] 要检查的模式的名称。
	 * @returns 表是否存在。
	 */
	exist(tableName: string, schema?: string): boolean;

	/**
	 * 执行一系列SQL语句作为一个单独的事务。
	 * @param sqls 要执行的SQL语句列表。
	 * @returns 事务是否成功。
	 */
	transaction(sqls: SQL[]): boolean;

	/**
	 * 异步地执行一系列SQL语句作为一个单独的事务。
	 * @param sqls 要执行的SQL语句列表。
	 * @returns 事务是否成功。
	 */
	transactionAsync(sqls: SQL[]): boolean;

	/**
	 * 执行SQL查询并将结果返回为行列表。
	 * @param sql 要执行的SQL语句。
	 * @param args [可选] 要替换到SQL语句中的值列表。
	 * @param withColumn [可选] 是否在结果中包含列名（默认为false）。
	 * @returns 查询返回的行列表，如果执行失败，则返回 undefined。
	 */
	query(sql: string, args?: DBRow, withColumn?: boolean): DBRow[] | undefined;

	/**
	 * 执行SQL查询并将结果返回为行列表。
	 * @param sql 要执行的SQL语句。
	 * @param withColumn [可选] 是否在结果中包含列名（默认为false）。
	 * @returns 查询返回的行列表，如果执行失败，则返回 undefined。
	 */
	query(sql: string, withColumn?: boolean): DBRow[] | undefined;

	/**
	 * 在一个事务中将数据行插入到表中。
	 * @param tableName 要插入的表的名称。
	 * @param values 要插入到表中的值。
	 * @returns 插入是否成功。
	 */
	insert(tableName: string, values: DBRow[]): boolean;

	/**
	 * 执行SQL语句并返回受影响的行数。
	 * @param sql 要执行的SQL语句。
	 * @returns 语句影响的行数，如果执行失败，则返回-1。
	 */
	exec(sql: string): number;

	/**
	 * 执行SQL语句并返回受影响的行数。
	 * @param sql 要执行的SQL语句。
	 * @param values 要替换到SQL语句中的值列表。
	 * @returns 语句影响的行数，如果执行失败，则返回-1。
	 */
	exec(sql: string, values: DBRow): number;

	/**
	 * 在一个事务中执行SQL语句并返回受影响的行数。
	 * @param sql 要执行的SQL语句。
	 * @param values 要替换到SQL语句中的值列表。
	 * @returns 语句影响的行数，如果执行失败，则返回-1。
	 */
	exec(sql: string, values: DBRow[]): number;

	/**
	 * 异步地在一个事务中将数据行插入到表中。
	 * @param tableName 要插入的表的名称。
	 * @param values 要插入到表中的值。
	 * @returns 插入是否成功。
	 */
	insertAsync(tableName: string, values: DBRow[]): boolean;

	/**
	 * 异步地在一个事务中将Excel文件中的数据插入到表中。
	 * @param tableSheets 要插入的表的名称。
	 * @param excelFile 包含数据的Excel文件的路径。
	 * @param startRow 开始插入数据的行号。行号从1开始。
	 * @returns 插入是否成功。
	 */
	insertAsync(tableSheets: string[], excelFile: string, startRow: number): boolean;

	/**
	 * 异步地在一个事务中将Excel文件中的数据插入到表中。
	 * @param tableSheets 要插入的表名和相应的表名列表。
	 * @param excelFile 包含数据的Excel文件的路径。
	 * @param startRow 开始插入数据的行号。行号从1开始。
	 * @returns 插入是否成功。
	 */
	insertAsync(tableSheets: [string, string][], excelFile: string, startRow: number): boolean;

	/**
	 * 异步地执行 SQL 查询并将结果返回为行列表。
	 * @param sql 要执行的 SQL 语句。
	 * @param args [可选] 要替换到 SQL 语句中的值列表。
	 * @param withColumn [可选] 是否在结果中包含列名（默认为 false）。
	 * @returns 查询返回的行列表，如果执行失败，则返回 undefined。
	 */
	queryAsync(sql: string, args?: DBRow, withColumn?: boolean): DBRow[] | undefined;

	/**
	 * 异步地执行 SQL 查询并将结果返回为行列表。
	 * @param sql 要执行的 SQL 语句。
	 * @param withColumn [可选] 是否在结果中包含列名（默认为 false）。
	 * @returns 查询返回的行列表，如果执行失败，则返回 undefined。
	 */
	queryAsync(sql: string, withColumn?: boolean): DBRow[] | undefined;

	/**
	 * 异步地在一个事务中执行SQL语句并返回受影响的行数。
	 * @param sql 要执行的SQL语句。
	 * @param values 要替换到SQL语句中的值列表。
	 * @returns 语句影响的行数，如果执行失败，则返回-1。
	 */
	execAsync(sql: string, values: DBRow[]): number;

	/**
	 * 异步地执行SQL语句并返回受影响的行数。
	 * @param sql 要执行的SQL语句。
	 * @returns 语句影响的行数，如果执行失败，则返回-1。
	 */
	execAsync(sql: string): number;
}

const db: DB;
export {db as DB};

/**
 * 单例类，管理游戏场景树并提供不同游戏用途的多种场景根节点。
 *
 * @example
 * ```
 * import {Director} from "Dora";
 * Director.entry.addChild(node);
 * ```
 */
class Director {
	private constructor();

	/** 查找可运行的工程入口。将 includeSource 设为 true 也可识别开发工程的源码。 */
	findProjectEntry(path: string, recursive?: boolean, includeSource?: boolean): { file: string; root: string; kind: "dora" | "tic80" | "love" | "godot"; needsBuild: boolean } | undefined;

	/** 使用原生启动界面加载内嵌引擎游戏或 Dora Wasm 入口。 */
	runProjectGame(file: string): LuaMultiReturn<[boolean, string?]>;

	/**
	 * 游戏世界的背景颜色。
	 */
	clearColor: Color;

	/**
	 * 提供对游戏调度器的访问，用于调度任务，如动画和游戏事件。
	 */
	scheduler: Scheduler;

	/**
	 * 2D用户界面元素（如按钮和标签）的根节点。
	 */
	readonly ui: Node;

	/**
	 * 引擎自有移动端界面的持久根节点。
	 * 它不会被 `cleanup()` 清理，并始终渲染在普通场景与 ImGui 之上。
	 */
	readonly systemUI: Node;

	/**
	 * 具有3D投影效果的3D用户界面元素的根节点。
	 */
	readonly ui3D: Node;

	/**
	 * 游戏起点的根节点。
	 */
	readonly entry: View3D;

	/**
	 * 后渲染场景树的根节点。
	 */
	readonly postNode: Node;

	/**
	 * 提供对系统调度器的访问，用于低级系统任务。不应在其中放置任何游戏逻辑。
	 */
	readonly systemScheduler: Scheduler;

	/**
	 * 提供对用于处理后游戏逻辑的调度器的访问。
	 */
	readonly postScheduler: Scheduler;

	/**
	 * Director的摄像机堆栈中当前活动的摄像机。
	 */
	readonly currentCamera: Camera;

	/**
	 * 是否通过内置的 Web Socket 服务器发送收集的性能统计信息。只对 Web IDE 有用.
	*/
	profilerSending: boolean;

	/**
	 * 向Director的摄像机堆栈添加新摄像机，并将其设置为当前摄像机。
	 * @param camera 要添加的摄像机。
	 */
	pushCamera(camera: Camera): void;

	/**
	 * 从Director的摄像机堆栈中移除当前摄像机。
	 */
	popCamera(): void;

	/**
	 * 从Director的摄像机堆栈中移除指定的摄像机。
	 * @param camera 要移除的摄像机。
	 * @returns 如果摄像机被移除，则返回True，否则返回False。
	 */
	removeCamera(camera: Camera): boolean;

	/**
	 * 从Director的摄像机堆栈中移除所有摄像机。
	 */
	clearCamera(): void;

	/**
	 * 清理Director管理的所有资源，包括场景树和摄像机。
	 */
	cleanup(): void;

	/** 清理持久系统界面根节点；下次访问时会重新创建。 */
	clearSystemUI(): void;

	/** Begin an exclusive game capture scope before starting a preview entry. */
	beginGameCapture(): boolean;
	/** End the scope and cancel any capture not yet submitted to the GPU. */
	endGameCapture(): void;
	/** 在桌面端游戏预览中按下一个触点。坐标以游戏截图左上角为原点，使用归一化值。 */
	beginGameCaptureTouch(point: Vec2.Type): boolean;
	/** 结束预览触点。传入 true 时取消触摸，不触发点击。 */
	endGameCaptureTouch(cancelled: boolean): boolean;
	/** Capture the next composed game frame as PNG, excluding existing tool UI.
	 * Returns false if unavailable or busy. An accepted request invokes handler after saving.
	 */
	captureGameAsync(filename: string, handler: (this: void, success: boolean, capturedAt: number, sourceSize: Size) => void): boolean;
}

const director: Director;
export {director as Director};

/**
 * 动画模型系统类。
 */
class Playable extends Node {
	protected constructor();

	/**
	 * 动画的外观。
	 */
	look: string;

	/**
	 * 动画的播放速度。
	 */
	speed: number;

	/**
	 * 动画的恢复时间，以秒为单位。
	 * 用于从一个动画过渡到另一个动画。
	 */
	recovery: number;

	/**
	 * 动画是否水平翻转。
	 */
	fliped: boolean;

	/**
	 * 当前播放的动画名称。
	 */
	readonly current: string;

	/**
	 * 最后完成的动画名称。
	 */
	readonly lastCompleted: string;

	/**
	 * 通过其名称获取动画模型上的关键点。
	 * 在 Model 动画系统中，关键点是模型上设置的特定点。在 DragonBone 中，关键点是骨骼的位置。在 Spine2D 中，关键点是顶点附件的位置。
	 * @param name 要获取的关键点的名称。
	 * @returns 关键点值作为Vec2。
	 */
	getKey(name: string): Vec2;

	/**
	 * 播放模型中的动画。
	 * @param name 要播放的动画的名称。
	 * @param loop 是否循环播放动画（默认为false）。
	 * @returns 动画的持续时间，以秒为单位。
	 */
	play(name: string, loop?: boolean): number;

	/**
	 * 停止当前播放的动画。
	 */
	stop(): void;

	/**
	 * 将子节点附加到动画模型上的插槽。
	 * @param name 要设置的插槽的名称。
	 * @param item 要设置插槽的节点。
	 */
	setSlot(name: string, item: Node | undefined): void;

	/**
	 * 获取附加到动画模型的子节点。
	 * @param name 要获取的插槽的名称。
	 * @returns 插槽中的节点，如果插槽中没有节点，则返回 undefined。
	 */
	getSlot(name: string): Node | undefined;

	/**
	 * 注册一个回调函数，当动画播放完成时触发。
	 * @param callback 要注册的回调函数。
	 */
	onAnimationEnd(callback: (this: void, name: string, playable: Playable) => void): void;
}

export namespace Playable {
	export type Type = Playable;
}

/**
* 用于创建'Playable'对象实例的类。
*/
interface PlayableClass {
	/**
	 * 从指定的动画文件创建新的'Playable'实例。
	 * @param filename 要加载的动画文件的文件名。
	 * 支持DragonBone，Spine2D和Dora Model文件。
	 * 应为以下格式之一：
	 *  "model:" + modelFile
	 *  "spine:" + spineStr
	 *  "bone:" + dragonBoneStr
	 * @returns 新的'Playable'实例，如果加载失败，则为 undefined。
	 */
	(this: void, filename: string): Playable | undefined;
}

const playableClass: PlayableClass;
export {playableClass as Playable};

/**
 * 使用DragonBones动画系统实现的'Playable'动画模型类。
 */
class DragonBone extends Playable {
	private constructor();

	/**
	 * 是否显示调试图形。
	 */
	showDebug: boolean;

	/**
	 * 是否启用命中测试。
	 */
	hitTestEnabled: boolean;

	/**
	 * 检查点是否在实例的边界内，并返回该点处的骨骼或插槽的名称，如果没有找到骨骼或插槽，则返回undefined。
	 * @param x 要检查的点的x坐标。
	 * @param y 要检查的点的y坐标。
	 * @returns 该点处的骨骼或插槽的名称，如果没有找到骨骼或插槽，则返回undefined。
	 */
	containsPoint(x: number, y: number): string | undefined;

	/**
	 * 检查一条线段是否与实例的边界相交，并返回交点处的骨骼或插槽的名称，如果没有找到骨骼或插槽，则返回undefined。
	 * @param x1 线段起点的x坐标。
	 * @param y1 线段起点的y坐标。
	 * @param x2 线段终点的x坐标。
	 * @param y2 线段终点的y坐标。
	 * @returns 交点处的骨骼或插槽的名称，如果没有找到骨骼或插槽，则返回undefined。
	 */
	intersectsSegment(x1: number, y1: number, x2: number, y2: number): string | undefined;
}

export namespace DragonBone {
	export type Type = DragonBone;
}

/**
* 用于创建'DragonBone'对象实例的类。
*/
interface DragonBoneClass {
	/**
	 * 返回指定DragonBone文件字符串的可用外观列表。
	 * @param boneStr 要获取外观的DragonBone文件字符串。
	 * @returns 代表可用外观的字符串列表。
	 */
	getLooks(boneStr: string): string[];

	/**
	 * 返回指定DragonBone文件字符串的可用动画列表。
	 * @param boneStr 要获取动画的DragonBone文件字符串。
	 * @returns 代表可用动画的字符串列表。
	 */
	getAnimations(boneStr: string): string[];

	/**
	 * 使用指定的骨骼字符串创建新的'DragonBone'实例。
	 * @param boneStr 用于创建新实例的`DragonBone`文件名字符串。
	 * `DragonBone`文件名字符串可以是不带扩展名的文件路径，例如 "DragonBone/item"，或包含所有相关扩展名的完整文件路径，例如："DragonBone/item_ske.json|DragonBone/item_tex.json"。
	 * 并且可以在分号后添加骨架名称。例如 "DragonBone/item;mainArmature" 或 "DragonBone/item_ske.json|DragonBone/item_tex.json;mainArmature"。
	 * @returns 新的'DragonBone'实例。
	 */
	(this: void, boneStr: string): DragonBone | undefined;

	/**
	 * 使用指定的骨骼文件和图集文件创建新的'DragonBone'实例。此函数只加载一个骨架。
	 * @param boneFile 要加载的骨骼文件的文件名。
	 * @param atlasFile 要加载的图集文件的文件名。
	 * @returns 具有指定骨骼文件和图集文件的新的'DragonBone'实例。
	 */
	(this: void, boneFile: string, atlasFile: string): DragonBone | undefined;
}

const dragonBoneClass: DragonBoneClass;
export {dragonBoneClass as DragonBone};

/**
 * 使用Spine引擎实现的动画系统。
 */
class Spine extends Playable {
	private constructor();

	/** 是否显示调试图形。 */
	showDebug: boolean;

	/** 是否启用命中测试。 */
	hitTestEnabled: boolean;

	/**
	 * 设置Spine骨架中骨骼的旋转。
	 * @param name 要旋转的骨骼的名称。
	 * @param rotation 旋转骨骼的量，以度为单位。
	 * @returns 旋转是否成功设置。
	 */
	setBoneRotation(name: string, rotation: number): boolean;

	/**
	 * 检查空间中的点是否在 Spine 骨架的边界内。
	 * @param x 要检查的点的x坐标。
	 * @param y 要检查的点的y坐标。
	 * @returns 点处的骨骼的名称，如果点处没有骨骼，则返回 undefined。
	 */
	containsPoint(x: number, y: number): string | undefined;

	/**
	 * 检查一条线段是否与实例的边界相交，并返回交点处的骨骼或插槽的名称，如果没有找到骨骼或插槽，则返回 undefined。
	 * @param x1 线段起点的 x 坐标。
	 * @param y1 线段起点的 y 坐标。
	 * @param x2 线段终点的 x 坐标。
	 * @param y2 线段终点的 y 坐标。
	 * @returns 交点处的骨骼或插槽的名称，如果没有找到骨骼或插槽，则返回 undefined。
	 */
	intersectsSegment(x1: number, y1: number, x2: number, y2: number): string | undefined;
}

export namespace Spine {
	export type Type = Spine;
}

/**
* 用于创建'Spine'动画模型对象实例的类。
*/
interface SpineClass {
	/**
	 * 返回指定Spine2D文件字符串的可用外观列表。
	 * @param spineStr 要获取外观的Spine2D文件字符串。
	 * @returns 代表可用外观的字符串列表。
	 */
	getLooks(spineStr: string): string[];

	/**
	 * 返回指定Spine2D文件字符串的可用动画列表。
	 * @param spineStr 要获取动画的Spine2D文件字符串。
	 * @returns 代表可用动画的字符串列表。
	 */
	getAnimations(spineStr: string): string[];

	/**
	 * 使用指定的Spine字符串创建新的'Spine'实例。
	 * @param spineStr 用于创建新实例的`Spine2D`文件名字符串。
	 * `Spine2D`文件名字符串可以是不带扩展名的文件路径，例如：“Spine/item”，也可以是带有所有相关文件的文件路径，例如 “Spine/item.skel|Spine/item.atlas” 或 “Spine/item.json|Spine/item.atlas”。
	 * @returns 新的'Spine'实例。
	 */
	(this: void, spineStr: string): Spine | undefined;

	/**
	 * 使用指定的骨架文件和图集文件创建新的 `Spine` 实例。
	 * @param skelFile 要加载的骨架文件的文件名。
	 * @param atlasFile 要加载的图集文件的文件名。
	 * @returns 具有指定骨架文件和图集文件的新的 `Spine` 实例。
	 */
	(this: void, skelFile: string, atlasFile: string): Spine | undefined;
}

const spineClass: SpineClass;
export {spineClass as Spine};

/**
 * 'Playable'动画模型类的另一种实现。
 */
class Model extends Playable {
	protected constructor();

	/**
	 * 是否将动画模型反向播放。
	 */
	reversed: boolean;

	/**
	 * 当前动画的持续时间。
	 */
	readonly duration: number;

	/**
	 * 动画模型当前是否正在播放。
	 */
	readonly playing: boolean;

	/**
	 * 动画模型当前是否已暂停。
	 */
	readonly paused: boolean;

	/**
	 * 检查模型中是否存在动画。
	 * @param name 要检查的动画的名称。
	 * @returns 动画是否存在于模型中。
	 */
	hasAnimation(name: string): boolean;

	/**
	 * 暂停当前正在播放的动画。
	 */
	pause(): void;

	/**
	 * 恢复当前已暂停的动画，或者如果指定，则播放新动画。
	 * @param name [可选] 要播放的动画的名称。
	 * @param loop [可选] 是否循环播放动画（默认为false）。
	 */
	resume(name?: string, loop?: boolean): void;

	/**
	 * 将当前动画重置为其初始状态。
	 */
	reset(): void;

	/**
	 * 将动画更新到指定的时间，并可选择反向播放。
	 * @param elapsed 要更新到的时间。
	 * @param reversed [可选] 是否反向播放动画（默认为false）。
	 */
	updateTo(elapsed: number, reversed?: boolean): void;

	/**
	 * 获取具有指定名称的节点。
	 * @param name 要获取的节点的名称。
	 * @returns 具有指定名称的节点。
	 */
	getNodeByName(name: string): Node;

	/**
	 * 对模型中的每个节点调用指定的函数，并在函数返回false时停止。在迭代过程中，节点不能被添加或删除。
	 * @param func 要对每个节点调用的函数。
	 * @returns 函数是否被调用了所有节点。
	 */
	eachNode(func: (this: void, node: Node) => boolean): boolean;
}

export namespace Model {
	export type Type = Model;
}

/**
 * 用于创建'Model'对象实例的类。
 */
interface ModelClass {
	/**
	 * 返回占位使用的'Model'实例，该实例无法执行任何操作。
	 * @returns 占位用的'Model'实例。
	 */
	dummy(): Model;

	/**
	 * 从指定的模型文件中获取切片文件。
	 * @param filename 要搜索的模型文件的文件名。
	 * @returns 切片文件的名称。
	 */
	getClipFile(filename: string): string;

	/**
	 * 从指定的模型文件中获取一组外观名称。
	 * @param filename 要搜索的模型文件的文件名。
	 * @returns 在模型文件中找到的外观名称数组。
	 */
	getLooks(filename: string): string[];

	/**
	 * 从指定的模型文件中获取一组动画名称。
	 * @param filename 要搜索的模型文件的文件名。
	 * @returns 在模型文件中找到的动画名称数组。
	 */
	getAnimations(filename: string): string[];

	/**
	 * 从指定的模型文件创建新的 `Model` 实例。
	 * @param filename 要加载的模型文件的文件名。
	 * 可以是带有或不带有扩展名的文件名，例如："Model/item" 或 "Model/item.model"。
	 * @returns 新的 `Model` 实例。
	 */
	(this: void, filename: string): Model | undefined;
}

const modelClass: ModelClass;
export {modelClass as Model};

/**
 * 用于绘制简单形状（如点、线和多边形）的场景节点类。
 */
class DrawNode extends Node {
	private constructor();

	/**
	 * 绘制时是否写入深度缓冲区（默认为false）。
	 */
	depthWrite: boolean;

	/**
	 * 用于绘制形状的混合函数。
	 */
	blendFunc: BlendFunc;

	/**
	 * 在指定位置绘制指定半径和颜色的点。
	 * @param pos 点的位置。
	 * @param radius 点的半径。
	 * @param color 点的颜色（默认为白色）。
	 */
	drawDot(pos: Vec2, radius: number, color?: Color): void;

	/** 在指定中心绘制圆。 */
	drawCircle(center: Vec2, radius: number, color?: Color): void;

	/** 绘制带可选边框的矩形。 */
	drawRect(rect: Rect, fillColor?: Color, borderWidth?: number, borderColor?: Color): void;

	/** 在指定中心绘制填充椭圆。 */
	drawEllipse(center: Vec2, radiusX: number, radiusY: number, color?: Color): void;

	/**
	 * 用指定的半径和颜色绘制两点之间的线段。
	 * @param from 线的起点。
	 * @param to 线的终点。
	 * @param radius 线的半径。
	 * @param color 线的颜色（默认为白色）。
	 */
	drawSegment(from: Vec2, to: Vec2, radius: number, color?: Color): void;

	/** 绘制圆头端点、尖角连接的连续折线，过长尖角使用斜切连接。radius 为线宽的一半；忽略相邻重复顶点。 */
	drawPolyline(verts: Vec2[], radius: number, color?: Color, closed?: boolean): void;

	/** 以度为单位绘制圆弧：零度朝向 +X，角度增大朝向 +Y。角度差按正负方向最多绘制一圈；整圈自动闭合。lineRadius 为线宽的一半。 */
	drawArc(center: Vec2, radius: number, startAngle: number, endAngle: number, lineRadius: number, color?: Color): void;

	/** 绘制圆角矩形。圆角半径限制为较短边的一半，零半径绘制普通矩形；borderWidth 为居中边框宽度的一半。 */
	drawRoundedRect(rect: Rect, cornerRadius: number, fillColor?: Color, borderWidth?: number, borderColor?: Color): void;

	/** 绘制圆环，要求 0 <= innerRadius < outerRadius。内半径为零时填充中心；可选边框沿内外轮廓居中绘制，borderWidth 为半宽。 */
	drawRing(center: Vec2, innerRadius: number, outerRadius: number, fillColor?: Color, borderWidth?: number, borderColor?: Color): void;

	/** 绘制扇形，角度以度为单位，从 +X 朝向 +Y 增大。正负角度差最多绘制一圈；整圈不绘制径向边，起止角相同时不绘制。borderWidth 为边框半宽。 */
	drawSector(center: Vec2, radius: number, startAngle: number, endAngle: number, fillColor?: Color, borderWidth?: number, borderColor?: Color): void;

	/** 绘制圆头端点的二次贝塞尔曲线，端点重合时自动闭合；radius 为线宽的一半。自适应细分以 0.25 个局部坐标单位和控制点包围盒对角线的 1% 中较小值为目标误差，最多 1024 段。 */
	drawQuadraticBezier(from: Vec2, control: Vec2, to: Vec2, radius: number, color?: Color): void;

	/** 绘制圆头端点的三次贝塞尔曲线，端点重合时自动闭合；radius 为线宽的一半。自适应细分以 0.25 个局部坐标单位和控制点包围盒对角线的 1% 中较小值为目标误差，最多 1024 段。 */
	drawCubicBezier(from: Vec2, control1: Vec2, control2: Vec2, to: Vec2, radius: number, color?: Color): void;

	/**
	 * 按边界顺序绘制简单凸多边形或凹多边形，支持两种方向；不支持自相交或孔洞。边框以轮廓为中心向两侧延伸。
	 * @param verts 多边形的顶点。
	 * @param fillColor 多边形的填充颜色（默认为白色）。
	 * @param borderWidth 边框宽度的一半，向轮廓两侧延伸（默认为0）。
	 * @param borderColor 边框的颜色（默认为白色）。
	 */
	drawPolygon(verts: Vec2[], fillColor?: Color, borderWidth?: number, borderColor?: Color): void;

	/**
	 * 把一组顶点绘制为多个三角形，每个顶点都有自己的颜色。
	 * @param verts 包含要绘制的顶点及其颜色的列表。
	 */
	drawVertices(verts: [Vec2, Color][]): void;

	/**
	 * 清除节点上所有之前绘制的形状。
	 */
	clear(): void;
}

export namespace DrawNode {
	export type Type = DrawNode;
}

/**
 * 用于创建DrawNode对象的类。
 */
interface DrawNodeClass {
	/**
	 * 创建新的DrawNode对象。
	 * @returns 新的DrawNode对象。
	 */
	(this: void): DrawNode;
}

const drawNodeClass: DrawNodeClass;
export {drawNodeClass as DrawNode};

/** 用于对齐子节点的布局节点。 */
class AlignNode extends Node {
	private constructor();

	/**
	 * 设置节点的布局样式。
	 *
	 * @param style 节点的布局样式。
	 *
	 * 可通过 CSS 样式字符串设置以下属性：
	 *
	 * ## 布局方向和对齐
	 * * direction：设置方向（ltr、rtl、inherit）。
	 * * align-items、align-self、align-content：设置不同项目对齐方式（flex-start、center、stretch、flex-end、auto）。
	 * * flex-direction：设定布局方向（column、row、column-reverse、row-reverse）。
	 * * justify-content：设定子项排列方式（flex-start、center、flex-end、space-between、space-around、space-evenly）。
	 *
	 * ## Flex 属性
	 * * flex：设定弹性容器的整体大小。
	 * * flex-grow：设定弹性增长值。
	 * * flex-shrink：设定弹性收缩值。
	 * * flex-wrap：设定是否换行（nowrap、wrap、wrap-reverse）。
	 * * flex-basis：设定弹性基础数值或百分比。
	 *
	 * ## 边缘和尺寸
	 * * margin：可以通过单一值或逗号分隔的多个数值、百分比或是auto来设定各个边。
	 * * margin-top、margin-right、margin-bottom、margin-left、margin-inline-start、margin-inline-end、margin-inline：设定各个边的数值、百分比或为auto。
	 * * padding：可以通过单一值或逗号分隔的多个数值或是百分比来设定各个边。
	 * * padding-top、padding-right、padding-bottom、padding-left：设定各个边的数值或百分比。
	 * * border：可以通过单一值或逗号分隔的多个数值来设定各个边。
	 * * width、height、min-width、min-height、max-width、max-height：设定尺寸数值或百分比属性。
	 *
	 * ## 定位
	 * * top、right、bottom、left、start、end、horizontal、vertical：设定定位属性数值或是百分比。
	 *
	 * ## 其他属性
	 * * position：设定定位类型（absolute、relative、static）。
	 * * overflow：设定溢出属性（visible、hidden、scroll）。
	 * * display：控制是否显示（flex、none、contents）。
	 * * box-sizing：设定盒模型类型（border-box、content-box）。
	 */
	css(style: string): void;

	/**
	 * 注册布局更新时的回调函数。
	 * @param callback 布局更新时的回调函数。
	 */
	onAlignLayout(callback: (this: void, width: number, height: number) => void): void;
}

interface AlignNodeClass {
	/**
	 * 创建一个新的 AlignNode 对象。
	 *
	 * @param isWindowRoot 是否为窗口根节点。窗口根节点会自动监听窗口大小变化事件自动更新布局。
	 * @returns 新创建的 AlignNode 对象。
	 */
	(this: void, isWindowRoot?: boolean): AlignNode;
}

export namespace AlignNode {
	export type Type = AlignNode;
}

const alignNodeClass: AlignNodeClass;
export {alignNodeClass as AlignNode};

/**
 * 用于播放 Effekseer 特效的类。
 */
class EffekNode extends Node {
	private constructor();

	/**
	 * 播放一个 Effekseer 特效。
	 *
	 * @param filename 要播放的特效文件的名称。
	 * @param pos 要播放特效的XY坐标位置。
	 * @param z 要播放特效的Z坐标位置。
	 * @returns 用于控制特效的句柄。
	 */
	play(filename: string, pos?: Vec2, z?: number): number;

	/**
	 * 停止一个 Effekseer 特效。
	 *
	 * @param handle 要停止的特效的句柄。
	 */
	stop(handle: number): void;

	/**
	 * 注册一个回调函数，当一个 Effekseer 特效结束时触发。
	 * @param callback 特效结束时的回调函数。
	 */
	onEffekEnd(callback: (this: void, handle: number) => void): void;
}

/**
 * 用于创建 EffekNode 对象的类。
 */
interface EffekNodeClass {
	/**
	 * 创建一个新的 EffekNode 对象。
	 *
	 * @returns 新创建的 EffekNode 对象。
	 */
	(this: void): EffekNode
}

export namespace EffekNode {
	export type Type = EffekNode;
}

const effekNodeClass: EffekNodeClass;
export {effekNodeClass as EffekNode};

/**
 * 用于在游戏场景树层次结构中渲染瓦片地图的类。
 */
class TileNode extends Node {
	private constructor();

	/**
	 * 渲染瓦片地图时是否应向深度缓冲区写入（默认为 false）。
	 */
	depthWrite: boolean;

	/**
	 * 瓦片地图的渲染混合函数。
	 */
	blendFunc: BlendFunc;

	/**
	 * 瓦片地图的着色器效果。
	 */
	effect: SpriteEffect;

	/**
	 * 瓦片地图的纹理过滤模式。
	 */
	filter: TextureFilter;

	/**
	 * 从瓦片地图中按名称获取图层数据。
	 * @param layerName 要获取的图层的名称。
	 * @returns 包含图层数据的字典对象。
	 */
	getLayer(layerName: string): Dictionary | undefined;
}

export namespace TileNode {
	export type Type = TileNode;
}

/**
 * 用于创建 `TileNode` 对象的类。
 */
interface TileNodeClass {
	/**
	 * 用于创建 TileNode 对象以渲染瓦片地图的方法。
	 * @param tmxFile 瓦片地图的 TMX 文件。必须使用 Tiled Map Editor (http://www.mapeditor.org) 创建，并采用 XML 格式。
	 * @returns TileNode 类的新实例。如果加载瓦片地图文件失败，则返回 undefined。
	 */
	(this: void, tmxFile: string): TileNode | undefined;

	/**
	 * 用于创建 TileNode 对象以渲染瓦片地图的方法，指定图层名称。
	 * @param tmxFile 瓦片地图的 TMX 文件。
	 * @param layerName TMX 文件中地图图层的名称。必须使用 Tiled Map Editor (http://www.mapeditor.org) 创建，并采用 XML 格式。
	 * @returns TileNode 类的新实例。如果加载瓦片地图文件失败，则返回 undefined。
	 */
	(this: void, tmxFile: string, layerName: string): TileNode | undefined;

	/**
	 * 用于创建 TileNode 对象以渲染瓦片地图的方法，指定多个图层名称。
	 * @param tmxFile 瓦片地图的 TMX 文件。
	 * @param layerNames TMX 文件中地图图层名称的数组。必须使用 Tiled Map Editor (http://www.mapeditor.org) 创建，并采用 XML 格式。
	 * @returns TileNode 类的新实例。如果加载瓦片地图文件失败，则返回 undefined。
	 */
	(this: void, tmxFile: string, layerNames: string[]): TileNode | undefined;
}

const tileNodeClass: TileNodeClass;
export {tileNodeClass as TileNode};

/**
 * 发送具有特定名称和参数的全局事件，传递给所有由`node.gslot()`函数注册的事件监听器。
 * @param eventName 要发出的事件的名称。
 * @param args 要传递给全局事件监听器的数据。
 */
export function emit(this: void, eventName: string, ...args: any[]): void;

export type Component = number | boolean | string | ContainerItem;

/**
 * 代表ECS游戏系统中的实体的类。
 */
class Entity extends Object {
	private constructor();

	/** 实体的索引。 */
	readonly index: number;

	/**
	 * 访问实体属性旧值的快捷语法变量。
	 * 旧值是指 Entity 的组件值上次更改之前的值。
	 * 不要对这个对象做引用，引用它会导致未定义的行为。
	 */
	readonly oldValues: Record<string, Component | undefined>;

	/**
	 * 用于销毁实体的函数。
	 */
	destroy(): void;

	/**
	 * 将实体的属性设置为特定值的函数。
	 * 此函数将触发 Observer 对象的监听事件。
	 * @param key 要设置的属性的名称。
	 * @param item 要设置的属性值。
	 */
	set(key: string, item: Component | undefined): void;

	/**
	 * 获取实体的属性值的函数。
	 * @param key 要检索值的属性的名称。
	 * @returns 指定属性的值。
	 */
	get(key: string): Component | undefined;

	/**
	 * 获取实体属性的前一个值。
	 * 为Entity的组件值上次更改之前的值。
	 * @param key 要检索前一个值的属性的名称。
	 * @returns 指定属性的前一个值。
	 */
	getOld(key: string): Component | undefined;

	/**
	 * 检索实体的属性值的便捷方法。
	 * @param key 要检索值的属性的名称。
	 * @returns 指定属性的值。
	 */
	[key: string]: Component | undefined;
}

export namespace Entity {
	export type Type = Entity;
}

/**
 * 用于在ECS游戏系统中创建和管理实体的类。
 */
interface EntityClass {
	/** 所有正在运行的实体的数量。 */
	readonly count: number;

	/**
	 * 用于清除所有实体对象的函数。
	 */
	clear(): void;

	/**
	 * 用于创建具有指定组件的新实体。
	 * 在新实体创建以后，可以从实体组和观察者中访问新创建的Entity对象。
	 * @param components 将组件名称（字符串）映射到组件值的数值字典。
	 * @example
	 * Entity({ a: 1, b: "abc", c: Node() });
	 */
	(this: void, components: Record<string, Component>): Entity;

	/**
	 * 用于创建具有指定组件的新实体。
	 * 在新实体创建以后，可以从实体组和观察者中访问新创建的Entity对象。
	 * @param components 将组件名称（字符串）映射到组件值的数值字典。
	 * @example
	 * Entity<Item>({ a: 1, b: "abc", c: Node() });
	 */
	<T>(this: void, components: T): Entity;
}

const entity: EntityClass;
export {entity as Entity};

/**
 * 代表游戏系统中监听实体变化的观察者的类。
 */
class Observer {
	private constructor();

	/**
	 * 监听目标的实体对象的特定组件变化。
	 * @param func 当实体发生变化时调用的函数。在函数内部返回true以停止监听。
	 * @returns 用于链式调用方法的同一个观察者。
	 */
	watch(func: (this: void, entity: Entity, ...components: any[]) => boolean): Observer;
}

/**
 * 观察者可以监听的实体事件类型。
 */
export const enum EntityEvent {
	/** 新实体的添加。 */
	Add = "Add",

	/** 现有实体的修改。 */
	Change = "Change",

	/** 实体的添加或修改。 */
	AddOrChange = "AddOrChange",

	/** 现有实体的移除。 */
	Remove = "Remove"
}

/**
* 用于创建Observer对象的类。
*/
interface ObserverClass {
	/**
	 * 创建具有指定组件过滤器和要监听的动作的新观察者。
	 * @param event 要监听的实体事件类型。
	 * @param components 用于过滤实体的组件的名称列表。
	 * @returns 新的观察者。
	 */
	(this: void, event: EntityEvent, components: string[]): Observer;
}

const observerClass: ObserverClass;
export {observerClass as Observer};

/**
 * 代表ECS游戏系统中的实体组的类。
 */
class Group extends Object {
	private constructor();

	/** 实体组中的实体数量。 */
	readonly count: number;

	/** 实体组中的第一个实体，如果没有实体，则为undefined。 */
	readonly first?: Entity;

	/**
	 * 对实体组中的每个实体调用函数。
	 * @param func 对每个实体调用的函数。在函数内部返回true以停止迭代。
	 * @returns 如果所有实体都被处理，返回False；如果迭代被中断，返回True。
	 */
	each(func: (this: void, entity: Entity) => boolean): boolean;

	/**
	 * 查找满足检查函数的实体组中的第一个实体。
	 * @param func 用于检查每个实体的函数。
	 * @returns 满足检查函数的第一个实体，如果没有实体满足，则返回undefined。
	 */
	find(func: (this: void, entity: Entity) => boolean): Entity | undefined;

	/**
	 * 监听实体组的实体变化，每当实体被添加或更改时，触发回调函数。
	 * @param func 当实体被添加或更改时调用的函数。在函数内部返回true以停止监听。
	 * @returns 用于链式调用方法的同一个实体组。
	 */
	watch(func: (this: void, entity: Entity, ...components: any[]) => boolean): Group;
}

export namespace Group {
	export type Type = Group;
}

/**
* 用于创建实体组对象的类。
*/
interface GroupClass {
	/**
	 * 创建包含指定组件名称的新实体组。
	 * @param components 要包含在实体组中的组件的名称列表。
	 * @returns 新的实体组。
	 */
	(this: void, components: string[]): Group;
}

const groupClass: GroupClass;
export {groupClass as Group};

/**
 * 表示2D纹理。
 * 继承自 `Object`。
 */
class Texture2D extends Object {
	update(rgba: string): boolean;
	private constructor();

	/** 纹理的宽度，以像素为单位。 */
	readonly width: number;

	/** 纹理的高度，以像素为单位。 */
	readonly height: number;
}

export namespace Texture2D {
	export type Type = Texture2D;
}

interface Texture2DClass {
	fromRgba(this: void, rgba: string, width: number, height: number): Texture2D.Type | undefined;
	/**
	 * 从指定的文件名创建新的纹理。
	 * @param filename 要加载的纹理文件的文件名。
	 * @returns 新的纹理。
	 */
	(this: void, filename: string): Texture2D | undefined;
}

const texture2DClass: Texture2DClass;
export {texture2DClass as Texture2D};

export const Cine3D: typeof import("Cine3D");

/** 为 View3D 提供场景后处理与动态分辨率。 */
export const PostProcess3D: typeof import("PostProcess3D");

/** 通过 bgfx 将绘制批次或动画场景渲染到可复用的纹理。 */
export namespace RenderBatch {
	export interface Type {
		/** 返回条目数（场景为总帧数）、纹理的像素宽度和高度。 */
		info(): LuaMultiReturn<[number, number, number]>;
		/** 分批创建 GPU 程序，每次最多处理 count 个，默认 8 个。返回 0 到 1 的进度。可选，首次提交会自动创建剩余程序。 */
		prepare(count?: number): number;
		/**
		 * 按从 0 开始的索引提交条目，返回复用的纹理和绘制调用次数。可选的 x、y 平移量由批次着色器解释，默认为 0。每个批次在每个逻辑帧内最多提交一次。
		 * 支持变换的批次可传入扁平数组，最多包含 16 个按列存储的 4×4 矩阵。带标记的参数由指定矩阵左乘，法线轨道使用左上角 3×3 部分。每次提交都需提供该帧使用的全部矩阵。
		 * 脚本驱动的批次需按资源规定的布局，将输入值打包为小端 float32 二进制字符串。
		 * DBATCH09 和 DBATCH10 的索引按所有片段连续计帧。每次提交都要提供各渲染通道的顺序值（0 禁用，1 到 64 按升序执行），以及资源指定的材质、顶点和关节输入。
		 * DBATCH10 按片段定义的槽位顺序传入局部变换，父级在子级之前。可见性槽位的值必须有限且大于 0 才显示节点。引擎按视锥剔除空间节点，在每个透明层内从远到近绘制。
		 * 可选的 DBATCH10 骨架记录会在组合父级变换前混合局部动作，随后在模型空间求解两段骨骼约束。
		 */
		submit(index: number, x?: number, y?: number, transforms?: number[], inputs?: string): LuaMultiReturn<[Texture2D.Type, number]>;
		/** 释放批次资源。 */
		close(): void;
	}
	/**
	 * 成功时返回批次，失败时返回 undefined 和错误信息。
	 * @param filename 可信批次文件的路径，例如 "Native/Sequence.batch"。
	 * @param shaderPrefix 程序包路径前缀，例如 "Native/Programs/"。Dora 根据当前后端追加 Metal.bin、Vulkan.bin、OpenGL.bin、OpenGLES.bin、Direct3D11.bin 或 Direct3D12.bin。
	 * @param vertices 按流顺序提供小端 float32 顶点段，每个流先放前缀再放后缀。DBATCH10 可在开头添加 VTX1 顶点流替换表，末尾按纹理顺序追加场景要求的线性 RGBA8 体纹理数据。加载时复制一次。
	 */
	export function load(this: void, filename: string, shaderPrefix: string, vertices?: string): LuaMultiReturn<[Type] | [undefined, string]>;
}

/**
 * 用于将纹理渲染为图元网格的类，每个图元都可以定位、着色，并可以操作其UV坐标。
 */
class Grid extends Node {
	private constructor();

	/** 网格中的列数。渲染时，水平方向上有 `gridX + 1` 个顶点。 */
	readonly gridX: number;

	/** 网格中的行数。渲染时，垂直方向上有 `gridY + 1` 个顶点。 */
	readonly gridY: number;

	/** 是否启用深度写入（默认为false）。 */
	depthWrite: boolean;

	/** 用于网格的纹理。 */
	texture: Texture2D;

	/** 用于网格的纹理内的矩形。 */
	textureRect: Rect;

	/** 用于网格的混合函数。 */
	blendFunc: BlendFunc;

	/** 应用于网格图元上的着色器特效。默认为 `SpriteEffect("builtin:vs_sprite", "builtin:fs_sprite")`。 */
	effect: SpriteEffect;

	/**
	 * 设置网格中顶点的位置。
	 * @param x 顶点在网格中的x坐标。
	 * @param y 顶点在网格中的y坐标。
	 * @param pos 顶点的新位置。
	 * @param z [可选] 顶点的新z坐标（默认为0）。
	 */
	setPos(x: number, y: number, pos: Vec2, z?: number): void;

	/**
	 * 获取网格中顶点的位置。
	 * @param x 顶点在网格中的x坐标。
	 * @param y 顶点在网格中的y坐标。
	 * @returns 顶点的当前位置。
	 */
	getPos(x: number, y: number): Vec2;

	/**
	 * 获取网格中顶点的颜色。
	 * @param x 顶点在网格中的x坐标。
	 * @param y 顶点在网格中的y坐标。
	 * @returns 顶点的当前颜色。
	 */
	getColor(x: number, y: number): Color;

	/**
	 * 设置网格中顶点的颜色。
	 * @param x 顶点在网格中的x坐标。
	 * @param y 顶点在网格中的y坐标。
	 * @param color 顶点的新颜色。
	 */
	setColor(x: number, y: number, color: Color): void;

	/**
	 * 移动网格中顶点的UV坐标。
	 * @param x 顶点在网格中的x坐标。
	 * @param y 顶点在网格中的y坐标。
	 * @param offset 移动UV坐标的偏移量。
	 */
	moveUV(x: number, y: number, offset: Vec2): void;
}

export namespace Grid {
	export type Type = Grid;
}

/**
* 用于创建Grid对象的类。
*/
interface GridClass {
	/**
	 * 使用指定的纹理矩形和网格大小创建新的Grid。
	 * @param width 网格的宽度。
	 * @param height 网格的高度。
	 * @param gridX 网格中的列数。
	 * @param gridY 网格中的行数。
	 * @returns 新的Grid实例。
	 */
	(this: void, width: number, height: number, gridX: number, gridY: number): Grid;

	/**
	 * 使用指定的纹理，纹理矩形和网格大小创建新的Grid。
	 * @param texture 用于网格的纹理。
	 * @param textureRect 用于网格的纹理内的矩形。
	 * @param gridX 网格中的列数。
	 * @param gridY 网格中的行数。
	 * @returns 新的Grid实例。
	 */
	(this: void, texture: Texture2D, textureRect: Rect, gridX: number, gridY: number): Grid;

	/**
	 * 使用指定的纹理和网格大小创建新的Grid。
	 * @param texture 用于网格的纹理。
	 * @param gridX 网格中的列数。
	 * @param gridY 网格中的行数。
	 * @returns 新的Grid实例。
	 */
	(this: void, texture: Texture2D, gridX: number, gridY: number): Grid;

	/**
	 * 使用指定的图片切片字符串和网格大小创建新的Grid。
	 * @param clipStr 用于网格的图片切片字符串。可以是 "Image/file.png" 或者 "Image/items.clip|itemA"。
	 * @param gridX 网格中的列数。
	 * @param gridY 网格中的行数。
	 * @returns 新的Grid实例。
	 */
	(this: void, clipStr: string, gridX: number, gridY: number): Grid;
}

const gridClass: GridClass;
export {gridClass as Grid};

/**
 * 定义了可以加载到缓存中的各种类型的资源的枚举。
 */
export const enum CacheResourceType {
	Bone = "Bone",
	Spine = "Spine",
	Texture = "Texture",
	SVG = "SVG",
	Clip = "Clip",
	Frame = "Frame",
	Model = "Model",
	Particle = "Particle",
	Shader = "Shader",
	Font = "Font",
	Sound = "Sound",
	TMX = "TMX",
}

/**
 * 定义了可以从缓存中安全卸载的各种类型的资源的枚举。
 */
export const enum CacheResourceTypeSafeUnload {
	Texture = "Texture",
	SVG = "SVG",
	Clip = "Clip",
	Frame = "Frame",
	Model = "Model",
	Particle = "Particle",
	Shader = "Shader",
	Font = "Font",
	Sound = "Sound",
	Spine = "Spine",
	TMX = "TMX",
}

/**
 * 用于管理各种游戏资源缓存的单例实例。
 * 启用 Model3D 支持的 Web Player 也提供此接口。
 */
class Cache {
	private constructor();

	/** Model3D 缓存的软内存预算（字节）。零表示不限制。 */
	model3DBudget: number;

	/** Model3D 缓存当前估算的驻留字节数。 */
	readonly model3DUsage: number;

	/** Model3D 缓存当前保留的模型定义数量。 */
	readonly model3DCount: number;

	/**
	 * 通过阻塞操作将文件加载到缓存中。
	 * @param filename 要加载的文件的名称。
	 * @returns 如果文件成功加载，则返回true，否则返回false。
	 */
	load(filename: string): boolean;

	/**
	 * 在协程中异步将一个或多个资源加载到缓存中。
	 * @param filename 要加载的资源路径或路径列表。
	 * @param progress 可选回调，接收已完成比例、原始资源路径和加载失败时用于显示的诊断文本。
	 * @returns 全部资源加载成功时返回 true，任一项失败则返回 false。
	 * @example
	 * thread(() => {
	 * 	const success = Cache.loadAsync("file.png");
	 * 	if (success) {
	 * 		print("游戏资源已加载到内存中");
	 * 	}
	 * });
	 */
	loadAsync(filename: string | string[], progress?: (this: void, progress: number, resourcePath: string, diagnostic?: string) => void): boolean;

	/** 获取 Model3D 或环境资源的加载状态。 */
	getLoadState(filename: string): "none" | "loading" | "ready" | "failed" | "cancelled";

	/** 获取最近一次模型加载的 version=1 JSON 快照，包含 modelPath、state 和 diagnostics。每项含 code、severity、stage、resourcePath、textureSlot、imageIndex、materialIndex、message；不适用的上下文字段为 null。 */
	getLoadDiagnostics(filename: string): string;

	/** 取消进行中的 Model3D 或环境资源加载。 */
	cancelLoad(filename: string): boolean;

	/**
	 * 更新缓存中已加载文件的内容。
	 * 如果文件名的项在缓存中不存在，将会添加新的文件内容到缓存中。
	 * @param filename 要更新的文件的名称。
	 * @param content 文件的新内容。
	 */
	update(filename: string, content: string): void;

	/**
	 * 更新缓存中已加载的特定文件名的纹理对象。
	 * 如果文件名的纹理对象在缓存中不存在，它将被添加到缓存中。
	 * @param filename 要更新的纹理的名称。
	 * @param texture 文件的新纹理对象。
	 */
	update(filename: string, texture: Texture2D): void;

	/**
	 * 从缓存中卸载资源。
	 * @param type 要卸载的资源类型。
	 * @returns 如果资源成功卸载，则返回true，否则返回false。
	 */
	unload(type: CacheResourceTypeSafeUnload): boolean;

	/**
	 * 从缓存中卸载资源。
	 * @param filename 要卸载的文件的名称。
	 * @returns 如果资源成功卸载，则返回true，否则返回false。
	 */
	unload(filename: string): boolean;

	/**
	 * 从缓存中卸载所有资源。
	 */
	unload(): void;

	/**
	 * 从缓存中移除特定类型的所有未使用的资源（未被引用）。
	 * @param type 要移除的资源类型。
	 */
	removeUnused(type: CacheResourceType): void;

	/**
	 * 从缓存中移除所有未使用的资源（未被引用）。
	 */
	removeUnused(): void;
}

const cache: Cache;
export {cache as Cache};

/** 用于添加到物理体的形状定义类。 */
class FixtureDef extends Object {
	private constructor();
}

export namespace FixtureDef {
	export type Type = FixtureDef;
}

/**
 * 用于表示游戏世界中的物理感应器的类。
 */
class Sensor extends Object {
	private constructor();

	/**
	 * 感应器当前是否启用。
	 */
	enabled: boolean;

	/**
	 * 感应器的标签。
	 */
	readonly tag: number;

	/**
	 * 拥有感应器的物理体对象。
	 */
	readonly owner: Body;

	/**
	 * 感应器当前是否正在感知游戏世界中的其他物理体对象。
	 */
	readonly sensed: boolean;

	/**
	 * 当前被感应器感知的物理体对象的数组。
	 */
	readonly sensedBodies: Array;

	/**
	 * 确定感应器是否当前正在感知指定的物理体对象。
	 * @param body 要检查是否被感知的物理体对象。
	 * @returns 如果物理体对象被感应器感知，则返回true，否则返回false。
	 */
	contains(body: Body): boolean;
}

export namespace Sensor {
	export type Type = Sensor;
}

export const enum BodyMoveType {
	/** 不会移动的物理体。 */
	Static = "Static",

	/** 可以移动并受力影响的物理体。 */
	Dynamic = "Dynamic",

	/** 可以移动但不受力影响的物理体。 */
	Kinematic = "Kinematic",
}

/**
 * 名为 "BodyDef" 的类，用于描述物理体的属性。
 * 继承自 `Object`。
 */
class BodyDef extends Object {
	private constructor();

	/**
	 * 物理体的不同移动类型的枚举。
	 */
	type: BodyMoveType;

	/** 物理体的位置。 */
	position: Vec2;

	/** 物理体的角度。 */
	angle: number;

	/** 物理体的图形显示组件。 */
	face: string;

	/** 显示组件在物理体上的位置。 */
	facePos: Vec2;

	/** 物理体的线性阻尼。 */
	linearDamping: number;

	/** 物理体的角阻尼。 */
	angularDamping: number;

	/**
	 * 在物理体上持续施加的线性加速度。
	 * 可以用来模拟重力、推力或是风力。
	 * @example
	 * bodyDef.linearAcceleration = Vec2(0, -9.8);
	 */
	linearAcceleration: Vec2;

	/** 物理体的旋转是否固定。 */
	fixedRotation: boolean;

	/**
	 * 物理体是否为子弹。设置为true以进行额外的子弹移动检查。
	 */
	bullet: boolean;

	/**
	 * 将多边形形状定义附加到物理体上。
	 * @param center 多边形的中心点。
	 * @param width 多边形的宽度。
	 * @param height 多边形的高度。
	 * @param angle 多边形的角度（默认为0.0）（可选）。
	 * @param density 多边形的密度（默认为0.0）（可选）。
	 * @param friction 多边形的摩擦系数（默认为0.4，应为0.0到1.0）（可选）。
	 * @param restitution 多边形的弹性系数（默认为0.0，应为0.0到1.0）（可选）。
	 */
	attachPolygon(center: Vec2, width: number, height: number, angle?: number, density?: number, friction?: number, restitution?: number): void;

	/**
	 * 仅使用宽度和高度将多边形形状定义附加到物理体上。
	 * @param width 多边形的宽度。
	 * @param height 多边形的高度。
	 * @param density 多边形的密度（默认为0.0）（可选）。
	 * @param friction 多边形的摩擦系数（默认为0.4，应为0.0到1.0）（可选）。
	 * @param restitution 多边形的弹性系数（默认为0.0，应为0.0到1.0）（可选）。
	 */
	attachPolygon(width: number, height: number, density?: number, friction?: number, restitution?: number): void;

	/**
	 * 使用顶点将多边形形状定义附加到物理体上。
	 * @param vertices 多边形的顶点。
	 * @param density 多边形的密度（默认为0.0）（可选）。
	 * @param friction 多边形的摩擦系数（默认为0.4，应为0.0到1.0）（可选）。
	 * @param restitution 多边形的弹性系数（默认为0.0，应为0.0到1.0）（可选）。
	 */
	attachPolygon(vertices: Vec2[], density?: number, friction?: number, restitution?: number): void;

	/**
	 * 将由多个凸形状组成的凹形状定义附加到物理体上。
	 * @param vertices 表示组成凹形状的每个凸形状的Vec2数组。连续重复的顶点会把数组分割为多个凸形状。
	 * @param density 形状的密度（默认为0.0）（可选）。
	 * @param friction 形状的摩擦系数（默认为0.4，应为0.0到1.0）（可选）。
	 * @param restitution 形状的弹性系数（默认为0.0，应为0.0到1.0）（可选）。
	 */
	attachMulti(vertices: Vec2[], density?: number, friction?: number, restitution?: number): void;

	/**
	 * 将圆盘形状定义附加到物理体上。
	 * @param center 圆盘的中心点。
	 * @param radius 圆盘的半径。
	 * @param density 圆盘的密度（默认为0.0）（可选）。
	 * @param friction 圆盘的摩擦系数（默认为0.4，应为0.0到1.0）（可选）。
	 * @param restitution 圆盘的弹性系数（默认为0.0，应为0.0到1.0）（可选）。
	 */
	attachDisk(center: Vec2, radius: number, density?: number, friction?: number, restitution?: number): void;

	/**
	 * 仅使用半径将圆盘形状附加到物理体上。
	 * @param radius 圆盘的半径。
	 * @param density 圆盘的密度（默认为0.0）（可选）。
	 * @param friction 圆盘的摩擦系数（默认为0.4）（可选）。
	 * @param restitution 圆盘的弹性系数（默认为0.0）（可选）。
	 */
	attachDisk(radius: number, density?: number, friction?: number, restitution?: number): void;

	/**
	 * 将链形状定义附加到物理体上。链形状是自由形式的线段序列，具有双面碰撞的特性。
	 * @param vertices 链的顶点。
	 * @param friction 链的摩擦系数（默认为0.4）（可选）。
	 * @param restitution 链的弹性系数（默认为0.0）（可选）。
	 */
	attachChain(vertices: Vec2[], friction?: number, restitution?: number): void;

	/**
	 * 将多边形感应器形状定义附加到物理体上。
	 * @param tag 感应器的整数标签。
	 * @param width 多边形的宽度。
	 * @param height 多边形的高度。
	 * @param angle 多边形的角度（默认为0.0）（可选）。
	 */
	attachPolygonSensor(tag: number, width: number, height: number, angle?: number): void;

	/**
	 * 将多边形感应器形状定义附加到物理体上。
	 * @param tag 感应器的整数标签。
	 * @param center 多边形的中心点。
	 * @param width 多边形的宽度。
	 * @param height 多边形的高度。
	 * @param angle 多边形的角度（默认为0.0）（可选）。
	 */
	attachPolygonSensor(tag: number, center: Vec2, width: number, height: number, angle?: number): void;

	/**
	 * 使用顶点将多边形感应器形状定义附加到物理体上。
	 * @param tag 感应器的整数标签。
	 * @param vertices 包含多边形顶点的表。
	 */
	attachPolygonSensor(tag: number, vertices: Vec2[]): void;

	/**
	 * 将圆盘感应器形状定义附加到物理体上。
	 * @param tag 感应器的整数标签。
	 * @param center 圆盘的中心。
	 * @param radius 圆盘的半径。
	 */
	attachDiskSensor(tag: number, center: Vec2, radius: number): void;

	/**
	 * 仅使用半径将圆盘感应器形状附加到物理体上。
	 * @param tag 感应器的整数标签。
	 * @param radius 圆盘的半径。
	 */
	attachDiskSensor(tag: number, radius: number): void;
}

export namespace BodyDef {
	export type Type = BodyDef;
}

/**
 * 用于创建BodyDef和FixtureDef的类。
 */
interface BodyDefClass {
	/**
	 * 使用指定的尺寸创建多边形定义。
	 * @param width 多边形的宽度。
	 * @param height 多边形的高度。
	 * @param density 多边形的密度（默认为0.0）（可选）。
	 * @param friction 多边形的摩擦系数（默认为0.4，应为0.0到1.0）（可选）。
	 * @param restitution 多边形的弹性系数（默认为0.0，应为0.0到1.0）（可选）。
	 * @returns 为创建的多边形创建的FixtureDef对象。
	 */
	polygon(width: number, height: number, density?: number, friction?: number, restitution?: number): FixtureDef;

	/**
	 * 使用指定的尺寸和中心位置创建多边形定义。
	 * @param center 多边形的中心位置。
	 * @param width 多边形的宽度。
	 * @param height 多边形的高度。
	 * @param angle 多边形的角度，以弧度为单位（默认为0.0）（可选）。
	 * @param density 多边形的密度（默认为0.0）（可选）。
	 * @param friction 多边形的摩擦系数（默认为0.4，应为0.0到1.0）（可选）。
	 * @param restitution 多边形的弹性系数（默认为0.0，应为0.0到1.0）（可选）。
	 * @returns 为创建的多边形创建的FixtureDef对象。
	 */
	polygon(center: Vec2, width: number, height: number, angle?: number, density?: number, friction?: number, restitution?: number): FixtureDef;

	/**
	 * 使用指定的顶点创建多边形定义。
	 * @param vertices 多边形的顶点。
	 * @param density 多边形的密度（默认为0.0）（可选）。
	 * @param friction 多边形的摩擦系数（默认为0.4，应为0.0到1.0）（可选）。
	 * @param restitution 多边形的弹性系数（默认为0.0，应为0.0到1.0）（可选）。
	 * @returns 为创建的多边形创建的FixtureDef对象。
	 */
	polygon(vertices: Vec2[], density?: number, friction?: number, restitution?: number): FixtureDef;

	/**
	 * 创建由多个凸形状组成的凹形状定义。
	 * @param vertices 表示组成凹形状的每个凸形状的Vec2数组。连续重复的顶点会把数组分割为多个凸形状。
	 * @param density 形状的密度（可选，默认0.0）。
	 * @param friction 形状的摩擦系数（可选，默认0.4，应为0.0到1.0）。
	 * @param restitution 形状的弹性系数（可选，默认0.0，应为0.0到1.0）。
	 * @returns 多边形定义对象。
	 */
	multi(vertices: Vec2[], density?: number, friction?: number, restitution?: number): FixtureDef;

	/**
	 * 创建圆盘形状的定义。
	 * @param center 圆的中心，为Vec2。
	 * @param radius 圆的半径。
	 * @param density 圆的密度（可选，默认0.0）。
	 * @param friction 圆的摩擦系数（可选，默认0.4，应为0.0到1.0）。
	 * @param restitution 圆的弹性系数（可选，默认0.0，应为0.0到1.0）。
	 * @returns 圆盘形状定义对象。
	 */
	disk(center: Vec2, radius: number, density?: number, friction?: number, restitution?: number): FixtureDef;

	/**
	 * 创建以原点为中心的圆盘形状的定义。
	 * @param radius 圆的半径。
	 * @param density 圆的密度（可选，默认0.0）。
	 * @param friction 圆的摩擦系数（可选，默认0.4，应为0.0到1.0）。
	 * @param restitution 圆的弹性系数（可选，默认0.0，应为0.0到1.0）。
	 * @returns 圆盘形状定义对象。
	 */
	disk(radius: number, density?: number, friction?: number, restitution?: number): FixtureDef;

	/**
	 * 创建链形状的定义。这个形状是自由形式的线段序列，具有双面碰撞。
	 * @param vertices 链的顶点，为Vec2数组。
	 * @param friction 链的摩擦系数（可选，默认0.4，应为0.0到1.0）。
	 * @param restitution 链的弹性系数（可选，默认0.0，应为0.0到1.0）。
	 * @returns 链形状的定义对象。
	 */
	chain(vertices: Vec2[], friction?: number, restitution?: number): FixtureDef;

	/**
	 * 创建新的BodyDef类的实例。
	 * @returns 新的BodyDef对象。
	 */
	(this: void): BodyDef;
}

const bodyDefClass: BodyDefClass;
export {bodyDefClass as BodyDef};

/**
 * 在游戏中代表物理世界中的物理体的类。
 */
class Body extends Node {
	protected constructor();

	/**
	 * 该物理体所属的物理世界。
	 */
	readonly world: PhysicsWorld;

	/**
	 * 物理体的定义。
	 */
	readonly bodyDef: BodyDef;

	/**
	 * 物理体的质量。
	 */
	readonly mass: number;

	/**
	 * 物理体是否被用作感应器。
	 */
	readonly sensor: boolean;

	/**
	 * 物理体的x轴速度。
	 */
	velocityX: number;

	/**
	 * 物理体的y轴速度。
	 */
	velocityY: number;

	/**
	 * 物理体的速度，作为`Vec2`。
	 */
	velocity: Vec2;

	/**
	 * 物理体的角速度。
	 */
	angularRate: number;

	/**
	 * 物理体所属的碰撞组。
	 */
	group: number;

	/**
	 * 物理体的线性阻尼。
	 */
	linearDamping: number;

	/**
	 * 物理体的角阻尼。
	 */
	angularDamping: number;

	/**
	 * 物理体的所有者的引用。
	 */
	owner?: Object;

	/**
	 * 物理体是否正在接收碰撞事件。默认为 false。
	 */
	receivingContact: boolean;

	/**
	 * 在指定位置对物理体施加线性冲量。
	 * @param impulse 要施加的线性冲量。
	 * @param pos 施加冲量的位置。
	 */
	applyLinearImpulse(impulse: Vec2, pos: Vec2): void;

	/**
	 * 对物理体施加角冲量。
	 * @param impulse 要施加的角冲量。
	 */
	applyAngularImpulse(impulse: number): void;

	/**
	 * 从物理体中移除指定标签的感应器。
	 * @param tag 要移除的感应器的标签。
	 * @returns 是否找到并移除了指定标签的感应器。
	 */
	removeSensorByTag(tag: number): boolean;

	/**
	 * 将形状附加到物理体上。
	 * @param fixtureDef 要附加的形状的定义。
	 */
	attach(fixtureDef: FixtureDef): void;

	/**
	 * 返回具有特定标签的感应器。
	 * @param tag 要获取的感应器的标签。
	 * @returns 具有特定标签的感应器。
	 */
	getSensorByTag(tag: number): Sensor;

	/**
	 * 从物理体的感应器列表中移除特定的感应器。
	 * @param sensor 要移除的感应器。
	 * @returns 如果感应器成功被移除，则返回true，否则返回false。
	 */
	removeSensor(sensor: Sensor): boolean;

	/**
	 * 将具有特定标签和形状定义的新感应器附加到物理体上。
	 * @param tag 要附加的感应器的标签。
	 * @param fixtureDef 感应器的形状定义。
	 * @returns 新附加的感应器。
	 */
	attachSensor(tag: number, fixtureDef: FixtureDef): Sensor;

	/**
	 * 注册一个函数，该函数在物理体与其他物理体发生碰撞时被调用。
	 * 当注册的函数返回false时，物理体将不会触发本次的碰撞事件。
	 * @param filter 碰撞过滤器函数。
	 */
	onContactFilter(filter: (this: void, body: Body) => boolean): void;

	/**
	 * 注册一个函数，当物理体进入感应器时调用。
	 * @param callback 当物理体进入感应器时调用的回调函数。
	 */
	onBodyEnter(callback: (this: void, other: Body, sensorTag: number) => void): void;

	/**
	 * 注册一个函数，当物理体离开感应器时调用。
	 * @param callback 当物理体离开感应器时调用的回调函数。
	 */
	onBodyLeave(callback: (this: void, other: Body, sensorTag: number) => void): void;

	/**
	 * 注册一个函数，当物理体开始与另一个物体碰撞时调用。
	 * 这个函数会将`receivingContact`属性设置为true。
	 * @param callback 当物理体开始与另一个物体碰撞时调用的回调函数。
	 */
	onContactStart(callback: (this: void, other: Body, point: Vec2, normal: Vec2, enabled: boolean) => void): void;

	/**
	 * 注册一个函数，当物理体停止与另一个物体碰撞时调用。
	 * 这个函数会将`receivingContact`属性设置为true。
	 * @param callback 当物理体停止与另一个物体碰撞时调用的回调函数。
	 */
	onContactEnd(callback: (this: void, other: Body, point: Vec2, normal: Vec2) => void): void;
}

export {Body as BodyType};
export namespace Body {
	export type Type = Body;
}

/**
 * 用于创建Body对象的类。
 */
interface BodyClass {
	/**
	 * 创建新的`Body`实例。
	 * @param def 要创建的物理体的定义。
	 * @param world 物理体所属的物理世界。
	 * @param pos [可选] 物理体的初始位置。默认为零向量。
	 * @param rot [可选] 物理体的初始旋转角度，以度为单位。默认为0。
	 * @returns 新创建的`Body`实例。
	 */
	(
		this: void,
		def: BodyDef,
		world: PhysicsWorld,
		pos?: Vec2, // Vec2.zero
		rot?: number // 0
	): Body;
}

const bodyClass: BodyClass;
export {bodyClass as Body};

/**
 * 在游戏中代表物理世界的类。
 */
class PhysicsWorld extends Node {
	protected constructor();

	/**
	 * 是否应为物理世界显示调试图形。
	 */
	showDebug: boolean;

	/**
	 * 查询与指定矩形相交的物理世界中的所有物体。
	 *
	 * @param rect 要查询物体的矩形。
	 * @param handler 函数，对在查询中找到的每个物体调用。
	 * @returns 查询是否被中断，true表示中断，否则为false。
	 */
	query(rect: Rect, handler: (this: void, body: Body) => boolean): boolean;

	/**
	 * 通过物理世界投射一条射线，并找到与射线相交的第一个物体。
	 *
	 * @param start 射线的起点。
	 * @param stop 射线的终点。
	 * @param closest 是否在找到与射线相交的最近的物体时停止射线投射。将closest设置为true可以更快地进行射线投射搜索。
	 * @param handler 函数，对在射线投射中找到的每个物体调用。
	 * @returns 射线投射是否被中断，true表示中断，否则为false。
	 */
	raycast(start: Vec2, stop: Vec2, closest: boolean, handler: (this: void, body: Body, point: Vec2, normal: Vec2) => boolean): boolean;

	/**
	 * 设置在物理世界中执行的速度和位置迭代的次数。
	 *
	 * @param velocityIter 要执行的速度迭代次数。
	 * @param positionIter 要执行的位置迭代次数。
	 */
	setIterations(velocityIter: number, positionIter: number): void;

	/**
	 * 设置两个物理组是否应该相互接触。
	 *
	 * @param groupA 第一个物理组。
	 * @param groupB 第二个物理组。
	 * @param contact 两个组是否应该相互接触。
	 */
	setShouldContact(groupA: number, groupB: number, contact: boolean): void;

	/**
	 * 获取两个物理组是否应该相互接触。
	 *
	 * @param groupA 第一个物理组。
	 * @param groupB 第二个物理组。
	 * @returns 两个组是否应该相互接触。
	 */
	getShouldContact(groupA: number, groupB: number): boolean;
}

export {PhysicsWorld as PhysicsWorldType};
export namespace PhysicsWorld {
	export type Type = PhysicsWorld;
}

/**
 * 用于创建PhysicsWorld对象的类。
 */
interface PhysicsWorldClass {
	/**
	 * 用于将物理引擎的米值转换为像素值的因子。
	 * 默认值100.0是一个好的值，因为物理引擎可以很好地模拟0.1到10米的真实物体。
	 * 使用值100.0，我们可以模拟10到1000像素的游戏对象，这适合大多数游戏。
	 * 你可以在创建任何物理体之前更改此值。
	 */
	scaleFactor: number;

	/**
	 * 创建新的"PhysicsWorld"对象。
	 * @returns 新的"PhysicsWorld"对象。
	 */
	(this: void): PhysicsWorld;
}

const physicsWorldClass: PhysicsWorldClass;
export {physicsWorldClass as PhysicsWorld};

/**
 * 可用于将物理体连接在一起的类。
 */
class Joint extends Object {
	protected constructor();

	/**
	 * 关节所属的物理世界。
	 */
	readonly world: PhysicsWorld;

	/**
	 * 销毁关节并将其从物理模拟中移除。
	 */
	destroy(): void;
}

export namespace Joint {
	export type Type = Joint;
}

/**
 * 用于对物理体施加旋转或线性力的连接关节。
 */
class MotorJoint extends Joint {
	private constructor();

	/**
	 * 是否启用电机关节。
	 */
	enabled: boolean;

	/**
	 * 施加在电机关节上的力。
	 */
	force: number;

	/**
	 * 电机关节的速度。
	 */
	speed: number;
}

export namespace MotorJoint {
	export type Type = MotorJoint;
}

/**
 * 允许物理体移动到特定位置的关节类型。
 */
class MoveJoint extends Joint {
	private constructor();

	/**
	 * 移动关节在游戏世界中的当前位置。
	 */
	position: Vec2;
}

export namespace MoveJoint {
	export type Type = MoveJoint;
}

/**
 * 定义创建关节的属性的类。
 */
class JointDef extends Object {
	private constructor();

	/** 关节的中心点，以本地坐标表示。 */
	center: Vec2;

	/** 关节的位置，以世界坐标表示。 */
	position: Vec2;

	/** 关节的角度，以度为单位。 */
	angle: number;
}

/**
 * 用于创建物理关节定义对象的接口。
 */
interface JointDefClass {
	/**
	 * 创建距离关节定义。
	 * @param canCollide 连接的物体是否应该相互碰撞。
	 * @param bodyA 连接到关节的第一个物体的名称。
	 * @param bodyB 连接到关节的第二个物体的名称。
	 * @param anchorA 关节在第一个物体上的位置。
	 * @param anchorB 关节在第二个物体上的位置。
	 * @param frequency 关节的频率，以赫兹为单位（默认为0.0）。
	 * @param damping 关节的阻尼比（默认为0.0）。
	 * @returns 新的关节定义。
	 */
	distance(
		canCollide: boolean,
		bodyA: string,
		bodyB: string,
		anchorA: Vec2,
		anchorB: Vec2,
		frequency?: number,
		damping?: number
	): JointDef;

	/**
	 * 创建摩擦关节定义。
	 * @param canCollide 连接的物体是否应该相互碰撞。
	 * @param bodyA 连接到关节的第一个物体的名称。
	 * @param bodyB 连接到关节的第二个物体的名称。
	 * @param worldPos 关节在游戏世界中的位置。
	 * @param maxForce 可以施加到关节上的最大力。
	 * @param maxTorque 可以施加到关节上的最大扭矩。
	 * @returns 新的摩擦关节定义。
	 */
	friction(
		canCollide: boolean,
		bodyA: string,
		bodyB: string,
		worldPos: Vec2,
		maxForce: number,
		maxTorque: number
	): JointDef;

	/**
	 * 创建齿轮关节定义。
	 * @param canCollide 是否允许连接的物体相互碰撞。
	 * @param jointA 要连接到齿轮关节的第一个关节的名称。
	 * @param jointB 要连接到齿轮关节的第二个关节的名称。
	 * @param ratio 齿轮比率（默认为1.0）。
	 * @returns 齿轮关节定义。
	 */
	gear(
		canCollide: boolean,
		jointA: string,
		jointB: string,
		ratio?: number
	): JointDef;

	/**
	 * 创建新的弹簧关节定义。
	 * @param canCollide 连接的物体是否应该相互碰撞。
	 * @param bodyA 连接到关节的第一个物体的名称。
	 * @param bodyB 连接到关节的第二个物体的名称。
	 * @param linearOffset 在物理体A的坐标系中，物理体B减去物理体A的位置。
	 * @param angularOffset 物理体B的角度减去物理体A的角度，单位为度。
	 * @param maxForce 关节可以施加的最大力。
	 * @param maxTorque 关节可以施加的最大扭矩。
	 * @param correctionFactor 可选的校正因子，默认为1.0。
	 * @returns 创建的关节定义。
	 */
	spring(
		canCollide: boolean,
		bodyA: string,
		bodyB: string,
		linearOffset: Vec2,
		angularOffset: number,
		maxForce: number,
		maxTorque: number,
		correctionFactor?: number
	): JointDef;

	/**
	 * 创建新的平移关节定义。
	 * @param canCollide 连接的物体是否应该相互碰撞。
	 * @param bodyA 连接到关节的第一个物体的名称。
	 * @param bodyB 连接到关节的第二个物体的名称。
	 * @param worldPos 关节的世界位置。
	 * @param axisAngle 关节的轴角度，单位为度。
	 * @param lowerTranslation 可选的较小平移限制，默认为0.0。
	 * @param upperTranslation 可选的较大平移限制，默认为0.0。
	 * @param maxMotorForce 可选的最大电机力，默认为0.0。
	 * @param motorSpeed 可选的电机速度，默认为0.0。
	 * @returns 创建的平移关节定义。
	 */
	prismatic(
		canCollide: boolean,
		bodyA: string,
		bodyB: string,
		worldPos: Vec2,
		axisAngle: number,
		lowerTranslation?: number,
		upperTranslation?: number,
		maxMotorForce?: number,
		motorSpeed?: number
	): JointDef;

	/**
	 * 创建滑轮关节定义。
	 * @param canCollide 连接的物体是否应该相互碰撞。
	 * @param bodyA 要连接的第一个物理体的名称。
	 * @param bodyB 要连接的第二个物理体的名称。
	 * @param anchorA 第一个物体上的锚点位置。
	 * @param anchorB 第二个物体上的锚点位置。
	 * @param groundAnchorA 第一个物体上的地面锚点位置，以世界坐标表示。
	 * @param groundAnchorB 第二个物体上的地面锚点位置，以世界坐标表示。
	 * @param ratio 可选的滑轮比率（默认为1.0）。
	 * @returns 滑轮关节定义。
	 */
	pulley(
		canCollide: boolean,
		bodyA: string,
		bodyB: string,
		anchorA: Vec2,
		anchorB: Vec2,
		groundAnchorA: Vec2,
		groundAnchorB: Vec2,
		ratio?: number
	): JointDef;

	/**
	 * 创建旋转关节定义。
	 * @param canCollide 是否允许连接的物体相互碰撞。
	 * @param bodyA 第一个要连接的物体的名称。
	 * @param bodyB 第二个要连接的物体的名称。
	 * @param worldPos 关节将被创建的世界坐标位置。
	 * @param lowerAngle 可选，较小的角度限制，单位为度（默认为0.0）。
	 * @param upperAngle 可选，较大的角度限制，单位为度（默认为0.0）。
	 * @param maxMotorTorque 可选，可以施加到关节上以达到目标速度的最大扭矩（默认为0.0）。
	 * @param motorSpeed 可选，关节电机的目标速度，单位为度/秒（默认为0.0）。
	 * @returns 旋转关节定义。
	 */
	revolute(
		canCollide: boolean,
		bodyA: string,
		bodyB: string,
		worldPos: Vec2,
		lowerAngle?: number,
		upperAngle?: number,
		maxMotorTorque?: number,
		motorSpeed?: number
	): JointDef;

	/**
	 * 创建绳子关节定义。
	 * @param canCollide 是否允许连接的物体相互碰撞。
	 * @param bodyA 第一个要连接的物体的名称。
	 * @param bodyB 第二个要连接的物体的名称。
	 * @param anchorA 第一个物体上锚点的位置。
	 * @param anchorB 第二个物体上锚点的位置。
	 * @param maxLength 可选，锚点之间的最大距离（默认为0.0）。
	 * @returns 绳子关节定义。
	 */
	rope(
		canCollide: boolean,
		bodyA: string,
		bodyB: string,
		anchorA: Vec2,
		anchorB: Vec2,
		maxLength: number
	): JointDef;

	/**
	 * 创建焊接关节定义。
	 * @param canCollide 连接的物体是否可以相互碰撞。
	 * @param bodyA 要连接的第一个物体的名称。
	 * @param bodyB 要连接的第二个物体的名称。
	 * @param worldPos 在世界中连接物体的位置。
	 * @param frequency 可选，关节的频率，默认为0.0。
	 * @param damping 可选，关节的阻尼率，默认为0.0。
	 * @returns 新创建的焊接关节定义。
	 */
	weld(
		canCollide: boolean,
		bodyA: string,
		bodyB: string,
		worldPos: Vec2,
		frequency?: number,
		damping?: number
	): JointDef;

	/**
	 * 创建轮子关节定义。
	 * @param canCollide 是否允许连接的物体相互碰撞。
	 * @param bodyA 第一个要连接的物体的名称。
	 * @param bodyB 第二个要连接的物体的名称。
	 * @param worldPos 连接物体的世界坐标位置。
	 * @param axisAngle 关节轴的角度，单位为度。
	 * @param maxMotorTorque 可选，关节马达可以施加的最大扭矩，默认为0.0。
	 * @param motorSpeed 可选，关节马达的目标速度，单位为度/秒，默认为0.0。
	 * @param frequency 可选，关节的频率，默认为2.0。
	 * @param damping 可选，关节的阻尼率，默认为0.7。
	 * @returns 新创建的轮子关节定义。
	 */
	wheel(
		canCollide: boolean,
		bodyA: string,
		bodyB: string,
		worldPos: Vec2,
		axisAngle: number,
		maxMotorTorque?: number,
		motorSpeed?: number,
		frequency?: number,
		damping?: number
	): JointDef;
}

const jointDefClass: JointDefClass;
export {jointDefClass as JointDef};

/**
 * 用于创建可以将物体连接在一起的多种关节的工厂类。
 */
interface JointClass {
	/**
	 * 创建两个物理体之间的距离关节。
	 * @param canCollide 是否连接到关节的物理体会彼此碰撞。
	 * @param bodyA 要连接到关节的第一个物理体。
	 * @param bodyB 要连接到关节的第二个物理体。
	 * @param anchorA 关节在第一个物理体上的位置。
	 * @param anchorB 关节在第二个物理体上的位置。
	 * @param frequency 关节的频率，单位为赫兹（默认值为 0.0）。
	 * @param damping 关节的阻尼系数（默认值为 0.0）。
	 * @return 新的距离关节。
	 */
	distance(
		canCollide: boolean,
		bodyA: Body,
		bodyB: Body,
		anchorA: Vec2,
		anchorB: Vec2,
		frequency?: number, // Default: 0.0
		damping?: number // Default: 0.0
	): Joint;

	/**
	 * 创建两个物理体之间的摩擦关节。
	 * @param canCollide 是否连接到关节的物理体会彼此碰撞。
	 * @param bodyA 要连接到关节的第一个物理体。
	 * @param bodyB 要连接到关节的第二个物理体。
	 * @param worldPos 关节在物理世界中的位置。
	 * @param maxForce 可以施加到关节的最大力量。
	 * @param maxTorque 可以施加到关节的最大扭矩。
	 * @return 新的摩擦关节。
	 */
	friction(
		canCollide: boolean,
		bodyA: Body,
		bodyB: Body,
		worldPos: Vec2,
		maxForce: number,
		maxTorque: number
	): Joint;

	/**
	 * 在两个其他关节之间创建齿轮关节。
	 * @param canCollide 连接到关节的物理体是否可以彼此碰撞。
	 * @param jointA 要连接到齿轮关节的第一个关节。
	 * @param jointB 要连接到齿轮关节的第二个关节。
	 * @param ratio 齿轮传动比率（默认值为 1.0）。
	 * @return 新的齿轮关节。
	 */
	gear(
		canCollide: boolean,
		jointA: Joint,
		jointB: Joint,
		ratio?: number // Default: 1.0
	): Joint;

	/**
	 * 创建两个指定物理体之间的新弹簧关节。
	 * @param canCollide 指定连接的两个物理体是否应该相互碰撞。
	 * @param bodyA 连接到关节的第一个物理体。
	 * @param bodyB 连接到关节的第二个物理体。
	 * @param linearOffset 在物理体A坐标系下，物理体B的位置减去物理体A的位置。
	 * @param angularOffset 物理体B的角度减去物理体A的角度，单位为度。
	 * @param maxForce 关节能够施加的最大力。
	 * @param maxTorque 关节能够施加的最大扭矩。
	 * @param correctionFactor 可选的纠正系数，默认为1.0。
	 * @return 创建的关节。
	 */
	spring(
		canCollide: boolean,
		bodyA: Body,
		bodyB: Body,
		linearOffset: Vec2,
		angularOffset: number,
		maxForce: number,
		maxTorque: number,
		correctionFactor?: number // Default: 1.0
	): Joint;

	/**
	 * 为指定的刚体创建一个新的拖拽关节。
	 * @param canCollide 指定刚体是否可以与其他刚体碰撞。
	 * @param body 关节连接的刚体。
	 * @param targetPos 刚体应该拖拽到的目标位置。
	 * @param maxForce 关节能够施加的最大力。
	 * @param frequency 可选的频率比率，默认为5.0。
	 * @param damping 可选的阻尼比率，默认为0.7。
	 * @return 创建的拖拽关节。
	 */
	move(
		canCollide: boolean,
		body: Body,
		targetPos: Vec2,
		maxForce: number,
		frequency?: number, // Default: 5.0
		damping?: number // Default: 0.7
	): MoveJoint;

	/**
	 * 创建两个指定刚体之间的新移动关节。
	 * @param canCollide 指定连接的两个刚体是否应该相互碰撞。
	 * @param bodyA 连接到关节的第一个刚体。
	 * @param bodyB 连接到关节的第二个刚体。
	 * @param worldPos 关节的世界坐标。
	 * @param axisAngle 关节的轴角度，单位为度。
	 * @param lowerTranslation 可选的下限平移量，默认为0.0。
	 * @param upperTranslation 可选的上限平移量，默认为0.0。
	 * @param maxMotorForce 可选的最大电机力，默认为0.0。
	 * @param motorSpeed 可选的电机速度，默认为0.0。
	 * @return 创建的移动关节。
	 */
	prismatic(
		canCollide: boolean,
		bodyA: Body,
		bodyB: Body,
		worldPos: Vec2,
		axisAngle: number,
		lowerTranslation?: number, // Default: 0.0
		upperTranslation?: number, // Default: 0.0
		maxMotorForce?: number, // Default: 0.0
		motorSpeed?: number // Default: 0.0
	): MotorJoint;

	/**
	 * 在两个物理体之间创建一个滑轮关节。
	 * @param canCollide 连接的物体是否会相互碰撞。
	 * @param bodyA 要连接的第一个物理体。
	 * @param bodyB 要连接的第二个物理体。
	 * @param anchorA 第一个物体上的锚点的位置。
	 * @param anchorB 第二个物体上的锚点的位置。
	 * @param groundAnchorA 第一个物体上的地面锚点在世界坐标系中的位置。
	 * @param groundAnchorB 第二个物体上的地面锚点在世界坐标系中的位置。
	 * @param ratio [可选] 滑轮比率（默认值为1.0）。
	 * @return 滑轮关节。
	 */
	pulley(
		canCollide: boolean,
		bodyA: Body,
		bodyB: Body,
		anchorA: Vec2,
		anchorB: Vec2,
		groundAnchorA: Vec2,
		groundAnchorB: Vec2,
		ratio?: number // Default: 1.0
	): Joint;

	/**
	 * 在两个物理体之间创建旋转关节。
	 * @param canCollide 连接的物体是否会相互碰撞。
	 * @param bodyA 要连接的第一个物理体。
	 * @param bodyB 要连接的第二个物理体。
	 * @param worldPos 关节将被创建的世界坐标位置。
	 * @param lowerAngle [可选] 下限角度限制，单位为度（默认为0.0）。
	 * @param upperAngle [可选] 上限角度限制，单位为度（默认为0.0）。
	 * @param maxMotorTorque [可选] 关节施加的最大扭矩以达到目标速度（默认为0.0）。
	 * @param motorSpeed [可选] 关节电机的目标速度，单位为度/秒（默认为0.0）。
	 * @return 旋转关节。
	 */
	revolute(
		canCollide: boolean,
		bodyA: Body,
		bodyB: Body,
		worldPos: Vec2,
		lowerAngle?: number, // Default: 0.0
		upperAngle?: number, // Default: 0.0
		maxMotorTorque?: number, // Default: 0.0
		motorSpeed?: number // Default: 0.0
	): MotorJoint;

	/**
	 * 在两个物理体之间创建绳子关节。
	 * @param canCollide 连接的物体是否会相互碰撞。
	 * @param bodyA 要连接的第一个物理体。
	 * @param bodyB 要连接的第二个物理体。
	 * @param anchorA 第一个物体上的锚点的位置。
	 * @param anchorB 第二个物体上的锚点的位置。
	 * @param maxLength [可选] 锚点之间的最大距离（默认为0.0）。
	 * @return 绳子关节。
	 */
	rope(
		canCollide: boolean,
		bodyA: Body,
		bodyB: Body,
		anchorA: Vec2,
		anchorB: Vec2,
		maxLength?: number // Default: 0.0
	): Joint;

	/**
	 * 创建两个物体之间的焊接关节。
	 * @param canCollide 是否允许连接的物体之间发生碰撞。
	 * @param bodyA 第一个将被连接的物体。
	 * @param bodyB 第二个将被连接的物体。
	 * @param worldPos 连接物体的世界位置。
	 * @param frequency [可选] 关节的刚度频率，默认为 0.0。
	 * @param damping [可选] 关节的阻尼比率，默认为 0.0。
	 * @return 新创建的焊接关节。
	 */
	weld(
		canCollide: boolean,
		bodyA: Body,
		bodyB: Body,
		worldPos: Vec2,
		frequency?: number, // Default: 0.0
		damping?: number // Default: 0.0
	): Joint;

	/**
	 * 创建两个物体之间的轮子关节。
	 * @param canCollide 是否允许连接的物体之间发生碰撞。
	 * @param bodyA 第一个将被连接的物体。
	 * @param bodyB 第二个将被连接的物体。
	 * @param worldPos 连接物体的世界位置。
	 * @param axisAngle 关节轴的角度，单位为度。
	 * @param maxMotorTorque [可选] 关节电机可以施加的最大力矩，默认为 0.0。
	 * @param motorSpeed [可选] 关节电机的目标速度，单位为度/秒，默认为 0.0。
	 * @param frequency [可选] 关节的刚度频率，默认为 2.0。
	 * @param damping [可选] 关节的阻尼比率，默认为 0.7。
	 * @return 新创建的轮子关节。
	 */
	wheel(
		canCollide: boolean,
		bodyA: Body,
		bodyB: Body,
		worldPos: Vec2,
		axisAngle: number,
		maxMotorTorque?: number, // Default: 0.0
		motorSpeed?: number, // Default: 0.0
		frequency?: number, // Default: 2.0
		damping?: number // Default: 0.7
	): MotorJoint;

	/**
	 * 根据给定的关节定义和物理体字典创建关节实例，字典中包含需要连接的物理体。
	 * @param def 关节定义。
	 * @param itemDict 包含创建关节相关的物理体和关节对象的字典。
	 * @return 新创建的关节。
	 */
	(this: void, def: JointDef, itemDict: Dictionary): Joint;
}

const jointClass: JointClass;
export {jointClass as Joint};

/**
 * 纹理包裹模式的枚举。
 */
export const enum TextureWrap {
	None = "None",
	Mirror = "Mirror",
	Clamp = "Clamp",
	Border = "Border",
}

/**
 * 纹理过滤模式的枚举。
 */
export const enum TextureFilter {
	None = "None",
	Point = "Point",
	Anisotropic = "Anisotropic",
}

/**
 * 用于在游戏场景树层次结构中渲染纹理的Sprite类。
 */
class Sprite extends Node {
	protected constructor();

	/**
	 * 当渲染图元时，是否应该写入深度缓冲区（默认为false）。
	 */
	depthWrite: boolean;

	/**
	 * 用于 alpha 测试的 alpha 参考值。小于或等于该值的像素将被丢弃。
	 * 仅在设置了 `sprite.effect = SpriteEffect("builtin:vs_sprite", "builtin:fs_spritealphatest")` 时有效。
	 */
	alphaRef: number;

	/**
	 * 图元的纹理矩形。
	 */
	textureRect: Rect;

	/**
	 * 图元的混合函数。
	 */
	blendFunc: BlendFunc;

	/**
	 * 图元的着色器特效。
	 */
	effect: SpriteEffect;

	/**
	 * 图元的纹理。
	 */
	readonly texture: Texture2D;

	/**
	 * U（水平）轴的纹理包裹模式。
	 */
	uwrap: TextureWrap;

	/**
	 * V（垂直）轴的纹理包裹模式。
	 */
	vwrap: TextureWrap;

	/**
	 * 图元的纹理过滤模式。
	 */
	filter: TextureFilter;
}

export namespace Sprite {
	export type Type = Sprite;
}

/**
 * 用于创建 `Sprite` 对象的类。
 */
interface SpriteClass {
	/**
	 * 从图集切片文件中获取切片名称和矩形区域。
	 * @param clipFile 要加载的图集切片文件，文件后缀名必须是".clip"。
	 * @returns 包含切片名称和矩形区域的表。
	 */
	getClips(clipFile: string): LuaTable<string, Rect> | undefined;

	/**
	 * 创建 Sprite 对象的构造函数。
	 * @param clipStr 包含加载纹理文件格式的字符串。
	 * 可以是 "Image/file.png" 或者 "Image/items.clip|itemA"。支持的图片文件格式有：jpg、png、webp（静态）、dds、pvr、ktx。
	 * @returns Sprite 类的新实例，如果创建失败则返回 `undefined`。
	 */
	(this: void, clipStr: string): Sprite | undefined;

	/**
	 * 创建 Sprite 对象的构造函数。
	 * @returns Sprite 类的新实例。
	 */
	(this: void): Sprite;

	/**
	 * 创建 Sprite 对象的构造函数。
	 * @param texture 用于 Sprite 的纹理。
	 * @param textureRect [可选] 定义用于 Sprite 的纹理部分的矩形区域，如果未提供，则整个纹理将用于渲染。
	 * @returns Sprite 类的新实例。
	 */
	(this: void, texture: Texture2D, textureRect?: Rect): Sprite;
}

const spriteClass: SpriteClass;
export {spriteClass as Sprite};

/**
 * 用于文本对齐设置的枚举。
 */
export const enum TextAlign {
	/**
	 * 文本左对齐。
	 */
	Left = "Left",

	/**
	 * 文本居中对齐。
	 */
	Center = "Center",

	/**
	 * 文本右对齐。
	 */
	Right = "Right",
}

/**
 * 用于使用 TrueType 字体渲染文本的节点。
 */
class Label extends Node {
	private constructor();

	/**
	 * Alpha 阈值。透明度低于此值的像素将不会被绘制。
	 * 仅在 `label.effect = SpriteEffect("builtin:vs_sprite", "builtin:fs_fontalphatest")` 时有效。
	 */
	alphaRef: number;

	/**
	 * 用于文本换行的文本宽度。
	 * 将其设置为 `Label.AutomaticWidth` 可禁用换行。
	 * 默认值为 `Label.AutomaticWidth`。
	 */
	textWidth: number;

	/**
	 * 文本行之间的间距（以像素为单位）。
	 */
	lineGap: number;

	/**
	 * 文本字符之间的间距（以像素为单位）。
	 */
	spacing: number;

	/**
	 * 描边颜色，仅适用于SDF标签。
	 */
	outlineColor: Color;

	/**
	 * 描边宽度使用归一化的 SDF 距离单位，并非像素。仅适用于 SDF 标签。
	 * 常用的清晰描边范围为 0.12 到 0.18；程序会将其限制在受支持的 0 到 0.25 范围内。
	 */
	outlineWidth: number;

	/**
	 * 用于平滑文本边缘的 SDF 下限和上限阈值，仅适用于 SDF 标签。
	 * 每个分量都会被限制在 0 到 1，并保证下限小于上限。默认使用自动平滑；手动调整时建议使用 0.5 到 0.8 附近的值。
	 */
	smooth: Vec2;

	/**
	 * 要渲染的文本。
	 */
	text: string;

	/**
	 * 用于渲染文本的混合函数。
	 */
	blendFunc: BlendFunc;

	/**
	 * 是否启用深度写入。（默认为 false）
	 */
	depthWrite: boolean;

	/**
	 * 标签是否使用批量渲染。
	 * 使用批量渲染时，`label.getCharacter()` 函数将不再起作用，并获得更好的渲染性能。（默认为 true）
	 */
	batched: boolean;

	/**
	 * 用于渲染文本的图元着色器特效。
	 * 自定义文字着色器需从 R8 纹理的红通道读取字形覆盖率。
	 */
	effect: SpriteEffect;

	/**
	 * 文本对齐设置，默认为 `TextAlign.Center`。
	 */
	alignment: TextAlign;

	/**
	 * 标签中的字符数。
	 */
	readonly characterCount: number;

	/**
	 * 返回指定索引处字符的图元。
	 * @param index 要检索的字符图元的索引。
	 * @returns 字符的图元，如果索引超出范围则返回 `undefined`。
	 */
	getCharacter(index: number): Sprite | undefined;
}

export namespace Label {
	export type Type = Label;
}

/**
 * 用于创建 Label 对象的类。
 */
interface LabelClass {
	/**
	 * 用于自动计算宽度的值。
	 */
	readonly AutomaticWidth: number;

	/**
	 * 使用指定的字体字符串创建新的 Label 对象。
	 * @param fontStr 用于创建 Label 对象的字体字符串。应该以 "fontName;fontSize;sdf" 的格式表示，其中 `sdf` 应该是 "true" 或 "false"，并且可以省略，默认是 true。
	 * @returns 新的 Label 对象，如果创建失败则返回 `undefined`。
	 */
	(this: void, fontStr: string): Label | undefined;

	/**
	 * 使用指定的字体名称和字体大小创建新的 Label 对象。
	 * @param fontName 用于创建 Label 对象的字体名称。可以是带有或不带有文件扩展名的字体文件路径。
	 * @param fontSize 用于创建 Label 对象的字体大小。
	 * @param sdf [可选] 是否启用SDF渲染。启用SDF渲染后，描边功能将生效。(默认是true)
	 * @returns 新的 Label 对象，如果创建失败则返回 `undefined`。
	 */
	(this: void, fontName: string, fontSize: number, sdf?: boolean): Label | undefined;
}

const labelClass: LabelClass;
export {labelClass as Label};

/**
 * 使用一组顶点来绘制线条的类。
 */
class Line extends Node {
	private constructor();

	/**
	 * 是否写入深度。（默认为 false）
	 */
	depthWrite: boolean;

	/**
	 * 用于渲染线条的混合函数。
	 */
	blendFunc: BlendFunc;

	/**
	 * 添加顶点到线条中。
	 * @param verts 要添加到线条的顶点列表。
	 * @param color 线条的颜色（默认为不透明白色）。
	 */
	add(verts: Vec2[], color?: Color): void;

	/**
	 * 设置线条的顶点。
	 * @param verts 组成线条的顶点列表。
	 * @param color 线条的颜色（默认为不透明白色）。
	 */
	set(verts: Vec2[], color?: Color): void;

	/**
	 * 清除线条的所有顶点。
	 */
	clear(): void;
}

export namespace Line {
	export type Type = Line;
}

/** 用于创建 Line 对象的类。 */
interface LineClass {
	/**
	 * 创建并返回新的 Line 对象。
	 * @param verts 要添加到线条的顶点表。
	 * @param color 线条的颜色（默认为不透明白色）。
	 * @returns Line 对象。
	 */
	(this: void, verts: Vec2[], color?: Color): Line;

	/**
	 * 创建并返回新的空 Line 对象。
	 * @returns Line 对象。
	 */
	(this: void): Line;
}

const lineClass: LineClass;
export {lineClass as Line}

/**
 * 用于管理特定区域内子节点的触摸事件的接口。
 * 菜单会拦截触摸事件并传递给子节点。
 * 只有一个子节点可以接收第一个触摸事件，后续的多点触摸事件将被忽略。
 */
class Menu extends Node {
	private constructor();

	/**
	 * 当前是否启用菜单节点。默认为 true。
	 */
	enabled: boolean;
}

export namespace Menu {
	export type Type = Menu;
}

/**
 * 用于创建菜单对象的类。
 */
interface MenuClass {
	/**
	 * 使用指定的宽度和高度创建新的 `Menu` 实例。
	 * @param width 菜单节点的宽度。
	 * @param height 菜单节点的高度。
	 * @returns 一个新的菜单节点对象。
	 */
	(this: void, width: number, height: number): Menu;

	/**
	 * 使用0宽度和0高度创建新的 `Menu` 实例。
	 * 尺寸为0的菜单将在全屏范围处理子节点的触摸事件。
	 * @returns 新的菜单节点对象。
	 */
	(this: void): Menu;
}

const menuClass: MenuClass;
export {menuClass as Menu};

/**
 * 用于学习马尔可夫决策过程的最优策略的简单强化学习框架。
 * Q-learning 是一种无模型的强化学习算法，通过反复更新状态-动作对的 Q 值估计来学习最优的动作值函数。
 */
class QLearner extends Object {
	private constructor();

	/**
	 * 存储状态、动作和 Q 值的矩阵。
	 */
	matrix: [state: number, action: number, QValue: number][];

	/**
	 * 根据接收到的奖励更新状态-动作对的 Q 值。
	 * @param state 表示状态的值。
	 * @param action 表示动作的值。必须为大于0的整数。
	 * @param reward 表示在状态中执行动作所获得的奖励。
	 */
	update(state: number, action: number, reward: number): void;

	/**
	 * 根据当前的 Q 值返回特定状态的最佳动作。
	 * @param state 当前状态。
	 * @returns 特定状态下具有最高 Q 值的动作。返回0表示没有动作。
	 */
	getBestAction(state: number): number;

	/**
	 * 从状态-动作对的矩阵中加载 Q 值。
	 * @param values 要加载的状态-动作对矩阵。
	 */
	load(values: [state: number, action: number, QValue: number][]): void;
}

export namespace QLearner {
	export type Type = QLearner;
}

/**
 * 用于创建 QLearner 对象的类。
 */
interface QLearnerClass {
	/**
	 * 根据特定的提示和条件值构造状态。
	 * @param hints 表示离散条件有多少种可能的提示。假设有两组条件，取值范围均为0, 1, 2，则提示数组为{3, 3}。
	 * @param values 离散值的条件值。
	 * @returns 打包后的状态值。
	 */
	pack(hints: number[], values: number[]): number;

	/**
	 * 解包函数，将状态整数解包为离散值。
	 * @param hints 表示离散条件有多少种可能的提示。假设有两组条件，取值范围均为0, 1, 2，则提示数组为{3, 3}。
	 * @param state 要解包的状态整数。
	 * @returns 离散值的条件值。
	 */
	unpack(hints: number[], state: number): number[];

	/**
	 * 使用可选参数 gamma、alpha 和 maxQ 创建新的 QLearner 对象。
	 * @param gamma 未来奖励的折扣因子。默认为 0.5。
	 * @param alpha 更新 Q 值的学习率。默认为 0.5。
	 * @param maxQ 最大 Q 值。默认为 100.0。
	 * @returns 新创建的 QLearner 对象。
	 */
	(
		this: void,
		gamma?: number,
		alpha?: number,
		maxQ?: number
	): QLearner;
}

/**
 * 比较运算符的枚举。
 */
type MLOperator = "return" | "<=" | ">" | "==";

/**
 * 机器学习算法的类。
 */
class ML {
	/**
	 * 将 CSV 数据作为输入，并异步应用 C4.5 机器学习算法构建决策树模型。
	 * C4.5 是一种决策树算法，它使用信息增益来选择最佳属性在树的每个节点上拆分数据。生成的决策树可以用于对新数据进行预测。
	 * @param csvData 用于构建决策树的 CSV 训练数据，使用逗号 `,` 作为分隔符。
	 * @param maxDepth 生成的决策树的最大深度。设置为 0 以防止限制生成的树的深度。
	 * @param handler 生成的决策树的每个节点调用的回调函数。
	 * @returns 决策树在训练数据上的准确度。如果在构建决策树过程中发生错误，则返回错误消息。
	 */
	BuildDecisionTreeAsync(
		this: void,
		csvData: string,
		maxDepth: number,
		handler: (
			this: void,
			depth: number,
			name: string,
			op: MLOperator,
			value: string
		) => void
	): LuaMultiReturn<[number, undefined]> | LuaMultiReturn<[undefined, string]>;

	/**
	 * 用于访问 QLearner 类的字段。
	 */
	QLearner: QLearnerClass;
}

const ml: ML;
export {ml as ML};

/**
 * 用于发射和更新粒子动画的粒子系统节点。
 */
class Particle extends Node {
	private constructor();

	/** 粒子系统是否处于活动状态。 */
	readonly active: boolean;

	/** 开始发射粒子。 */
	start(): void;

	/**
	 * 停止发射粒子，并等待所有活动粒子结束生命周期。
	 */
	stop(): void;

	/**
	 * 注册粒子系统结束时的回调函数。
	 * 当粒子系统节点在启动之后又停止发射粒子，并等待所有已发射的粒子结束它们的生命周期时触发。
	 * @param callback 粒子系统结束时的回调函数。
	 */
	onFinished(callback: (this: void) => void): void;
}

export namespace Particle {
	export type Type = Particle;
}

/**
 * 可以创建新的 Particle 对象的类。
 */
interface ParticleClass {
	/**
	 * 从粒子系统文件创建新的 Particle 对象。
	 * @param filename 加载粒子系统定义文件的文件路径。
	 * @returns 新的 Particle 对象。如果加载失败，则返回 `undefined`。
	 */
	(this: void, filename: string): Particle | undefined;
}

const particleClass: ParticleClass;
export {particleClass as Particle};

export interface ProcessSpawnOptions {
	program: string;
	args?: string[];
	cwd?: string;
	/** 添加到继承环境中或覆盖继承环境的环境变量。 */
	env?: Record<string, string>;
}

export interface ProcessReadResult {
	stdout: string;
	stderr: string;
	stdoutOffset: number;
	stderrOffset: number;
	running: boolean;
	state: number;
	exit: {
		kind?: number;
		exitCode?: number;
		signal?: number;
		stage?: number;
		osError?: number;
		stopReason?: number;
		timedOut?: boolean;
		cancelled?: boolean;
	};
}

interface ProcessClass {
	spawn(options: ProcessSpawnOptions): number | undefined;
	read(handle: number, stdoutOffset?: number, stderrOffset?: number): ProcessReadResult;
	write(handle: number, text?: string): number | boolean;
	stop(handle: number, mode?: "interrupt" | "terminate" | "kill" | "kill-tree"): boolean;
	destroy(handle: number): boolean;
}

const process: ProcessClass;
export {process as Process};

/** 文件路径操作的辅助类。 */
interface Path {
	/**
	 * 从模块名称获取脚本运行路径。
	 * @param moduleName 输入的模块名称。
	 * @returns 用于脚本搜索的模块路径。
	 */
	getScriptPath(moduleName: string): string;

	/**
	 * 输入: /a/b/c.TXT 输出: txt
	 * @param path 输入的文件路径。
	 * @returns 输入文件的扩展名。
	 */
	getExt(path: string): string;

	/**
	 * 输入: /a/b/c.TXT 输出: /a/b
	 * @param path 输入的文件路径。
	 * @returns 输入文件的父路径。
	 */
	getPath(path: string): string;

	/**
	 * 输入: /a/b/c.TXT 输出: c
	 * @param path 输入的文件路径。
	 * @returns 不带扩展名的输入文件名。
	 */
	getName(path: string): string;

	/**
	 * 输入: /a/b/c.TXT 输出: c.TXT
	 * @param path 输入的文件路径。
	 * @returns 输入文件的名称。
	 */
	getFilename(path: string): string;

	/**
	 * 输入: /a/b/c.TXT, base: /a 输出: b/c.TXT
	 * @param path 输入的文件路径。
	 * @param base 目标文件路径。
	 * @returns 从输入文件到目标文件的相对路径。
	 */
	getRelative(path: string, base: string): string;

	/**
	 * 解析现有绝对根目录内的绝对路径，并解析符号链接。
	 * 路径无效或解析到根目录之外时返回空字符串。
	 */
	resolveWithin(path: string, root: string): string;

	/** 输入: /a/b/c.TXT, lua 输出: /a/b/c.lua
	 * @param path 输入的文件路径。
	 * @param newExt 要添加到文件路径的新文件扩展名。
	 * @returns 新的文件路径。
	 */
	replaceExt(path: string, newExt: string): string;

	/** 输入: /a/b/c.TXT, d 输出: /a/b/d.TXT
	 * @param path 输入的文件路径。
	 * @param newFile 要替换的新文件名。
	 * @returns 新的文件路径。
	 */
	replaceFilename(path: string, newFile: string): string;

	/** 输入: a, b, c.TXT 输出: a/b/c.TXT
	 * @param segments 要连接为新文件路径的段。
	 * @returns 新的文件路径。
	 */
	(this: void, ...segments: string[]): string;
}

const path: Path;
export {path as Path};

/**
 * 用于函数性能分析的类。
 */
interface ProfilerClass {
	/**
	 * 分析事件的名称。
	 */
	EventName: string;

	/**
	 * 分析的当前级别。
	 */
	level: number;

	/**
	 * 调用函数并返回执行所需的时间。
	 * @param funcForProfiling 要分析的函数。
	 * @returns 执行函数所需的时间。
	 * @example
	 * const time = profiler(funcForProfiling);
	 */
	(this: void, funcForProfiling: (this: void) => number): number;
}

const profiler: ProfilerClass;
export {profiler as Profiler};

/**
 * RenderTarget 是带有缓冲区的节点，允许将 Node 渲染到纹理中。
 */
class RenderTarget {
	private constructor();

	/**
	 * 渲染目标的宽度。
	 */
	readonly width: number;

	/**
	 * 渲染目标的高度。
	 */
	readonly height: number;

	/**
	 * 渲染目标生成的纹理。
	 */
	readonly texture: Texture2D;
	/** 深度附件。请求可读深度且后端支持时可采样。 */
	readonly depthTexture: Texture2D;
	/** 后端回退后的实际颜色格式。 */
	readonly format: string;
	/** 深度附件可供采样时为 true。 */
	readonly readableDepth: boolean;

	/**
	 * 用于渲染场景的相机。
	 */
	camera: Camera;

	/**
	 * 渲染节点到目标，而不替换其先前的内容。
	 * @param target 要渲染到渲染目标的节点。
	 */
	render(target: Node): void;

	/**
	 * 清除渲染目标上先前的颜色、深度和模板值。
	 * @param color 用于清除渲染目标的清除颜色。
	 * @param depth （可选）用于清除渲染目标的深度缓冲区的值。默认为 1。
	 * @param stencil （可选）用于清除渲染目标的模板缓冲区的值。默认为 0。
	 */
	renderWithClear(color: Color, depth?: number, stencil?: number): void;

	/**
	 * 渲染节点到目标之前清除渲染目标上先前的颜色、深度和模板值。
	 * @param target 要渲染到渲染目标的节点。
	 * @param color 用于清除渲染目标的清除颜色。
	 * @param depth （可选）用于清除渲染目标的深度缓冲区的值。默认为 1。
	 * @param stencil （可选）用于清除渲染目标的模板缓冲区的值。默认为 0。
	 */
	renderWithClear(target: Node, color: Color, depth?: number, stencil?: number): void;

	/**
	 * 异步将渲染目标的内容保存为 PNG 文件。
	 * @param filename 要保存内容的文件名。
	 */
	saveAsync(filename: string): boolean;
	/** 异步读取原始像素。返回 false 时请求未受理，回调不会执行。 */
	readRawAsync(handler: (this: void, pixels: string) => void): boolean;
}

/**
 * 用于创建 RenderTarget 对象的类。
 */
interface RenderTargetClass {
	/**
	 * 使用特定的宽度和高度创建新的 RenderTarget 对象。
	 * @param width 渲染目标的宽度。
	 * @param height 渲染目标的高度。
	 * @returns 创建的渲染目标。
	 */
	(this: void, width: number, height: number): RenderTarget;
	/** 请求 RGBA8、RGBA16F 或 RG11B10F 颜色格式，并可选择启用可采样深度。 */
	(this: void, width: number, height: number, format: string, readableDepth?: boolean): RenderTarget;
}

export namespace RenderTarget { export type Type = RenderTarget; }

const renderTargetClass: RenderTargetClass;
export { renderTargetClass as RenderTarget };

/**
 * 用于可缩放矢量图形渲染的类。
 */
class SVG extends Object {
	private constructor();

	/**
	 * SVG 对象的宽度。
	 */
	readonly width: number;

	/**
	 * SVG 对象的高度。
	 */
	readonly height: number;

	/**
	 * 渲染 SVG 对象，应该在每帧调用以显示渲染结果。
	 */
	render(): void;
}

export namespace SVG {
	export type Type = SVG;
}

/**
 * 用于创建 SVG 对象的类。
 */
interface SVGClass {
	/**
	 * 从指定的 SVG 文件创建新的 SVG 对象。
	 * @param filename SVG 格式文件的路径。
	 * @returns 创建的 SVG 对象。
	 */
	(this: void, filename: string): SVG;
}

const svgClass: SVGClass;
export {svgClass as SVG};

/**
 * 用于渲染矢量图形的节点。
 */
class VGNode extends Node {
	private constructor();

	/**
	 * 用于显示包含矢量图形的帧缓冲纹理的图元表面。
	 * 你可以通过调用 `vgNode.surface.texture` 来获取表面的纹理。
	 */
	surface: Sprite;

	/**
	 * 用于渲染矢量图形的函数。
	 * @param func 用于渲染矢量图形的闭包函数。
	 * 你可以在这个闭包函数中执行渲染操作。
	 * @example
	 * ```
	 * vgNode.render(() => {
	 * 	nvg.BeginPath();
	 * 	nvg.Rect(0, 0, 100, 100);
	 * 	nvg.ClosePath();
	 * 	nvg.FillColor(Color(255, 0, 0, 255));
	 * 	nvg.Fill();
	 * });
	 * ```
	 */
	render(func: (this: void) => void): void;
}

export namespace VGNode {
	export type Type = VGNode;
}

/**
 * 用于创建 VGNode 对象的类。
 */
interface VGNodeClass {
	/**
	 * 使用指定的宽度和高度创建新的 VGNode 对象。
	 * @param width VGNode 节点包含的帧缓冲纹理的宽度。
	 * @param height VGNode 节点包含的帧缓冲纹理的高度。
	 * @param scale [可选] VGNode 对象的缩放比例（默认为1.0）。
	 * @param edgeAA [可选] VGNode 对象的边缘抗锯齿值（默认为1.0）。
	 * @returns 创建的 VGNode 对象。
	 */
	(this: void, width: number, height: number, scale?: number, edgeAA?: number): VGNode;
}

const vgNodeClass: VGNodeClass;
export {vgNodeClass as VGNode};

/**
 * 用于访问当前应用渲染视图设置的类。
 */
class View {
	private constructor();

	/** 视图的像素大小。 */
	size: Size;

	/** 视图与原点的标准距离。 */
	standardDistance: number;

	/** 视图的宽高比。 */
	aspectRatio: number;

	/** 近裁剪平面的距离。 */
	nearPlaneDistance: number;

	/** 远裁剪平面的距离。 */
	farPlaneDistance: number;

	/** 视图的视野角度（以度为单位）。 */
	fieldOfView: number;

	/** 视图的缩放因子。 */
	scale: number;

	/** 应用于视图的后期着色器特效。 */
	postEffect: SpriteEffect;

	/** 是否启用视锥剔除。 */
	frustumCulling: boolean;

	/** 是否启用垂直同步。 */
	vsync: boolean;
}

const view: View;
export {view as View};

type VGPaintType = BasicType<"VGPaint">;

export namespace VGPaint {
	export type Type = VGPaintType;
}

/**
 * 音频总线可以应用的滤波器类型。
 */
export const enum AudioFilter {
	None = "",
	/**
	 * 低音增强滤波器。
	 * param0: WET, float, min: 0, max: 1
	 * param1: BOOST, float, min: 0, max: 10
	 */
	BassBoost = "BassBoost",
	/**
	 * 二阶谐振滤波器。
	 * param0: WET, float, min: 0, max: 1
	 * param1: TYPE, int, values: 0 - LOWPASS, 1 - HIGHPASS, 2 - BANDPASS
	 * param2: FREQUENCY, float, min: 10, max: 8000
	 * param3: RESONANCE, float, min: 0.1, max: 20
	 */
	BiquadResonant = "BiquadResonant",
	/**
	 * 直流去除滤波器。
	 * param0: WET, float, min: 0, max: 1
	 */
	DCRemoval = "DCRemoval",
	/**
	 * 回声滤波器。
	 * param0: WET, float, min: 0, max: 1
	 * param1: DELAY, float, min: 0, max: 1
	 * param2: DECAY, float, min: 0, max: 1
	 * param3: FILTER, float, min: 0, max: 1
	 */
	Echo = "Echo",
	/**
	 * 均衡器滤波器。
	 * param0: WET, float, min: 0, max: 1
	 * param1: BAND0, float, min: 0, max: 4
	 * param2: BAND1, float, min: 0, max: 4
	 * param3: BAND2, float, min: 0, max: 4
	 * param4: BAND3, float, min: 0, max: 4
	 * param5: BAND4, float, min: 0, max: 4
	 * param6: BAND5, float, min: 0, max: 4
	 * param7: BAND6, float, min: 0, max: 4
	 * param8: BAND7, float, min: 0, max: 4
	 */
	Eq = "Eq",
	/**
	 * FFT 滤波器。
	 * param0: WET, float, min: 0, max: 1
	 */
	FFT = "FFT",
	/**
	 * 颤音滤波器。
	 * param0: WET, float, min: 0, max: 1
	 * param1: DELAY, float, min: 0.001, max: 0.1
	 * param2: FREQ, float, min: 0.001, max: 100
	 */
	Flanger = "Flanger",
	/**
	 * 混响滤波器。
	 * param0: WET, float, min: 0, max: 1
	 * param1: FREEZE, float, min: 0, max: 1
	 * param2: ROOMSIZE, float, min: 0, max: 1
	 * param3: DAMP, float, min: 0, max: 1
	 * param4: WIDTH, float, min: 0, max: 1
	 */
	FreeVerb = "FreeVerb",
	/**
	 * 低音质滤波器。
	 * param0: WET, float, min: 0, max: 1
	 * param1: SAMPLE_RATE, float, min: 100, max: 22000
	 * param2: BITDEPTH, float, min: 0.5, max: 16
	 */
	Lofi = "Lofi",
	/**
	 * 机器人化滤波器。
	 * param0: WET, float, min: 0, max: 1
	 * param1: FREQ, float, min: 0.1, max: 100
	 * param2: WAVE, float, min: 0, max: 6
	 */
	Robotize = "Robotize",
	/**
	 * 波形整形滤波器。
	 * param0: WET, float, min: 0, max: 1
	 * param1: AMOUNT, float, min: -1, max: 1
	 */
	WaveShaper = "WaveShaper",
}

/**
 * 音频总线。
 */
class AudioBus extends Object {
	private constructor();

	/** 音频总线的音量。值在 0.0 和 1.0 之间。 */
	volume: number;

	/** 音频总线的声道。值在 -1.0 和 1.0 之间。 */
	pan: number;

	/** 音频总线的播放速度。值为 1.0 时为正常速度，0.5 为一半速度，2.0 为两倍速度。 */
	playSpeed: number;

	/**
	 * 淡入音频总线的音量到指定的值。
	 * @param time 淡入时间（以秒为单位）。
	 * @param toVolume 淡入到的音量值。
	 */
	fadeVolume(time: number, toVolume: number): void;

	/**
	 * 淡入音频总线的声道到指定的值。
	 * @param time 淡入时间（以秒为单位）。
	 * @param toPan 淡入到的声道值。
	 */
	fadePan(time: number, toPan: number): void;

	/**
	 * 淡入音频总线的播放速度到指定的值。
	 * @param time 淡入时间（以秒为单位）。
	 * @param toPlaySpeed 淡入到的播放速度值。
	 */
	fadePlaySpeed(time: number, toPlaySpeed: number): void;

	/**
	 * 设置音频总线的滤波器。
	 * @param index 滤波器的索引。
	 * @param name 滤波器的类型。
	 */
	setFilter(index: number, name: AudioFilter): void;

	/**
	 * 设置音频总线的滤波器参数。
	 * @param index 滤波器的索引。
	 * @param attrId 滤波器参数的属性ID。
	 * @param value 滤波器参数的值。
	 */
	setFilterParameter(index: number, attrId: number, value: number): void;

	/**
	 * 获取音频总线的滤波器参数。
	 * @param index 滤波器的索引。
	 * @param attrId 滤波器参数的属性ID。
	 * @returns 滤波器参数的值。
	 */
	getFilterParameter(index: number, attrId: number): number;

	/**
	 * 淡入音频总线的滤波器参数到指定的值。
	 * @param index 滤波器的索引。
	 * @param attrId 滤波器参数的属性ID。
	 * @param to 淡入到的值。
	 * @param time 淡入时间（以秒为单位）。
	 */
	fadeFilterParameter(index: number, attrId: number, to: number, time: number): void;
}

export namespace AudioBus {
	export type Type = AudioBus;
}

/**
 * 用于创建 AudioBus 对象的类。
 */
interface AudioBusClass {
	/**
	 * 创建一个新的 AudioBus 对象。
	 * @returns 创建的 AudioBus 对象。
	 */
	(this: void): AudioBus;
}

const audioBusClass: AudioBusClass;
export {audioBusClass as AudioBus};

/**
 * 音频源的衰减模型。
 */
export const enum AttenuationModel {
	NoAttenuation = "NoAttenuation",
	InverseDistance = "InverseDistance",
	LinearDistance = "LinearDistance",
	ExponentialDistance = "ExponentialDistance",
}

/**
 * 音频源节点。
 */
class AudioSource extends Node {
	private constructor();

	/**
	 * 音频源的音量。值在 0.0 和 1.0 之间。
	 */
	volume: number;

	/**
	 * 音频源的声道。值在 -1.0 和 1.0 之间。
	 */
	pan: number;

	/**
	 * 是否循环播放音频源。
	 */
	looping: boolean;

	/**
	 * 音频源是否有活动的播放实例。暂停时仍为 true。
	 */
	readonly playing: boolean;

	/** 设为 true 暂停此音频源，设为 false 继续播放。没有活动的播放实例时返回 false，写入无效。 */
	paused: boolean;

	/** 当前播放位置，单位为秒。暂停时保持当前位置，停止后返回 0。调用 seek 可跳转。 */
	readonly currentTime: number;

	/**
	 * 跳转到音频源的指定时间。
	 * @param startTime 跳转到的时间。
	 */
	seek(startTime: number): void;

	/**
	 * 调度音频源的停止。
	 * @param timeToStop 停止的时间。
	 */
	scheduleStop(timeToStop: number): void;

	/**
	 * 停止音频源。
	 * @param fadeTime 淡出时间，默认为 0 秒。
	 */
	stop(fadeTime?: number): void;

	/**
	 * 播放音频源。
	 * @param delayTime 播放前的延迟时间，默认为 0 秒。
	 * @returns 是否成功播放音频源。
	 */
	play(delayTime?: number): boolean;

	/**
	 * 播放音频源作为背景音频。
	 * @returns 是否成功播放音频源。
	 */
	playBackground(): boolean;

	/**
	 * 播放音频源作为 3D 音频。
	 * @param delayTime 播放前的延迟时间，默认为 0 秒。
	 * @returns 是否成功播放音频源。
	 */
	play3D(delayTime?: number): boolean;

	/**
	 * 设置音频源的保护状态。如果音频源被保护，当没有足够的语音时，它不会被停止。
	 * @param protected 要设置的保护状态。
	 */
	setProtected(protected: boolean): void;

	/**
	 * 设置音频源的循环点。音频源将从指定的时间开始循环播放。
	 * @param loopStartTime 循环播放的时间。
	 */
	setLoopPoint(loopStartTime: number): void;

	/**
	 * 设置 3D 音频源的速度。
	 * @param vx x 轴速度。
	 * @param vy y 轴速度。
	 * @param vz z 轴速度。
	 */
	setVelocity(vx: number, vy: number, vz: number): void;

	/**
	 * 设置 3D 音频源的最小和最大距离。
	 * @param min 最小距离。
	 * @param max 最大距离。
	 */
	setMinMaxDistance(min: number, max: number): void;

	/**
	 * 设置 3D 音频源的衰减模型。
	 * @param model 衰减模型。
	 * @param factor 衰减因子。
	 */
	setAttenuation(model: AttenuationModel, factor: number): void;

	/**
	 * 设置 3D 音频源的多普勒效应因子。
	 * @param factor 多普勒效应因子。
	 */
	setDopplerFactor(factor: number): void;
}

export namespace AudioSource {
	export type Type = AudioSource;
}

/**
 * 用于创建 AudioSource 节点的类。
 */
interface AudioSourceClass {
	/**
	 * 创建一个新的 AudioSource 节点。
	 * @param filename 音频文件的路径。
	 * @param autoRemove [可选] 是否在停止时删除音频源。默认为 `true`。
	 * @param bus [可选] 播放音频源的总线。默认为 `undefined`。
	 * @returns 创建的 AudioSource 节点。如果文件加载失败则返回 undefined。
	 */
	(this: void, filename: string, autoRemove?: boolean, bus?: AudioBus): AudioSource | undefined;
}

const audioSourceClass: AudioSourceClass;
export {audioSourceClass as AudioSource};

/**
 * 用于表示视频节点的类。
 */
class VideoNode extends Sprite {
	private constructor();

	/** 注册非循环播放自然结束的回调，等待内嵌音轨一并播完。 */
	onVideoEnd(callback: (this: void) => void): void;

	/** 同时暂停视频和内嵌音轨。 */
	pause(): void;

	/** 继续音画播放，已结束时从头播放。 */
	resume(): void;

	/** 视频当前是否暂停。 */
	readonly paused: boolean;

	/** 开始或继续音画播放；已结束时从头播放。 */
	play(): void;

	/** 以秒为单位同步跳转音画，限制在 [0, duration]。保持暂停状态，暂停画面会异步更新；忽略非有限数值。 */
	seek(seconds: number): void;

	/** 跳转到开头，保持暂停状态。 */
	rewind(): void;

	/** 当前播放位置，单位为秒。 */
	readonly currentTime: number;

	/** 总播放时长，单位为秒，取音画两条轨道中的较长时长。 */
	readonly duration: number;

	/** 节点在运行场景中请求播放且未暂停、未结束，包括缓冲过程。 */
	readonly playing: boolean;
}

export namespace VideoNode {
	export type Type = VideoNode;
}

/**
 * 用于创建 VideoNode 对象的类。
 */
interface VideoNodeClass {
	/**
	 * 创建一个新的 VideoNode 实例。
	 * @param filename 视频文件路径，应为包含 Theora 视频流的 Ogg（`.ogv`）文件。VideoNode 通过 Dora Content 读取，支持 Theora 4:2:0/4:2:2/4:4:4 软件解码，并自动播放内嵌 Vorbis 音轨；暂停、恢复和循环播放会同步控制音画。
	 * @param looped [可选] 是否循环播放，默认为 false。
	 * @returns 新创建的 VideoNode 实例。如果视频文件未加载成功，则返回 undefined。
	 */
	(this: void, filename: string, looped?: boolean): VideoNode | undefined;
}

const videoNodeClass: VideoNodeClass;
export {videoNodeClass as VideoNode};

/**
 * 用于表示 TIC-80 虚拟机节点的类。
 */
class TIC80Node extends Sprite {
	private constructor();
}

export namespace TIC80Node {
	export type Type = TIC80Node;
}

/**
 * 用于创建 TIC80Node 对象的类。
 */
interface TIC80NodeClass {
	/**
	 * 创建一个新的 TIC80Node 实例。
	 * @param cartFile TIC-80 卡带文件路径。应为有效的 TIC-80 卡带文件（`.tic` 或 `.png` 格式）。
	 *     TIC-80 卡带文件包含将在 TIC-80 虚拟机中运行的完整游戏或程序。
	 *     支持的功能：
	 *     - 完整的 TIC-80 API 支持（绘制、声音、输入等）。
	 *     - 键盘、手柄和触摸输入处理。
	 *     - 通过 TIC-80 声音引擎进行音频播放。
	 *     - 以 TIC-80 原生分辨率运行（240x136 像素）。
	 *     - 固定帧率，匹配 TIC-80 规范（60 FPS）。
	 * @returns 新创建的 TIC80Node 实例。如果卡带文件未加载成功，则返回 undefined。
	 */
	(this: void, cartFile: string): TIC80Node | undefined;

	/**
	 * 创建一个新的 TIC80Node 实例，从代码文件加载代码，从卡带文件加载美术和音频资源。
	 * @param resourceCartFile 包含美术和音频资源的 TIC-80 卡带文件路径（`.tic` 或 `.png` 格式）。
	 * @param codeFile 代码文件路径（例如：`.lua`、`.yue`）。
	 * @returns 新创建的 TIC80Node 实例。如果创建失败，则返回 undefined。
	 */
	(this: void, resourceCartFile: string, codeFile: string): TIC80Node | undefined;

	/**
	 * 从 TIC-80 卡带文件中提取代码文本。
	 * @param cartFile TIC-80 卡带文件路径（`.tic` 或 `.png` 格式）。
	 * @returns 提取的代码文本，如果失败则返回空字符串。
	 */
	codeFromCart(cartFile: string): string;

	/**
	 * 合并资源卡带和代码文件为 .tic 卡带文件。
	 * @param outputFile 保存合并后的 .tic 卡带文件的路径。
	 * @param resourceCartFile 资源卡带文件路径。
	 * @param codeFile 代码文件路径。
	 * @returns 成功返回 true，否则返回 false。
	 */
	mergeTic(outputFile: string, resourceCartFile: string, codeFile: string): boolean;

	/**
	 * 合并 PNG 封面、资源卡带和可选的代码文件为 .png 卡带文件。
	 * @param outputFile 保存合并后的 .png 卡带文件的路径。
	 * @param coverPngFile 封面 PNG 图片文件路径。
	 * @param resourceCartFile 资源卡带文件路径。
	 * @param codeFile [可选] 代码文件路径。如果为空，则使用资源卡带中的代码。
	 * @returns 成功返回 true，否则返回 false。
	 */
	mergePng(outputFile: string, coverPngFile: string, resourceCartFile: string, codeFile?: string): boolean;
}

const tic80NodeClass: TIC80NodeClass;
export {tic80NodeClass as TIC80Node};

/** 以 Sprite 显示 Godot 项目画面。启动异步完成，同一时间仅允许一个活动节点。 */
class GodotNode extends Sprite {
    private constructor();
    /** 解析后的项目目录或导出的 .pck 路径。 */
    readonly projectPath: string;
    /** 请求的场景路径，空字符串表示项目主场景。 */
    readonly sceneFile: string;
    /** 最近一次运行错误，未报告错误时为空。 */
    readonly lastError: string;
    /** 是否已完成异步启动且节点处于活动状态。 */
    readonly running: boolean;
    /** 请求的场景暂停状态。 */
    readonly paused: boolean;
    /** 项目是否已成功卸载。仅有 running === false 不代表卸载完成。 */
    readonly unloaded: boolean;
    /**
     * 移除节点并异步卸载项目。
     * @param callback 在逻辑线程回调，报告是否成功及失败原因。加载不同项目前须等待成功通知，重复调用会异步收到同一结果。
     */
    unloadAsync(callback: (this: void, ok: boolean, error: string) => void): void;
    /** 输出分辨率，单位为像素，异步尺寸调整生效时更新。 */
    readonly viewportSize: Size;
    /** 异步暂停 SceneTree，也可在启动期间调用。渲染和 PROCESS_MODE_ALWAYS 节点仍继续执行。 */
    pause(): void;
    /** 异步恢复 SceneTree，也可在启动期间调用。 */
    resume(): void;
    /**
     * 重新加载场景并保留 autoload，不用于切换项目。
     * @param sceneFile 场景路径，例如 "res://main.tscn"。省略或为空时重载当前场景。
     * @returns 请求是否被接受，异步错误通过 lastError 报告。
     */
    restart(sceneFile?: string): boolean;
    /**
     * 请求新的输出分辨率，保留场景、暂停状态和音频。显示缩放通过 Sprite 变换独立控制。
     * @param width 输出宽度，单位为像素，取 1–8192 的整数。
     * @param height 输出高度，单位为像素，取 1–8192 的整数。
     * @returns 请求是否被接受。尺寸无效、忙碌、尚未启动完成或不支持时返回 false。通过 viewportSize 判断完成，异步错误通过 lastError 报告。
     */
    resizeViewport(width: number, height: number): boolean;
    /**
     * 转发指针按键事件，节点的触摸和鼠标事件也会自动转发。
     * @param x 输出像素的横坐标，原点在左上角，尚未应用 Sprite 变换。
     * @param y 输出像素的纵坐标，原点在左上角，尚未应用 Sprite 变换。
     * @param button Godot 按键编号：1 左键，2 右键，3 中键。
     * @param pressed true 表示按下，false 表示释放；每次按下应配对释放。
     */
    sendPointer(x: number, y: number, button: number, pressed: boolean): void;
    /** 转发指针移动事件，坐标为输出像素，原点在左上角，尚未应用 Sprite 变换。 */
    sendPointerMove(x: number, y: number): void;
    /** 转发具名按键，例如 "Space"。每次按下（true）应配对释放（false）。 */
    sendKey(name: string, pressed: boolean): void;
    /** 转发已提交的 UTF-8 文本。 */
    sendText(text: string): void;
}
export namespace GodotNode { export type Type = GodotNode; }
interface GodotNodeClass {
    /** 请求的渲染模式。首次调用 Godot 前设置，auto 跟随工程。无法满足请求时保留可用的渲染模式并提示差异。 */
    renderingMethod: "auto" | "forward_plus" | "mobile" | "gl_compatibility";
    /** 使用内置 Godot runtime 检查内存中的脚本或文本资源，不启动外部编辑器、不运行场景。回调返回服务是否可用及 JSON 诊断（或宿主错误）。 */
    checkCodeAsync(project: string, file: string, content: string, callback: (this: void, available: boolean, result: string) => void): void;
    /** Import one desktop source asset using the bundled runtime. options is JSON; result contains success/status/path/output/message. */
    importAssetAsync(project: string, file: string, options: string, callback: (this: void, available: boolean, result: string) => void): void;
    /** 使用内置运行库准备可写目录中的 Godot 源工程。可选进度回调接收本次导入已处理的资源数和资源总数。省略进度回调时，进度通过全局 GodotProjectImportProgress 事件发送。 */
    importProjectAsync(directory: string, callback: (this: void, available: boolean, result: string) => void, progress?: (this: void, completed: number, total: number) => void): void;
    /** Read an active matching project without script getters/calls. options/result are bounded JSON; no game is started or restarted. */
    inspectRuntimeSceneAsync(project: string, options: string, callback: (this: void, available: boolean, result: string) => void): void;
    /** Read saved .tscn metadata through the bundled runtime without loading resources or executing scripts. options/result are JSON. */
    inspectSceneAsync(project: string, file: string, options: string, callback: (this: void, available: boolean, result: string) => void): void;
    /** GPU／后端支持时返回空字符串，否则返回原因。应在渲染器初始化后调用，不会验证运行库。 */
    getUnsupportedReason(this: void): string;
    /**
     * 创建 GodotNode，Dora 运行包须包含匹配的 Godot 运行库。
     * 启动时会异步检查源码工程的资源导入产物，缺失时在可写工程目录中准备可运行副本。
     * @param projectPath 包含 project.godot 的项目目录或导出的 .pck 文件，通过 Dora Content 解析。
     * @param sceneFile 场景路径，例如 "res://main.tscn"；省略或为空时使用项目主场景。
     * @param width 输出宽度，单位为像素，取 1–8192 的整数，默认 640。
     * @param height 输出高度，单位为像素，取 1–8192 的整数，默认 360。
     * @param buffers 输出纹理缓冲数量，取 2–4 的整数，默认 3。
     * @returns 异步启动的节点，即时验证失败时返回 undefined。通过 running 和 lastError 判断启动结果。切换项目前须等待旧节点的 unloadAsync 回调报告成功。
     */
    (this: void, projectPath: string, sceneFile?: string, width?: number, height?: number, buffers?: number): GodotNode | undefined;
}
const godotNodeClass: GodotNodeClass;
export {godotNodeClass as GodotNode};

/** Dora 场景节点，每个实例拥有并运行一个隔离的 Love Lua State。 */
class LoveNode extends Sprite {
	private constructor();
	readonly bootFile: string;
	readonly sourceRoot: string;
	readonly lastError: string;
	readonly running: boolean;
	/** 销毁旧 Love State，重新读取 boot 文件，并启动一个全新 State。 */
	restart(): boolean;
	/** 将消息加入队列，由当前实例的 `love.doramessage` 回调接收。 */
	emit(eventName: "DoraMessage", topic: string, payload: string): void;
	emit(eventName: string, ...args: any[]): void;
	/** 监听当前实例通过 `love.event.push("dora:send", topic, payload)` 发送的消息。 */
	slot(eventName: "LoveMessage", handler: (this: void, topic: string, payload: string) => void): void;
	slot(eventName: string): Slot;
	slot<K extends keyof NodeEventHandlerMap>(eventName: K, handler: NodeEventHandlerMap[K]): void;
	slot(eventName: string, handler: (this: void, ...args: any[]) => void): void;
}

export namespace LoveNode {
	export type Type = LoveNode;
}

interface LoveNodeClass {
	/** 使用 boot Lua 文件、.love 包或 ZIP 包创建 LoveNode。不带扩展名的相对路径也会尝试解析为 `<路径>.love`、`<路径>.zip` 或 `<路径>/main.lua`；加载失败时返回 undefined。 */
	(this: void, bootFile: string): LoveNode | undefined;
}

const loveNodeClass: LoveNodeClass;
export {loveNodeClass as LoveNode};

export const enum TypeName {
	Size = "Size",
	Vec2 = "Vec2",
	Vec3 = "Vec3",
	RenderStats3D = "RenderStats3D",
	Rect = "Rect",
	Color3 = "Color3",
	Color = "Color",
	Object = "Object",
	Action = "Action",
	Array = "Array",
	BlendFunc = "BlendFunc",
	Scheduler = "Scheduler",
	Dictionary = "Dictionary",
	Camera = "Camera",
	Camera2D = "Camera2D",
	CameraOtho = "CameraOtho",
	Camera3D = "Camera3D",
	Pass = "Pass",
	Effect = "Effect",
	SpriteEffect = "SpriteEffect",
	Node = "Node",
	Node3D = "Node3D",
	View3D = "View3D",
	Model3D = "Model3D",
	Body3D = "Body3D",
	BodyDef3D = "BodyDef3D",
	CharacterController3D = "CharacterController3D",
	Constraint3D = "Constraint3D",
	DirectionalLight3D = "DirectionalLight3D",
	FixtureDef3D = "FixtureDef3D",
	Material3D = "Material3D",
	Particle3D = "Particle3D",
	PhysicsWorld3D = "PhysicsWorld3D",
	PointLight3D = "PointLight3D",
	SpotLight3D = "SpotLight3D",
	Surface3D = "Surface3D",
	Trail3D = "Trail3D",
	Tween3D = "Tween3D",
	RenderTarget = "RenderTarget",
	Buffer = "Buffer",
	ClipNode = "ClipNode",
	Playable = "Playable",
	DragonBone = "DragonBone",
	Spine = "Spine",
	Model = "Model",
	DrawNode = "DrawNode",
	Entity = "Entity",
	Group = "Group",
	Texture2D = "Texture2D",
	Grid = "Grid",
	Sensor = "Sensor",
	BodyDef = "BodyDef",
	Body = "Body",
	PhysicsWorld = "PhysicsWorld",
	Joint = "Joint",
	MotorJoint = "MotorJoint",
	MoveJoint = "MoveJoint",
	Sprite = "Sprite",
	Label = "Label",
	Line = "Line",
	Menu = "Menu",
	QLearner = "QLearner",
	Particle = "Particle",
	SVG = "SVG",
	VGNode = "VGNode",
	AlignNode = "AlignNode",
	EffekNode = "EffekNode",
	TileNode = "TileNode",
	AudioBus = "AudioBus",
	AudioSource = "AudioSource",
}

export interface TypeMap {
	[TypeName.Size]: Size;
	[TypeName.Vec2]: Vec2;
	[TypeName.Vec3]: Vec3;
	[TypeName.RenderStats3D]: RenderStats3D;
	[TypeName.Rect]: Rect;
	[TypeName.Color3]: Color3;
	[TypeName.Color]: Color;
	[TypeName.Object]: Object;
	[TypeName.Action]: Action;
	[TypeName.Array]: Array;
	[TypeName.BlendFunc]: BlendFunc;
	[TypeName.Scheduler]: Scheduler;
	[TypeName.Dictionary]: Dictionary;
	[TypeName.Camera]: Camera;
	[TypeName.Camera2D]: Camera2D;
	[TypeName.CameraOtho]: CameraOtho;
	[TypeName.Camera3D]: Camera3D;
	[TypeName.Pass]: Pass;
	[TypeName.Effect]: Effect;
	[TypeName.SpriteEffect]: SpriteEffect;
	[TypeName.Node]: Node;
	[TypeName.Node3D]: Node3D;
	[TypeName.View3D]: View3D;
	[TypeName.Model3D]: Model3D;
	[TypeName.Body3D]: Body3D;
	[TypeName.BodyDef3D]: BodyDef3D;
	[TypeName.CharacterController3D]: CharacterController3D;
	[TypeName.Constraint3D]: Constraint3D;
	[TypeName.DirectionalLight3D]: DirectionalLight3D;
	[TypeName.FixtureDef3D]: FixtureDef3D;
	[TypeName.Material3D]: Material3D;
	[TypeName.Particle3D]: Particle3D;
	[TypeName.PhysicsWorld3D]: PhysicsWorld3D;
	[TypeName.PointLight3D]: PointLight3D;
	[TypeName.SpotLight3D]: SpotLight3D;
	[TypeName.Surface3D]: Surface3D;
	[TypeName.Trail3D]: Trail3D;
	[TypeName.Tween3D]: Tween3D;
	[TypeName.RenderTarget]: RenderTarget;
	[TypeName.Buffer]: Buffer;
	[TypeName.ClipNode]: ClipNode;
	[TypeName.Playable]: Playable;
	[TypeName.DragonBone]: DragonBone;
	[TypeName.Spine]: Spine;
	[TypeName.Model]: Model;
	[TypeName.DrawNode]: DrawNode;
	[TypeName.Entity]: Entity;
	[TypeName.Group]: Group;
	[TypeName.Texture2D]: Texture2D;
	[TypeName.Grid]: Grid;
	[TypeName.Sensor]: Sensor;
	[TypeName.BodyDef]: BodyDef;
	[TypeName.Body]: Body;
	[TypeName.PhysicsWorld]: PhysicsWorld;
	[TypeName.Joint]: Joint;
	[TypeName.MotorJoint]: MotorJoint;
	[TypeName.MoveJoint]: MoveJoint;
	[TypeName.Sprite]: Sprite;
	[TypeName.Label]: Label;
	[TypeName.Line]: Line;
	[TypeName.Menu]: Menu;
	[TypeName.QLearner]: QLearner;
	[TypeName.Particle]: Particle;
	[TypeName.SVG]: SVG;
	[TypeName.VGNode]: VGNode;
	[TypeName.AlignNode]: AlignNode;
	[TypeName.EffekNode]: EffekNode;
	[TypeName.TileNode]: TileNode;
	[TypeName.AudioBus]: AudioBus;
	[TypeName.AudioSource]: AudioSource;
}

/**
 * `tolua` 对象提供了在 C++ 和 Lua 之间进行接口交互的实用工具。
 */
export interface tolua {
	/**
	 * 返回 Lua 对象的 C++ 对象类型。
	 * @param item 要获取类型的 Lua 对象。
	 * @returns C++ 对象类型。
	 */
	type(this: void, item: any): string;

	/**
	 * 尝试将一个 Lua 对象转换为特定的 C++ 类型的对象。
	 * @param item 要转换的 Lua 对象。
	 * @param name C++ 类型对象的名称枚举。
	 * @returns 转换后的对象，如果转换失败则返回 `undefined`。
	 */
	cast<k extends TypeName>(this: void, item: any, name: k): TypeMap[typeof name] | undefined;

	/**
	 * 获取特定类名的类对象。
	 * @param className 要获取表格的类名。
	 * @returns 类表格，如果类不存在则返回 `undefined`。
	 */
	class(this: void, className: string): { [key: string | number]: any } | undefined;

	/**
	 * 为对象设置对等表。对等表是由 Lua userdata 引用的表，为该 userdata 对象提供自定义字段。
	 * @param obj 要设置对等表的对象。
	 * @param data 要用作对等表的表。
	 */
	setpeer(this: void, obj: Object, data: { [key: string | number]: any }): void;

	/**
	 * 获取对象的对等表。对等表是由 Lua userdata 引用的表，为该 userdata 对象提供自定义字段。
	 * @param obj 要获取对等表的对象。
	 * @returns 对等表，如果对象没有对等表则返回 `undefined`。
	 */
	getpeer(this: void, obj: Object): { [key: string | number]: any } | undefined;
}

export const tolua: tolua;

/**
 * 代表一个HTTP请求对象。
 */
interface Request {
	/** 服务端是否将此请求判定为本机请求。 */
	readonly localAccess: boolean;
	/** 包含请求头信息的表。 */
	headers: {string: string}
	/** 包含请求参数的表（例如 URL 查询参数）。 */
	params: {string: string}
	/** 请求的内容体。 */
	body: LuaTable | string
}

/**
 * 代表一个HTTP服务器，可以处理请求和传输文件。
 */
interface HttpServer {
	/**
	 * 服务器的本地IP地址。
	 */
	readonly localIP: string;
	/**
	 * WebSocket连接的数量。
	 */
	readonly wsConnectionCount: number;
	/**
	 * 服务器的根静态文件目录的路径。
	 */
	wwwPath: string
	/**
	 * 设置未匹配规则的静态资源所使用的默认 `Cache-Control` 响应头。
	 * 传入空字符串可不发送该响应头。包含换行符的值会被拒绝。
	 * @param cacheControl `Cache-Control` 响应头的值。
	 * @returns 配置是否有效并已应用。
	 */
	setStaticCacheControl(cacheControl: string): boolean;
	/**
	 * 添加一条静态资源缓存规则。请求路径按注册顺序与 ECMAScript 正则表达式进行完整匹配。
	 * 应在启动服务器前配置规则。
	 * @param pattern 用于匹配请求路径的 ECMAScript 正则表达式。
	 * @param cacheControl 匹配后使用的 `Cache-Control` 响应头；传入空字符串可不发送该响应头。
	 * @returns 正则和响应头有效时返回 `true`。
	 */
	addStaticCacheControl(pattern: string, cacheControl: string): boolean;
	/**
	 * 清除所有静态资源缓存规则，不改变默认 `Cache-Control` 配置。
	 */
	clearStaticCacheControls(): void;
	/**
	 * 在指定端口上启动HTTP服务器。
	 * @param port 要启动服务器的端口号。
	 * @returns 一个布尔值，表示服务器是否成功启动。
	 */
	start(port: number): boolean;
	/**
	 * 在指定端口上启动WebSocket服务器。
	 * @param port 要启动服务器的端口号。
	 * @returns 一个布尔值，表示服务器是否成功启动。
	 */
	startWS(port: number): boolean;
	/**
	 * 注册一个处理函数，用于处理GET请求。
	 * @param pattern 要匹配的URL模式。
	 * @param handler 匹配模式时要调用的处理函数。
	 * 函数可以返回一个 LuaTable 并自动序列化为 JSON，或返回字符串作为纯文本响应。
	 */
	get(
		pattern: string,
		handler: (this: void, req: Request) => LuaTable | string
	): void;
	/**
	 * 注册一个处理函数，用于处理POST请求。
	 * @param pattern 要匹配的URL模式。
	 * @param handler 匹配模式时要调用的处理函数。函数应返回一个包含可以序列化为JSON的响应数据的字典。
	 */
	post(
		pattern: string,
		handler: (this: void, req: Request) => LuaTable
	): void;
	/**
	 * 注册一个处理函数，用于在协程中处理POST请求。
	 * @param pattern 要匹配的URL模式。
	 * @param handler 匹配模式时要调用的处理函数。函数应返回一个包含可以序列化为JSON的响应数据的字典。并且函数将在协程中运行。
	 */
	postSchedule(
		pattern: string,
		handler: (this: void, req: Request) => LuaTable
	): void;
	/**
	 * 注册一个处理函数，用于处理文件上传的多部分POST请求。
	 * @param pattern 要匹配的URL模式。
	 * @param acceptHandler 匹配模式时要调用的处理函数。函数应返回要将文件保存为的文件名，或者返回 `undefined` 来拒绝文件。
	 * @param doneHandler 匹配模式时要调用的处理函数。函数应返回 `true` 来接受文件，或者返回 `false` 来拒绝文件。
	 */
	upload(
		pattern: string,
		acceptHandler: (this: void, req: Request, filename: string) => string | undefined,
		doneHandler: (this: void, req: Request, filename: string) => boolean
	): void;
	/**
	 * 停止服务器，包括已启动的HTTP服务器和WebSocket服务器。
	 */
	stop(): void;
}

const httpServer: HttpServer;
export {httpServer as HttpServer};

/**
 * 代表一个HTTP客户端。
 */
interface HttpClient {
	/**
	 * 发起非阻塞的 POST 请求，并发送 JSON 请求体。
	 * @param url 要发送请求的URL。
	 * @param json 要发送的JSON文本。
	 * @param timeout [可选] 请求的超时时间（以秒为单位）。默认为5。
	 * @param callback 请求完成时调用。参数为响应文本；如果请求失败或被取消则为 `undefined`。
	 * @returns 请求句柄。如果请求无法发起则返回 `0`。
	 */
	post(url: string, json: string, timeout: number | undefined, callback: (this: void, data: string | undefined) => void): number;
	/**
	 * 发起带自定义请求头和 JSON 请求体的非阻塞 POST 请求。
	 * @param url 要发送请求的URL。
	 * @param headers 要发送的请求头。每个头部应该以 "name: value" 的格式。
	 * @param json 要发送的JSON文本。
	 * @param timeout [可选] 请求的超时时间（以秒为单位）。默认为5。
	 * @param callback 请求完成时调用。参数为响应文本；如果请求失败或被取消则为 `undefined`。
	 * @returns 请求句柄。如果请求无法发起则返回 `0`。
	 */
	post(url: string, headers: string[], json: string, timeout: number | undefined, callback: (this: void, data: string | undefined) => void): number;
	/**
	 * 发起带自定义请求头和 JSON 请求体的非阻塞 POST 请求，并可在完成前按块处理响应内容。
	 * @param url 要发送请求的URL。
	 * @param headers 要发送的请求头。每个头部应该以 "name: value" 的格式。
	 * @param json 要发送的JSON文本。
	 * @param timeout [可选] 请求的超时时间（以秒为单位）。默认为5。
	 * @param partCallback [可选] 当收到部分响应内容时调用。返回 `true` 可提前停止并取消请求。
	 * @param callback 请求完成时调用。未传入分块回调且请求成功时，参数为响应正文。流式请求成功时，参数为空字符串。失败或取消时，参数为 `undefined`。
	 * @returns 请求句柄。如果请求无法发起则返回 `0`。
	 */
	post(url: string, headers: string[], json: string, timeout: number | undefined, partCallback: ((this: void, data: string) => boolean) | undefined, callback: (this: void, data: string | undefined) => void): number;
	/**
	 * 发送带 JSON 请求体的 POST 请求，并等待响应文本返回。
	 * @param url 要发送请求的URL。
	 * @param json 要发送的JSON文本。
	 * @param timeout [可选] 请求的超时时间（以秒为单位）。默认为5。
	 * @returns 响应文本，如果请求失败则返回 `undefined`。
	 */
	postAsync(url: string, json: string, timeout?: number): string | undefined;
	/**
	 * 发送带自定义请求头和 JSON 请求体的 POST 请求，并可在完成前按块处理响应内容。
	 * @param url 要发送请求的URL。
	 * @param headers 要发送的请求头。每个头部应该以 "name: value" 的格式。
	 * @param json 要发送的JSON文本。
	 * @param timeout [可选] 请求的超时时间（以秒为单位）。默认为5。
	 * @param partCallback [可选] 当收到部分响应内容时调用。返回 `true` 可提前停止并取消请求。
	 * @returns 成功时返回响应正文。如果传入了分块回调，成功时返回空字符串。失败或取消时返回 `undefined`。
	 */
	postAsync(url: string, headers: string[], json: string, timeout?: number, partCallback?: (this: void, data: string) => boolean): string | undefined;
	/**
	 * 发起非阻塞的 GET 请求。
	 * @param url 要发送请求的URL。
	 * @param timeout [可选] 请求的超时时间（以秒为单位）。默认为5。
	 * @param callback 请求完成时调用。参数为响应文本；如果请求失败或被取消则为 `undefined`。
	 * @returns 请求句柄。如果请求无法发起则返回 `0`。
	 */
	get(url: string, timeout: number | undefined, callback: (this: void, data: string | undefined) => void): number;
	/**
	 * 发送 GET 请求，并等待响应文本返回。
	 * @param url 要发送请求的URL。
	 * @param timeout [可选] 请求的超时时间（以秒为单位）。默认为5。
	 * @returns 响应文本，如果请求失败则返回 `undefined`。
	 */
	getAsync(url: string, timeout?: number): string | undefined;
	/**
	 * 发起非阻塞的文件下载。
	 * 相对写入目标优先使用搜索路径或资源路径的命中结果，未命中时使用 writablePath。
	 * @param url 需要下载的文件的URL。
	 * @param fullPath 下载文件应保存的完整路径。
	 * @param timeout [可选] 下载的超时时间（以秒为单位）。默认为30。
	 * @param progress [可选] 用于报告下载进度，接收 `interrupted`、`current` 和 `total`。返回 `true` 可取消下载。
	 * @returns 请求句柄。如果请求无法发起则返回 `0`。
	 */
	download(url: string, fullPath: string, timeout?: number, progress?: (this: void, interrupted: boolean, current: number, total: number) => boolean): number;
	/**
	 * 下载文件并等待完成。该方法必须在协程或线程中调用。
	 * 相对写入目标优先使用搜索路径或资源路径的命中结果，未命中时使用 writablePath。
	 * @param url 需要下载的文件的URL。
	 * @param fullPath 下载文件应保存的完整路径。
	 * @param timeout [可选] 下载的超时时间（以秒为单位）。默认为30。
	 * @param progress [可选] 用于报告下载进度，接收 `current` 和 `total` 字节数。返回 `true` 可取消下载。
	 * @returns 如果下载成功完成则返回 `true`，否则返回 `false`。
	 */
	downloadAsync(url: string, fullPath: string, timeout?: number, progress?: (this: void, current: number, total: number) => boolean): boolean;
	/**
	 * 请求取消一个正在进行中的请求。
	 * @param requestId 由 `post`、`get` 或 `download` 返回的请求句柄。
	 * @returns 如果找到了请求并已发起取消，则返回 `true`。
	 */
	cancel(requestId: number): boolean;
	/**
	 * 检查请求是否仍在进行中。
	 * @param requestId 由 `post`、`get` 或 `download` 返回的请求句柄。
	 * @returns 如果请求仍在运行，则返回 `true`。
	 */
	isRequestActive(requestId: number): boolean;
}

const httpClient: HttpClient;
export {httpClient as HttpClient};

/**
 * Dora 的 JSON 库。
 */
interface json {
	/**
	 * 解析指定的 JSON 文本并返回相应的对象。
	 * @param json 要解析的 JSON 文本。
	 * @param maxDepth 解析的最大深度（默认是 128）。
	 * @param allowcomments 是否允许注释（默认是 false）。
	 * @returns 表示 JSON 数据的对象，如果文本不是有效的 JSON，则返回 undefined 和错误消息。
	 */
	decode(this: void, json: string, maxDepth?: number, allowcomments?: boolean): LuaMultiReturn<[Record<string, any>, undefined]> | LuaMultiReturn<[any[], undefined]> | LuaMultiReturn<[undefined, string]>;
	/**
	 * 将指定的对象转换为 JSON 文本。
	 * @param obj 要转换的对象。
	 * @param format 是否格式化 JSON 文本（默认为 false）。
	 * @param empty_as_array 是否将空表转换为数组（默认为 false）。
	 * @param num_as_str 是否将数字转换为字符串（默认为 false）。
	 * @param maxdepth 转换的最大深度（默认为 128）。
	 * @returns 表示对象的 JSON 文本，如果对象无法转换，则返回 undefined 和错误消息。
	 */
	encode(this: void, obj: object, format?: boolean, empty_as_array?: boolean, num_as_str?: boolean, maxdepth?: number): LuaMultiReturn<[string, undefined]> | LuaMultiReturn<[undefined, string]>;
	/**
	 * 表示 JSON null 值。
	 */
	["null"]: BasicType<"JsonNull">;
}

const jsn: json;
export {jsn as json};

/**
 * 一个提供 WASM 相关功能的接口。
 */
interface Wasm {
	/**
	 * 加载并执行一个主 WASM 模块文件 (例如 init.wasm)。
	 * @param filename 主 WASM 模块文件的名称。
	 */
	executeMainFile(filename: string): void;
	/**
	 * 异步加载并执行一个主 WASM 模块文件 (例如 init.wasm)。
	 * @param filename 主 WASM 模块文件的名称。
	 * @returns 是否成功执行主 WASM 模块文件。
	 */
	executeMainFileAsync(filename: string): boolean;
	/**
	 * 从 Wa-lang 项目异步构建一个 WASM 模块文件 (例如 init.wasm)。
	 * @param fullPath Wa-lang 项目的完整路径。
	 * @returns 构建 WASM 模块文件的结果。
	 * @example
	 * ```
	 * thread(() => {
	 * 	const result = Wasm.buildWaAsync("/path/to/wa-lang/project/");
	 * 	if (result === "") {
	 * 		print("Built successfully!")
	 * 	} else {
	 * 		print("Failed to build, due to " + result)
	 * 	}
	 * });
	 * ```
	 */
	buildWaAsync(fullPath: string): boolean;
	/**
	 * 异步格式化一个 Wa-lang 代码文件。
	 * @param fullPath Wa-lang 代码文件的完整路径。
	 * @returns 格式化 Wa-lang 代码文件的结果。
	 * @example
	 * ```
	 * thread(() => {
	 * 	const result = Wasm.formatWaAsync("/path/to/wa-lang/code/file.wa");
	 * 	if (result === "") {
	 * 		print("Failed to format")
	 * 	} else {
	 * 		print("Formated code:" + result)
	 * 	}
	 * });
	 * ```
	 */
	formatWaAsync(fullPath: string): boolean;
	/**
	 * 清除正在运行的 WASM 模块并停止相关 WASM 运行时。
	 */
	clear(): void;
}

const wasm: Wasm;
export {wasm as Wasm};

type GitJobState = "queued" | "running" | "done" | "error" | "canceled";
type GitKind = "init" | "clone" | "ls-remote" | "status" | "diff" | "add" | "rm" | "commit" | "pull" | "fetch" | "push" | "log" | "checkout" | "reset" | "restore" | "clean" | "branch" | "tag" | "remote" | "mv" | "verify-resource" | "verify-update" | "verify-update-package";
type GitRefKind = "head" | "branch" | "tag" | "remote" | "ref";
type GitDiffMode = "diff" | "empty" | "binary" | "large";

interface GitHashData {
	head: string;
	ref: string;
	lfs?: GitLFSData;
}

interface GitLFSData {
	objects: number;
	downloaded?: number;
	uploaded?: number;
	hydrated?: boolean;
}

interface GitCloneData {
	path: string;
	head?: string;
	ref?: string;
	lfs?: GitLFSData;
}

interface GitInitData {
	path: string;
	bare: boolean;
	ref?: string;
}

interface GitRemoteRef {
	name: string;
	type: GitRefKind;
	hash?: string;
	target?: string;
}

interface GitLsRemoteData {
	url: string;
	refs: GitRemoteRef[];
}

interface GitFileStatus {
	path: string;
	staging: string;
	worktree: string;
}

interface GitWorktreeStatusData {
	clean: boolean;
	files: GitFileStatus[];
}

interface GitDiffData {
	path: string;
	staged?: boolean;
	commit?: string;
	mode: GitDiffMode;
	oldText?: string;
	newText?: string;
	binary?: boolean;
	oldSize?: number;
	newSize?: number;
	message?: string;
}

interface GitPathsData {
	paths: string[];
	lfs?: string[];
}

interface GitCommitData {
	commit: string;
}

interface GitUpToDateData {
	upToDate?: boolean;
	lfs?: GitLFSData;
	upstream?: GitUpstreamData;
}

interface GitUpstreamData {
	branch: string;
	remote: string;
	merge: string;
}

interface GitChangedFile {
	path: string;
	status: string;
}

interface GitLogCommit {
	hash: string;
	message: string;
	author: string;
	email: string;
	when: string;
	files: GitChangedFile[];
}

interface GitLogData {
	commits: GitLogCommit[];
}

interface GitRestoreData {
	paths: string[];
	staged: boolean;
	worktree: boolean;
	lfs?: GitLFSData;
}

interface GitBranchInfo {
	name: string;
	hash: string;
	current?: boolean;
	remote?: string;
}

interface GitBranchData {
	branch: string;
	hash?: string;
	deleted?: boolean;
	unborn?: boolean;
}

interface GitBranchListData {
	branches: GitBranchInfo[];
	current: string;
}

interface GitTagInfo {
	name: string;
	hash: string;
	ref: string;
}

interface GitTagData {
	tag: string;
	hash?: string;
	annotated?: boolean;
	deleted?: boolean;
}

interface GitTagListData {
	tags: GitTagInfo[];
}

interface GitRemoteInfo {
	name: string;
	urls: string[];
}

interface GitRemoteData {
	remote: string;
	urls?: string[];
	removed?: boolean;
}

interface GitRemoteListData {
	remotes: GitRemoteInfo[];
}

interface GitMoveData {
	from: string;
	to: string;
	hash: string;
	lfs?: string[];
}

interface GitCheckoutData {
	head?: string;
	ref?: string;
	lfs?: GitLFSData;
	branch?: string;
	unborn?: boolean;
}

interface GitVerifyUpdateData {
	commit: string;
	previous?: string;
	descendant: boolean;
	signer: string;
}

interface GitVerifyResourceData {
	commit: string;
	files: number;
}

interface GitVerifyUpdatePackageData {
	path: string;
	size: number;
	sha256: string;
}

type GitResultData = GitHashData | GitCloneData | GitInitData | GitLsRemoteData | GitWorktreeStatusData | GitDiffData | GitPathsData | GitCommitData | GitUpToDateData | GitLogData | GitRestoreData | GitBranchData | GitBranchListData | GitTagData | GitTagListData | GitRemoteData | GitRemoteListData | GitMoveData | GitCheckoutData | GitVerifyUpdateData | GitVerifyResourceData | GitVerifyUpdatePackageData;

interface GitStatusBase {
	id: number;
	state: GitJobState;
	kind: GitKind;
	repoPath: string;
	startedAt?: string;
	endedAt?: string;
	progress: number;
	message?: string;
	error?: string;
}

interface GitQueuedStatus extends GitStatusBase { state: "queued"; data?: undefined; }
interface GitRunningStatus extends GitStatusBase { state: "running"; data?: undefined; }
interface GitErrorStatus extends GitStatusBase { state: "error"; data?: { retryable: true } | null; }
interface GitCanceledStatus extends GitStatusBase { state: "canceled"; data?: undefined; }

interface GitDoneStatusBase extends GitStatusBase {
	state: "done";
	error?: undefined;
}

interface GitInitStatus extends GitDoneStatusBase { kind: "init"; data: GitInitData; }
interface GitCloneStatus extends GitDoneStatusBase { kind: "clone"; data: GitCloneData; }
interface GitLsRemoteStatus extends GitDoneStatusBase { kind: "ls-remote"; data: GitLsRemoteData; }
interface GitWorktreeStatus extends GitDoneStatusBase { kind: "status"; data: GitWorktreeStatusData; }
interface GitDiffStatus extends GitDoneStatusBase { kind: "diff"; data: GitDiffData; }
interface GitAddStatus extends GitDoneStatusBase { kind: "add"; data: GitPathsData; }
interface GitRmStatus extends GitDoneStatusBase { kind: "rm"; data: GitPathsData; }
interface GitCommitStatus extends GitDoneStatusBase { kind: "commit"; data: GitCommitData; }
interface GitPullStatus extends GitDoneStatusBase { kind: "pull"; data: GitUpToDateData; }
interface GitFetchStatus extends GitDoneStatusBase { kind: "fetch"; data: GitUpToDateData; }
interface GitPushStatus extends GitDoneStatusBase { kind: "push"; data: GitUpToDateData; }
interface GitLogStatus extends GitDoneStatusBase { kind: "log"; data: GitLogData; }
interface GitCheckoutStatus extends GitDoneStatusBase { kind: "checkout"; data: GitCheckoutData; }
interface GitResetStatus extends GitDoneStatusBase { kind: "reset"; data: GitHashData; }
interface GitRestoreStatus extends GitDoneStatusBase { kind: "restore"; data: GitRestoreData; }
interface GitCleanStatus extends GitDoneStatusBase { kind: "clean"; data?: undefined; }
interface GitBranchStatus extends GitDoneStatusBase { kind: "branch"; data: GitBranchData | GitBranchListData; }
interface GitTagStatus extends GitDoneStatusBase { kind: "tag"; data: GitTagData | GitTagListData; }
interface GitRemoteStatus extends GitDoneStatusBase { kind: "remote"; data: GitRemoteData | GitRemoteListData; }
interface GitMoveStatus extends GitDoneStatusBase { kind: "mv"; data: GitMoveData; }
interface GitVerifyResourceStatus extends GitDoneStatusBase { kind: "verify-resource"; data: GitVerifyResourceData; }
interface GitVerifyUpdateStatus extends GitDoneStatusBase { kind: "verify-update"; data: GitVerifyUpdateData; }
interface GitVerifyUpdatePackageStatus extends GitDoneStatusBase { kind: "verify-update-package"; data: GitVerifyUpdatePackageData; }

type GitDoneStatus = GitInitStatus | GitCloneStatus | GitLsRemoteStatus | GitWorktreeStatus | GitDiffStatus | GitAddStatus | GitRmStatus | GitCommitStatus | GitPullStatus | GitFetchStatus | GitPushStatus | GitLogStatus | GitCheckoutStatus | GitResetStatus | GitRestoreStatus | GitCleanStatus | GitBranchStatus | GitTagStatus | GitRemoteStatus | GitMoveStatus | GitVerifyResourceStatus | GitVerifyUpdateStatus | GitVerifyUpdatePackageStatus;
type GitStatus = GitQueuedStatus | GitRunningStatus | GitErrorStatus | GitCanceledStatus | GitDoneStatus;

/**
 * 一个提供 Git 命令功能的接口。
 */
interface Git {
	/** 检查不含 . 或 .. 分段的绝对路径解析后是否位于可写目录或资源目录内，包含现有符号链接的解析；允许尚未创建的子目录。 */
	isRepoPathAllowed(repoPath: string): boolean;
	/**
	 * 运行支持的 Git 命令，并自动轮询状态。
	 *
	 * 命令可以带 `git ` 前缀。不支持 shell 语法，也不支持 `git -C`；
	 * 请通过 `repoPath` 传入工作仓库路径。包含空格的参数可用单引号或双引号包裹。
	 * clone 时 `repoPath` 是父目录，可选 `dir` 参数是新建仓库文件夹名；
	 * 省略 `dir` 时会从 URL 推导文件夹名。
	 *
	 * 使用 Git LFS 的仓库会被透明处理：add 和 status 遵循 `filter=lfs`
	 * 属性；clone、pull、checkout、hard reset 和 restore 会下载并展开
	 * LFS 对象；fetch 会下载 LFS 对象；push 会先上传 LFS 对象再更新 Git 引用。
	 *
	 * 支持的命令：
	 * - `init [--bare]`
	 * - `clone <url> [dir] [-b|--branch <name>] [--depth <n>]`
	 * - `ls-remote <url>`
	 * - `status`
	 * - `diff [--cached|--staged] [--] <path>`
	 * - `diff <40位commit哈希> -- <path>`
	 * - `add <path...>`、`add .`、`add -A|--all`
	 * - `rm <path...>`
	 * - `commit -m|--message <msg> [-a|--all] [--allow-empty] [--amend] [--author-name <name>] [--author-email <email>]`
	 * - `pull [remote] [branch] [-f|--force]`
	 * - `fetch [remote] [-f|--force] [-p|--prune] [--depth <n>]`
	 * - `push [remote] [branch] [-f|--force] [-u|--set-upstream]`
	 * - `log [-n|--limit <n>] [-- <path>]`
	 * - `checkout [-f|--force] <branch或40位commit哈希>`
	 * - `checkout [-f|--force] -b <branch> [start-point]`
	 * - `reset [--soft|--mixed|--hard] <40位commit哈希> [--confirm]`
	 * - `restore [--staged] [--worktree] <path...>`
	 * - `clean -f|--force`
	 * - `branch`、`branch <name>`、`branch -d <name>`
	 * - `tag`、`tag <name>`、`tag -a <name> -m <msg>`、`tag -d <name>`
	 * - `remote`、`remote -v`、`remote add <name> <url>`、`remote set-url <name> <url>`、`remote remove <name>`
	 * - `mv <from> <to>`（仅支持单文件）
	 * - `verify-resource [40位提交哈希]`（省略哈希时检查 HEAD）
	 * - `verify-update <40位提交哈希> [上次可信提交哈希]`
	 * - `verify-update-package <路径> <sha256> <文件大小>`
	 *
	 * 文件路径均相对于 `repoPath`。pull、fetch 和 push 默认使用 `origin`；
	 * 省略分支时使用当前分支。`reset --hard` 必须带 `--confirm`。
	 * `push -u|--set-upstream` 会在推送成功后更新本地分支配置。
	 *
	 * `optionsJSON` 是可选参数，目前支持给 clone、ls-remote、fetch、pull 和 push
	 * 及其自动触发的 LFS 传输提供认证信息：
	 * - `{"auth":{"type":"basic","username":"user","password":"pass"}}`
	 * - `{"auth":{"type":"token","token":"access-token","username":"token"}}`
	 * token 认证的 `username` 可省略，默认值为 `"token"`。仅当 LFS URL 与
	 * Git 远程地址同 host 时，自动 LFS 请求才会复用认证信息；LFS 服务端
	 * 返回的 action 专用认证请求头优先。
	 *
	 * @param repoPath 仓库路径。clone 时该路径是父目录。
	 * @param command Git 命令字符串。
	 * @param callback 接收已解码 GitStatus 表的回调函数。
	 * @param optionsJSON 可选的 JSON 配置。
	 * @returns 用于取消任务的 Git 命令句柄。
	 */
	run(repoPath: string, command: string, callback: (this: void, status: GitStatus) => void, optionsJSON?: string): number;
	/**
	 * 取消 Git 任务。
	 * 对 run 返回的句柄调用时，也会释放 Git 任务。
	 * @param jobId Git 任务 ID。
	 */
	cancel(jobId: number): boolean;
}

const git: Git;
export {git as Git};

/**
 * 使用RGBA颜色通道值创建一个新的`Color`对象。
 * @param r 红色通道值（0-255）。
 * @param g 绿色通道值（0-255）。
 * @param b 蓝色通道值（0-255）。
 * @param a 透明通道值（0-1）。
 * @returns 新的`Color`对象。
 */
export function rgba(this: void, r: number, g: number, b: number, a: number): Color;

export namespace FrameRecorder {
	export interface Options {
		width: number;
		height: number;
		frames: number;
		fps?: number;
		start?: number;
		queue?: number;
		format?: "RGBA8" | "RGBA16F" | "RG11B10F";
		readableDepth?: boolean;
		sample: (this: void, index: number, seconds: number, target: RenderTarget) => void;
		/** 按帧号接收二进制像素数据。返回 false 可在当前帧后停止。 */
		onFrame: (this: void, index: number, seconds: number, bytes: string) => boolean | void;
	}
	/** 在 Dora 协程中按固定时间采样，返回已交付的帧数。 */
	export function capture(this: void, options: Options): number;
}

// @native-device-io
export namespace Crypto {
	export function hmacSha256(this: void, key: string, bytes: string): string;
}

export namespace Capture {
	export interface AudioSession {
		read(): LuaMultiReturn<["opening" | "recording" | "error" | "closed", string?]>;
		close(): void;
	}
	export function audioDevices(this: void): string[];
	export function openAudio(this: void, sampleRate?: number, channels?: 1 | 2, name?: string): AudioSession;
	export interface Device { id: number; name: string; position: "front" | "back" | "unknown" }
	export function videoDevices(this: void): LuaMultiReturn<[Device[]] | [undefined, string]>;
	export interface VideoSession {
		read(): LuaMultiReturn<[string, number, number, number] | [undefined, string, undefined?, undefined?]>;
		close(): void;
	}
	export function openVideo(this: void, selector?: "default" | "front" | "back" | number): LuaMultiReturn<[VideoSession | undefined, string?]>;
}

export namespace MotionSensor {
	export interface Session {
		read(): LuaMultiReturn<[number, number, number, number] | [undefined, string, undefined?, undefined?]>;
		close(): void;
	}
	export function open(this: void, kind: "accelerometer" | "gyroscope"): LuaMultiReturn<[Session | undefined, string?]>;
}

export namespace Codec {
	export function encodeJpeg(this: void, rgba: string, width: number, height: number): string | undefined;
	export function encodeJpeg(this: void, rgba: string, width: number, height: number, done: (this: void, jpeg: string | undefined) => void): void;
	export function decodeImage(this: void, png: string, done: (this: void, texture: Texture2D.Type | undefined) => void): void;
	export function decodeQR(this: void, pixels: string, width: number, height: number): string | undefined;
	export function decodeQR(this: void, pixels: string, width: number, height: number, done: (this: void, payload: string | undefined) => void): void;
}
// @end-native-device-io

} // module "Dora"

declare module "PostProcess3D" {
	interface Options {
		/** 根据帧耗时调节分辨率，默认关闭。 */
		dynamic?: boolean;
		/** 目标帧率为 10–240，默认 60。 */
		targetFPS?: number;
		/** 初始线性倍率，默认 1。 */
		scale?: number;
		/** 倍率下限，默认 0.5。 */
		minScale?: number;
		/** 倍率上限，默认 1。 */
		maxScale?: number;
		/** 场景宽度上限，默认 3840 像素。 */
		maxWidth?: number;
		/** 场景高度上限，默认 2160 像素。 */
		maxHeight?: number;
		/** 请求线性 HDR，默认开启。 */
		hdr?: boolean;
		/** 默认使用 Director.clearColor。 */
		clearColor?: import("Dora").Color.Type;
		/** 在泛光前依次执行的场景分辨率特效。 */
		passes?: import("Dora").SpriteEffect.Type[];
		/** 曝光倍率，默认 1。 */
		exposure?: number;
		/** 泛光强度，设为 0 可停用两个泛光缓冲区。 */
		bloom?: number;
		/** 泛光阈值，默认 0.8。 */
		threshold?: number;
		/** 透视对焦距离，单位为场景单位，默认 1。 */
		focus?: number;
		/** 最大模糊半径为 0–32 个输出像素，默认 0。 */
		aperture?: number;
	}
	interface Resolution {
		readonly scale: number;
		readonly dynamic: boolean;
		setDynamic(enabled: boolean): void;
		/** 手动设置倍率，限制在指定范围内并暂停自动调整。 */
		setScale(value: number): void;
		/** 传入实际帧耗时，单位为秒。挂接的后处理链会自动采样。 */
		sample(seconds: number): number;
		/** 保持宽高比，将缩放后的缓冲区尺寸限制在像素上限内。 */
		size(width: number, height: number): LuaMultiReturn<[number, number]>;
	}
	interface Pipeline {
		readonly resolution: Resolution;
		readonly width: number;
		readonly height: number;
		readonly hdr: boolean;
		readonly readableDepth: boolean;
		readonly disposed: boolean;
		readonly error?: string;
		exposure: number;
		bloom: number;
		threshold: number;
		focus: number;
		aperture: number;
		dispose(): void;
	}
	interface Offscreen extends Pipeline {
		render(output: import("Dora").RenderTarget.Type): void;
	}
	/** @noSelf */
	interface PostProcess3D {
		resolution(options?: Options): Resolution;
		/** 每个视图只能连接一条后处理链。释放时还原可见性和 HDR 模式。 */
		attach(view: import("Dora").View3D.Type, camera: import("Dora").Camera.Type, options?: Options): Pipeline;
		/** 使用独立的目标缓冲区渲染，保留当前显示的相机和视图状态。 */
		offscreen(view: import("Dora").View3D.Type, camera: import("Dora").Camera.Type, options?: Options): Offscreen;
	}
	const post: PostProcess3D;
	export = post;
}

declare module "Cine3D" {
	type Scalar = number | ((this: void, t: number) => number);
	type Vector = number[] | ((this: void, t: number) => number[]);
	type Mode = "smooth" | "linear" | "step";
	type Rig = (this: void, t: number) => string | undefined;
	interface Layer {
		first: number;
		last: number;
		fade?: number;
		weight?: Scalar;
		mask?: (Scalar | undefined)[];
		sample: (this: void, age: number, t: number) => (number[] | undefined)[];
	}
	interface Goal {
		/** 从零开始的骨骼索引。 */
		joint: number;
		target: Vector;
		pole: Vector;
		weight?: Scalar;
	}
	interface Binding {
		/** 从 1 开始的浮点分量位置。 */
		slot: number;
		keys: number[][];
		op?: "set" | "add" | "multiply";
		mode?: Mode;
	}
	interface Cut {
		id: number;
		start: number;
		duration: number;
		keys: number[][];
		mode?: Mode;
		blend?: number;
	}
	interface Camera {
		id: number;
		view: number[];
		seconds: number;
		duration: number;
		fov: number;
		focus: number;
	}
	interface PerformanceTrack {
		/** 用成对的演出秒数和局部秒数定义时间映射。默认跟随演出时钟。 */
		map?: number[][];
		mode?: Mode;
		sample: (this: void, localTime: number, time: number) => void;
	}
	interface AudioClip {
		/** 独占的已停止音源，创建时设置 autoRemove=false。 */
		source: import("Dora").AudioSource.Type;
		start?: number;
		/** 演出时钟中的结束秒数，不含结束点。默认为演出时长。 */
		finish?: number;
		offset?: number;
		/** 每行是演出秒数和线性增益，增益范围为 0 到 1。 */
		gain?: number[][];
	}
	interface TransportOptions {
		duration: number;
		/** 逐帧控制与帧索引的帧率，默认为 60。 */
		fps?: number;
		tracks?: PerformanceTrack[];
		audio?: AudioClip[];
		/** 以首条音轨为参考，限制每次校时的幅度。默认为 true。 */
		syncAudio?: boolean;
		/** 按演出时间升序排列。同一时刻按数组顺序触发。 */
		events?: {time: number; name: string}[];
		onEvent?: (this: void, name: string, time: number) => void;
	}
	/** @noSelf */
	interface Transport {
		readonly duration: number;
		readonly fps: number;
		readonly time: number;
		readonly frame: number;
		readonly paused: boolean;
		readonly ended: boolean;
		readonly muted: boolean;
		play(): void;
		pause(): void;
		stop(): void;
		replay(): void;
		setMuted(muted: boolean): void;
		update(dt: number): void;
		/** 只采样画面轨道，保持播放位置，不触发事件。 */
		sample(seconds: number): void;
		/** 定位时跳过事件。暂停期间只在恢复时定位一次音频。 */
		seek(seconds: number): void;
		/** 暂停后按正负帧数前进或后退。默认前进一帧。 */
		step(frames?: number): void;
	}
	/** @noSelf */
	interface Cine3D {
		/** 创建暂停的多轨演出时钟。用 update(dt) 驱动，单位为秒。 */
		transport(options: TransportOptions): Transport;
		mixer(count: number, layers: Layer[]): Rig;
		rig(count: number, layers?: Layer[], goals?: Goal[]): Rig;
		rigs(list: Rig[]): (this: void, t: number, tail?: string) => string;
		material(bindings: Binding[]): (this: void, t: number, base: number[], out?: number[]) => number[];
		director(cuts: Cut[], fps: number, offset?: number): (this: void, frame: number) => Camera | undefined;
		/** 每行首项为时间，后面为数量相同的数值通道。 */
		track(keys: number[][], mode?: Mode): (this: void, t: number, out?: number[]) => number[];
		/** 列主序右手坐标系视图矩阵，横滚角使用弧度。 */
		lookAt(x: number, y: number, z: number, aimX: number, aimY: number, aimZ: number, roll?: number, out?: number[]): number[];
		depth(view: number[], x: number, y: number, z: number): number;
		/** 每行依次为镜头编号、开始时间和持续时间，时间单位为秒。 */
		timeline(cuts: number[][], fps: number, offset?: number): {
			marks: {id: number; first: number}[];
			shot: (this: void, frame: number) => LuaMultiReturn<[number, number, number, number]> | undefined;
		};
	}
	const cine: Cine3D;
	export = cine;
}

/**
 * 检查并以格式化方式打印输入参数值的内部信息。
 * @param args 要检查的参数。
 */
declare function p(this: void, ...args: any[]): void;
