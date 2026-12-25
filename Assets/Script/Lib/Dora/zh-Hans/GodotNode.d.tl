local Sprite = require("Sprite").Type
local Size = require("Size").Type

-- 将 Godot 项目离屏画面显示为 Dora Sprite，启动异步完成。
local record GodotNode

    -- 继承自 `Sprite`。纹理随 Godot 渲染的每一帧更新。
    embed Sprite

    -- 解析后的 Godot 工程目录或导出的 `.pck` 文件路径。
    const projectPath: string

    -- 请求加载的场景路径。空字符串表示使用工程的主场景。
    const sceneFile: string

    -- 最近一次启动或运行错误。空字符串表示尚未报告错误。
    const lastError: string

    -- Godot 工程是否已完成异步启动并处于活动状态。
    const running: boolean

    -- Godot 场景树被请求进入的暂停状态。
    const paused: boolean

    -- Godot 工程是否已成功卸载。
    const unloaded: boolean

    -- 移除节点并异步卸载 Godot 工程。创建下一个 GodotNode 前，须等待回调确认卸载成功。
    -- @param callback (function) 在 Dora 逻辑线程上返回 `ok`，失败时同时返回错误信息。
    unloadAsync: function(self: GodotNode, callback: function(ok: boolean, error: string))

    -- 当前输出分辨率，单位为像素。分辨率调整生效后更新。
    const viewportSize: Size

    -- 异步暂停 Godot 场景树。渲染以及配置为暂停时仍处理的节点会继续运行。
    pause: function(self: GodotNode)

    -- 异步恢复 Godot 场景树的处理。
    resume: function(self: GodotNode)

    -- 重新加载同一工程中的场景，保留 Autoload。
    -- @param sceneFile (string) 可选的 `res://` 场景路径。省略或传入空字符串时重新加载当前场景。
    -- @return (boolean) 请求是否已受理。通过 `lastError` 查看异步错误。
    restart: function(self: GodotNode, sceneFile?: string): boolean

    -- 请求调整输出分辨率并保留当前场景。若只需让画面适应屏幕，可使用继承自 Sprite 的变换按原分辨率缩放显示。
    -- @param width (integer) 输出宽度，单位为像素，范围为 1 至 8192。
    -- @param height (integer) 输出高度，单位为像素，范围为 1 至 8192。
    -- @return (boolean) 请求是否已受理。通过 `viewportSize` 查看实际生效的尺寸，通过 `lastError` 查看异步错误。
    resizeViewport: function(self: GodotNode, width: integer, height: integer): boolean

    -- 向 Godot 发送鼠标按键事件。
    -- @param x (number) 应用 Sprite 变换前的输出像素横坐标，原点在左上角。
    -- @param y (number) 应用 Sprite 变换前的输出像素纵坐标，原点在左上角。
    -- @param button (integer) Godot 鼠标按键编号。1 为左键，2 为右键，3 为中键。
    -- @param pressed (boolean) true 表示按下，false 表示释放。
    sendPointer: function(self: GodotNode, x: number, y: number, button: integer, pressed: boolean)

    -- 向 Godot 发送指针移动事件。
    -- @param x (number) 应用 Sprite 变换前的输出像素横坐标，原点在左上角。
    -- @param y (number) 应用 Sprite 变换前的输出像素纵坐标，原点在左上角。
    sendPointerMove: function(self: GodotNode, x: number, y: number)

    -- 向 Godot 发送键盘事件。每次按下都应配对一次释放。
    -- @param name (string) Godot 键名，例如 `"Space"`。
    -- @param pressed (boolean) true 表示按下，false 表示释放。
    sendKey: function(self: GodotNode, name: string, pressed: boolean)

    -- 向 Godot 发送已确认的文本输入。
    -- @param text (string) 已确认的 UTF-8 文本。
    sendText: function(self: GodotNode, text: string)
end

-- 用于创建 GodotNode，并提供内嵌运行时的工程工具。
local record GodotNodeClass
    -- 请求的渲染模式。首次调用 Godot 前设置，auto 跟随工程。无法满足请求时保留可用的渲染模式并提示差异。 (auto, forward_plus, mobile, gl_compatibility)
    renderingMethod: string

    -- 在 Dora 渲染器初始化后检查 GPU 和图形后端支持情况。
    -- @return (string) 支持时返回空字符串，否则返回当前 GPU 或后端不支持 GodotNode 的原因。
    getUnsupportedReason: function(): string

    -- 使用内嵌运行时检查内存中的 GDScript、文本场景和资源、着色器或工程配置。检查过程不会运行工程。
    -- @param project (string) 工程目录的绝对路径。
    -- @param file (string) 待检查文件的绝对路径。
    -- @param content (string) 待检查的内存文本。
    -- @param callback (function) 在 Dora 逻辑线程上调用。`available` 为 true 时，`result` 是含 `success` 和 `info` 诊断信息的 JSON，否则为错误信息。
    checkCodeAsync: function(self: GodotNodeClass, project: string, file: string, content: string, callback: function(available: boolean, result: string))

    -- 使用内嵌运行时导入单个源资源。导入前须停止正在运行的 Godot 工程。
    -- @param project (string) 工程目录的绝对路径。
    -- @param file (string) 源资源文件的绝对路径。
    -- @param options (string) JSON 选项，例如 `{}` 或 `{"force":true}`。
    -- @param callback (function) 在 Dora 逻辑线程上调用。`available` 为 true 时，`result` 是含 `success`、`status`、`path`、`output` 和 `message` 的 JSON，否则为错误信息。
    importAssetAsync: function(self: GodotNodeClass, project: string, file: string, options: string, callback: function(available: boolean, result: string))

    -- 将可写的 Godot 源工程准备到其 `.godot/dora-project/` 缓存目录。导入前须停止正在运行的 Godot 工程。从 `init.lua` 调用时，使用 `Dora.thread()` 或 `node:schedule(Dora.once(...))` 调度导入。
    -- @param directory (string) 包含 `project.godot` 的工程目录，或包含该源工程的仓库目录。
    -- @param callback (function) 在 Dora 逻辑线程上调用的完成回调。`available` 为 false 时，`result` 为错误信息。否则解析 JSON 并检查 `success`，成功后将其中的 `project` 目录传给 `GodotNode`。
    -- @param progress (function) 可选的逻辑线程回调，接收已处理资源数和资源总数。省略或传入 nil 时，通过全局 `GodotProjectImportProgress` 事件发送相同的计数。传入回调时，进度仅通过该回调发送。更新间隔至少为 200 毫秒。缓存命中时可能直接完成，无进度更新。
    importProjectAsync: function(self: GodotNodeClass, directory: string, callback: function(available: boolean, result: string), progress?: function(completed: integer, total: integer))

    -- 读取匹配的活动 Godot 工程的场景，读取过程不会调用脚本 getter 或方法。
    -- @param project (string) 待检查的活动 Godot 工程路径。
    -- @param options (string) JSON 检查选项。
    -- @param callback (function) 在 Dora 逻辑线程上调用。可用时返回 JSON 检查报告，否则返回错误信息。
    inspectRuntimeSceneAsync: function(self: GodotNodeClass, project: string, options: string, callback: function(available: boolean, result: string))

    -- 读取已保存的 `.tscn` 场景元数据。读取过程不会加载引用的资源或执行脚本。
    -- @param project (string) 工程目录的绝对路径。
    -- @param file (string) 场景文件的绝对路径。
    -- @param options (string) JSON 检查选项，例如 `{"nodePath":"Player","maxNodes":128}`。
    -- @param callback (function) 在 Dora 逻辑线程上调用。可用时返回 JSON 报告，否则返回错误信息。
    inspectSceneAsync: function(self: GodotNodeClass, project: string, file: string, options: string, callback: function(available: boolean, result: string))

    -- GodotNode 的实例类型。
    type Type = GodotNode

    -- 创建 GodotNode 并异步启动工程。同一时间只能有一个活动的 GodotNode。
    -- @param projectPath (string) 由 Dora Content 解析的工程目录或导出的 `.pck` 文件路径。导入源工程后，使用返回的 `project` 目录。
    -- @param sceneFile (string) 可选的 `res://` 场景路径。省略或传入空字符串时使用工程主场景。
    -- @param width (integer) 可选的输出宽度，单位为像素，范围为 1 至 8192，默认为 640。
    -- @param height (integer) 可选的输出高度，单位为像素，范围为 1 至 8192，默认为 360。
    -- @param buffers (integer) 可选的输出纹理缓冲区数量，范围为 2 至 4，默认为 3。
    -- @return (GodotNode | nil) 新建的节点。即时校验失败时返回 nil。通过 `running` 和 `lastError` 查看启动结果。
    metamethod __call: function(self: GodotNodeClass, projectPath: string, sceneFile?: string, width?: integer, height?: integer, buffers?: integer): GodotNode | nil
end
local godotNodeClass: GodotNodeClass
return godotNodeClass
