# Windows 构建

使用 LLVM-MinGW UCRT、xmake 和 Python。CI 使用 [Setup-LLVMMinGW.ps1](Setup-LLVMMinGW.ps1) 中固定的工具链版本和校验值。开发机解压对应架构的 LLVM-MinGW 后，在仓库根目录运行以下命令。

```powershell
$env:DORA_LLVM_MINGW = 'C:\SDK\llvm-mingw-20261215-ucrt-x86_64'
$env:Path = "$env:DORA_LLVM_MINGW\bin;$env:Path"
xmake f -c -y -p windows -a x64 -m release --toolchain=mingw --sdk="$env:DORA_LLVM_MINGW" --cross=x86_64-w64-mingw32-
xmake build Dora
xmake run Dora
```

原生 ARM64 使用 ARM64 版 xmake、`-a arm64` 和 `--cross=aarch64-w64-mingw32-`。Rust 使用对应的 `windows-gnullvm` 目标。切换旧的 MSVC 工作区时应重新配置并清理旧对象文件。

- `Dora.exe` 静态链接 Jolt。启用 Godot 的构建会导出 Jolt 符号供匹配的 `dora_godot.dll` 与 `OpenGL/dora_godot.dll` 使用。两者都可以移除，主程序保留原文件名。也可在配置时指定 `--dora_godot_runtime=n`。
- `wa.dll` 提供 Wa 支持。
- `Dora.exe` 静态链接微软 SDK 的 `WebView2LoaderStatic.lib`，无需分发 `WebView2Loader.dll`。内嵌 IDE 和 TypeScript 编译器仍使用本机安装的 Evergreen WebView2 Runtime。升级 SDK 时需检查 `WebView2Loader.cpp` 适配的 MSVC 符号，并复测这两项功能。
