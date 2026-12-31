# 常见错误

- Dora TS 转 Lua 时空值用 `undefined`，如 `let winner: number | undefined;`。同时检查初始化、判断、返回值和重置逻辑，避免残留 `null` 触发 TS100038。数字转文本用 `tostring(score)` 或模板字符串。遇到 `String(score)` 报 TS2349 时检查项目类型声明。
- 类型标注示例为 `const root: Node.Type = Node();`、`const bg: DrawNode.Type = DrawNode();` 和 `const title: Label.Type = Label("sarasa-mono-sc-regular", 24, true)!;`。可推断时优先省略标注。

- 游戏脚本运行在 Dora 的 Lua 环境。用引擎编译 TS/TSX，修改源文件，禁止手改生成的 Lua。使用 `"Dora"`、`"DoraX"` 和项目模块名，避免 `./`、`../`、DOM、Node.js、npm React 和浏览器定时器。多返回值要解构，先核对标准库支持。手写 Lua 用 `local` 声明变量和函数。
- 遇到 TS2709 时区分构造调用与类型，例如 `const p: Vec2.Type = Vec2(0, 0)`。同理可用 `Rect.Type`、`Color.Type`、`Color3.Type`。颜色用 `Color(Color3(rgb), 255)`，封装时给透明度默认值，避免传入 nil。圆角矩形用 `drawRoundedRect(rect, radius, fill)`，边框参数按声明成对传入。
- 同一节点只挂载一次。先添加面板，再添加文字和按钮。切换阶段时隐藏上一阶段的提示，重开时重置计时器和事件状态。逐帧回调 `schedule` 返回 `false` 继续，返回 `true` 结束。
- `Director.ui` 原点在缓冲区中心，Y 向上。以左下角布局时根节点移到 `(-App.bufferSize.width / 2, -App.bufferSize.height / 2)`。窗口变化时重新计算缩放和偏移。高像素密度下 `App.visualSize` 与 `App.bufferSize` 可能不同。
- 点击用 `onTapped`，按下用 `onTapBegan`。给接收事件的节点设置明确的 `size` 和锚点，让绘图位于局部命中区域内。命中检测用 `Touch.location`，视图坐标 `Touch.viewLocation` 以左下角为原点。检查透明遮挡层和 `swallowTouches`。
- TSX 用 `toNode` 一次性创建节点树，动态界面用 `createRoot(parent)` 和 `signal`。可重排列表用稳定的 `key`，退出时调用 `root.unmount()`。TSX 测试保留原语言，修复编译服务后重试。
