# Android Vulkan 真机复测

Android 64 位测试包保留 GLES 默认路径。Vulkan 由应用专属外部文件目录中的
`use-vulkan` 标记启用，重启进程后生效。以下命令使用隔离测试包名，正式包和测试包各自保存数据。

```sh
pkg=org.ippclub.doraktr
activity="$pkg/org.ippclub.dorassr.MainActivity"
adb shell am force-stop "$pkg"
adb shell touch "/sdcard/Android/data/$pkg/files/use-vulkan"
adb shell am start -n "$activity"
adb logcat --pid="$(adb shell pidof "$pkg")" -s dora:I godot:I DoraVK:I
```

首次安装后先运行一次以创建目录。回到 GLES 时停止进程，删除同一标记，再打开应用。

```sh
adb shell am force-stop "$pkg"
adb shell rm -f "/sdcard/Android/data/$pkg/files/use-vulkan"
adb shell am start -n "$activity"
```

## 构建和验收

1. 按 [Android 构建说明](../../README.md) 构建同一版本的主库和 Godot 运行库。选用 ARM64，检查 APK 内同时包含两份库。混用旧 Godot 库时应报告缺少匹配的 Vulkan 运行库。
2. 验证主界面、Dora 原生工程、运行时着色器和 LÖVE。查看启动日志中的实际渲染器。Vulkan 共享路径要求设备支持 Vulkan 1.2 和 Godot Mobile 的设备特性。
3. 依次启动一个 Godot 源工程和一个 PCK，查看游戏截图、动态画面和操作反馈。Vulkan 日志应包含 `active=mobile driver=vulkan` 和 `DORA_GODOT_VK shared_images`。显示服务器沿用 Android JNI 的虚拟窗口标识 `dora-gl`，渲染驱动以日志为准。
4. 交替打开两个工程至少三轮，检查每次卸载的 `released`、`pending=0`、`gpuErrors=0`、`nodes=0` 和 `idle texture_bytes`、`buffer_bytes`。比较预热后同一切换点的序列。另采集 `adb shell dumpsys meminfo "$pkg"`，其中 Graphics 包含驱动缓存和宿主资源。
5. 在战斗中按 Home，等待系统销毁 Surface，再用上面的启动命令返回。确认 PID 相同、窗口替换成功、游戏继续刷新。重复三次。检查崩溃、黑屏和设备丢失。
6. 删除标记后用相同 APK、工程、顺序和采样窗口复跑。记录 /run 等待首帧的耗时，并用 App.frame 增量除以 App.runningTime 增量。该值是宿主帧率。单独检查截图所处场景和是否进入玩法。

## 共享图像的生命周期

bgfx 持有实例、物理设备、逻辑设备、图形队列和输出图像。Godot 只创建图像视图，
并通过渲染目标覆盖直接写入输出环。绑定时回读原生句柄进行相等性检查，不读取像素。
两侧共用同一队列，互斥保护提交与呈现，RD 在帧末把外部采样声明为最终读操作，
由渲染图产生布局转换。换尺寸和关闭时排空 GPU 工作、释放视图并推进延迟销毁队列。
HDR、缩放和项目自身的后处理仍可能需要内部绘制。零拷贝指引擎间交接。

停止最后一个工程后，可用以下命令检查同一 Android 进程的完整日志。保留 PID 和时间戳，避免把两次运行混合。脚本核对项目、渲染器、发布和释放计数，并输出每次卸载后的资源序列。画面内容仍需查看截图。

```sh
python3 Tools/Godot/tests/android/verify_vulkan_log.py Vulkan-events.log --minimum 2
```

## Android 横屏帧率回归

冷启动后先运行纯 Dora 工程，避免把已加载的 Godot 实例计入基线。选取持续绘制的
固定场景，在窗口尺寸稳定后观察至少 30 秒。记录宿主帧率，同时检查合成器实际显示时间。
以下命令适用于提供 SurfaceFlinger latency 统计的 Android 设备。

```sh
adb shell 'dumpsys SurfaceFlinger --list | grep doraktr | grep BLAST'
# 用上一步的实际 SurfaceView 图层名替换 LAYER，保留括号和末尾编号
adb shell 'dumpsys SurfaceFlinger --latency "LAYER"'
adb logcat -d --pid="$(adb shell pidof org.ippclub.doraktr)" -s DoraVK:I
```

首行为屏幕刷新周期，后续各行第二列为显示时间戳，单位为纳秒。排除零值和未完成的
INT64_MAX。每两秒采一轮，跨轮按时间戳去重。60 Hz 屏幕检查超过 25 ms 的间隔及
第 95 百分位。不要用单次环形缓冲区代表整段测试。

横屏时 Android 合成器可能持续旋转按 identity 创建的交换链，导致每帧返回
`VK_SUBOPTIMAL_KHR`。此时图像依然有效。稳定运行时不应连续出现相同尺寸的
`DoraVK: swapchain` 创建日志。按 Home 返回三轮，允许真实窗口更换时重建，
每次均应恢复绘制。另测一次 GLES 对照，使用同一个工程、设备方向和限帧配置。

## 核对 Godot 新帧发布

在测试包外部目录创建 `trace-godot-frames`，重新加载工程后观察日志。关闭标记后再加载工程即可停用计时。

```sh
adb shell touch /sdcard/Android/data/org.ippclub.doraktr/files/trace-godot-frames
adb logcat --pid="$(adb shell pidof org.ippclub.doraktr)" -s dora:I godot:I DoraVK:I
adb shell rm /sdcard/Android/data/org.ippclub.doraktr/files/trace-godot-frames
```

在相同工程的一段连续前台运行中，取两条 `GodotPipeline steps=` 日志。用
`published` 的增量除以 `time` 的增量得到节点新纹理发布率。每 120 次更新记录一次。
`steps` 是节点更新次数，`queued` 是成功申请输出槽的次数；两者增量之差表示没有
取得槽位的更新次数。切换工程、重建窗口和暂停前后分别统计。用 App.frame 增量
测宿主帧率，并用动态场景的 RenderingServer.frame_post_draw 独立检查实际绘制次数。
`advances` 和 `elapsed_ms` 记录推进 Godot 的调用次数和累计耗时，包含等待时间。

Vulkan 主设备在 Dora 的共享队列上保留三帧命令缓冲。Android Vulkan 和原生 OpenGL / GLES
在三槽及以上的纹理环中允许两个
未完成请求，保留正在显示的槽。每次宿主编码前最多推进一次，逻辑更新时按序采用一张
新纹理。双槽及 WebGL 保持单请求。切换输出尺寸时丢弃旧代请求和回传。

在 GLES 下复测时确认日志包含 `active=gl_compatibility driver=opengl3_es`。
原生 GL 在宿主读取前切换到生产者上下文。Android 三槽及以上允许一帧尚未完成，
仍须验证目标槽的宿主读取信号，并在 GPU 端等待该信号。
用每帧重绘大量抗锯齿圆形的 2D 场景复测。若每 120 次更新只发布约 60 帧，
检查生产者 fence 是否导致隔帧跳过。用同一工程的 `DORA_GODOT_GL_DIRECT completed`
中的帧数除以从 enabled 到 completed 的前台运行秒数，交叉核对直接输出率。
切换工程后确认复用的多边形没有残留上一帧的颜色、索引或顶点。
在动态场景连续采样至少 30 秒，分别核对宿主帧率、节点发布率和 Godot 绘制率。
检查 `steps` 与 `queued` 的增量是否一致，并确认卸载时 `pending=0` 和 `gpuErrors=0`。

在仓库根目录运行协议测试，覆盖 2 至 4 个槽位、乱序回传、重试和旧代令牌。

```sh
c++ -std=c++17 -I. Tools/Godot/tests/android/frame_pipeline.cpp -o /tmp/dora-frame-pipeline
/tmp/dora-frame-pipeline
```
