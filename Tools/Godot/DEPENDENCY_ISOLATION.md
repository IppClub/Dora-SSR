# Dora / Godot 独立依赖规则

Dora 在原生平台静态链接 `dora-jolt`。LibGodot 仅编译自己的物理模块，使用 Dora 导出的 Jolt 5.6.0 实现。Dora 世界、独立形状和 Godot 模块共用一套分配器和 Factory，最后一个使用者退出时解除类型注册。两侧各自管理物理世界。Web 保留两个 Wasm 实例，各自编译和初始化 Jolt。所有构建使用 `Source/3rdParty/Godot/thirdparty/jolt_physics`。

原生 LibGodot 必须由匹配的 Dora 宿主加载。发布时应配套更新宿主和组件，保持架构、编译器、构建模式及 Jolt 配置一致。macOS 和 iOS 使用动态符号查找，Linux 和 Android 使用宿主的动态符号表。Windows 使用 LLVM-MinGW UCRT，构建时从宿主静态库生成 `DoraJolt.def` 和指向 `Dora.exe` 的导入库。两种渲染后端共享这份导入库，不能重命名宿主。删除两个 Godot DLL 后仍可运行 Dora 自身物理功能。

其余第三方依赖遵循以下规则。

- Godot继续编译各平台原有第三方源文件，Dora保留自己的实现；不从Godot剔除codec源来改用宿主函数表。
- 不新增跨引擎第三方动态库，不通过全局符号抢占或宿主codec入口绑定两套运行时。
- 每套实现管理自己的内部对象、全局状态和分配/释放；不跨侧释放第三方私有对象，不混用SDL子系统、Vorbis状态等。
- 运行时之间仅使用既定版本化Dora/Godot桥；继续保留GPU纹理、同步、输入、音频等整合接口。
- 平台原有系统库链接保持；Web分别保留各自heap，不合并Wasm实例。
- 来源、许可证、构建配置和最终镜像隔离仍需审计；维护范围见[依赖清单](DEPENDENCIES.md)。

此前共享方案、候选ABI与必要复用回归计划保存在历史快照（`history/2026-11-03-library-sharing-removed/snapshot/Tools/Godot/DEPENDENCY_ISOLATION.md`），不再作为当前实施计划。
