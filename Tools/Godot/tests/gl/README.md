# 原生 OpenGL 共享纹理槽复用测试

在仓库根目录编译。测试只链接当前平台的 GL 传输层，使用真实的共享上下文。
每轮分别用 2、3、4 个纹理槽提交 360 帧。颜色编码帧号和槽号。
宿主每帧把每个有效槽的像素复制到独立的历史帧缓冲区，最后一次性读回检查，
避免逐帧 CPU 等待掩盖提前覆盖。测试还核对累计完成序号和 GPU 错误数。

## macOS 和 Linux

```sh
d=Source/3rdParty/Godot/modules/dora_bridge/gl
test_src=Tools/Godot/tests/gl/texture_ring.cpp
case "$(uname)" in
  Darwin) c++ -std=c++17 -O2 -DMACOS_ENABLED -I"$d" "$test_src" "$d/cgl_transport.cpp" -framework OpenGL -o /tmp/dora-texture-ring ;;
  Linux) c++ -std=c++17 -O2 -DLINUXBSD_ENABLED -I"$d" "$test_src" "$d/egl_transport.cpp" -lEGL -lGLESv2 -o /tmp/dora-texture-ring ;;
esac
/tmp/dora-texture-ring
```

Linux 默认使用 GLES 3。桌面 OpenGL 需要额外设置 `TEST_DESKTOP_GL=1`。
Mesa 无窗口测试可设置 `EGL_PLATFORM=surfaceless`，软件渲染对照可设置
`LIBGL_ALWAYS_SOFTWARE=1`。记录输出的实际渲染器。

## Windows

在 x64 Visual Studio 开发者命令提示符执行。

```bat
set "g=%CD%\Source\3rdParty\Godot"
set "d=%g%\modules\dora_bridge\gl"
set "src=%CD%\Tools\Godot\tests\gl\texture_ring.cpp"
pushd "%TEMP%"
cl /nologo /O2 /EHsc /std:c++17 /DWINDOWS_ENABLED /I"%d%" /I"%g%\thirdparty\glad" "%src%" "%d%\wgl_transport.cpp" "%g%\thirdparty\glad\gl.c" /Fe:texture-ring.exe /link opengl32.lib gdi32.lib user32.lib
texture-ring.exe
popd
```

应有三条 PASS。retries 统计 100 微秒间隔的轮询重试，
受平台调度影响，不能换算成实际游戏 FPS 或丢帧数。用完整运行库测帧率时还应对照
同一场景的实际绘制、节点发布、宿主呈现和退出统计。
