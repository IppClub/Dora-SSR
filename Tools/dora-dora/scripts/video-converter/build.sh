#!/usr/bin/env bash
# Build on Linux (including WSL) with Emscripten 3.1.40 activated.
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "$0")" && pwd)
output_dir=${1:-"$script_dir/../../public/video-converter"}
mkdir -p "$output_dir"
output_dir=$(cd "$output_dir" && pwd)
build_dir=${DORA_VIDEO_BUILD_DIR:-"$script_dir/../../build/video-converter"}
mkdir -p "$build_dir"
build_dir=$(cd "$build_dir" && pwd)
export INSTALL_DIR="$build_dir/install"
export FFMPEG_ST=yes
export CFLAGS="-O3 -I$INSTALL_DIR/include"
export CXXFLAGS="$CFLAGS"
export LDFLAGS="-L$INSTALL_DIR/lib"
export EM_PKG_CONFIG_PATH="$INSTALL_DIR/lib/pkgconfig"
export PKG_CONFIG_PATH="$EM_PKG_CONFIG_PATH"
export MAKEFLAGS="-j${DORA_VIDEO_JOBS:-4}"

emcc --version | head -1 | grep -F '3.1.40' >/dev/null || {
  echo 'Activate Emscripten 3.1.40 before building.' >&2; exit 1;
}

checkout() {
  local name=$1 repository=$2 revision=$3
  if [[ ! -f "$build_dir/$name/.dora-revision" ]] || [[ $(cat "$build_dir/$name/.dora-revision") != "$revision" ]]; then
    mkdir -p "$build_dir/$name"
    curl --fail --location --retry 3 --connect-timeout 20 \
      "${repository%.git}/archive/$revision.tar.gz" -o "$build_dir/$name.tar.gz"
    tar -xf "$build_dir/$name.tar.gz" --strip-components=1 -C "$build_dir/$name"
    printf '%s' "$revision" > "$build_dir/$name/.dora-revision"
  fi
}

checkout wrapper https://github.com/ffmpegwasm/ffmpeg.wasm.git f876f907c7e9b9bf51d4ed0b913a855a63ae63fc
checkout ogg https://github.com/ffmpegwasm/Ogg.git 3328abd152508614f7ce4cd491dc98d14eba7ffc
checkout theora https://github.com/ffmpegwasm/theora.git 35da3dc1f96f414bdaa1146fa6b67033fdf64ed6
checkout vorbis https://github.com/ffmpegwasm/vorbis.git beb80fd33dc125d7aa9ddd6a2a3e64c6ca82a46d
ffmpeg_sha=56d4daf10c17330a45c8fe11bc260997677ca2432d3d5951dbeb5515c26028cb
if [[ ! -f "$build_dir/ffmpeg/.dora-revision" ]] || [[ $(cat "$build_dir/ffmpeg/.dora-revision") != "$ffmpeg_sha" ]]; then
  archive="$build_dir/ffmpeg-release.tar.xz"
  if [[ ! -f "$archive" ]]; then
    curl --fail --location --retry 3 --connect-timeout 20 \
      https://ffmpeg.org/releases/ffmpeg-5.1.8.tar.xz -o "$archive"
  fi
  echo "$ffmpeg_sha  $archive" | sha256sum --check
  mkdir -p "$build_dir/ffmpeg"
  tar -xf "$archive" --strip-components=1 -C "$build_dir/ffmpeg"
  printf '%s' "$ffmpeg_sha" > "$build_dir/ffmpeg/.dora-revision"
fi

# Upstream uses unbounded make -j; keep developer builds within a small budget.
for script in ogg theora vorbis ffmpeg; do
  sed -i "s/make install -j$/make install -j${DORA_VIDEO_JOBS:-4}/; s/make -j$/make -j${DORA_VIDEO_JOBS:-4}/" "$build_dir/wrapper/build/$script.sh"
done
# Conversion needs neither SDL playback nor GPL-only postprocessing.
sed -i '/-sUSE_SDL=2/d; /-lpostproc/d' "$build_dir/wrapper/build/ffmpeg-wasm.sh"

for library in ogg theora vorbis; do
  (cd "$build_dir/$library"; bash "$build_dir/wrapper/build/$library.sh")
done

cd "$build_dir/ffmpeg"
mkdir -p src
cp -R "$build_dir/wrapper/src/." ./src/
# ffprobe returns normally on success; preserve its C return code in the binding.
sed -i 's/Module\["_ffprobe"\](args.length, stringsToPtr(args));/Module["ret"] = Module["_ffprobe"](args.length, stringsToPtr(args));/' src/bind/ffmpeg/bind.js
bash "$build_dir/wrapper/build/ffmpeg.sh" \
  --disable-everything --disable-network --disable-sdl2 \
  --enable-protocol=file --enable-demuxer=mov --enable-muxer=ogg \
  --enable-parser=h264,aac --enable-decoder=h264,aac \
  --enable-libtheora --enable-libvorbis --enable-encoder=libtheora,libvorbis \
  --enable-filter=aresample,aformat,format,scale,null,anull,transpose,hflip,vflip
bash "$build_dir/wrapper/build/ffmpeg-wasm.sh" \
  -O3 -sEXPORT_ES6 -sMAXIMUM_MEMORY=1GB \
  -ltheoraenc -ltheoradec -ltheora -lvorbisenc -lvorbis -logg \
  -o "$output_dir/ffmpeg-core.js"

mkdir -p "$output_dir/licenses"
cp COPYING.LGPLv2.1 "$output_dir/licenses/FFmpeg.txt"
for library in ogg theora vorbis; do
  cp "$build_dir/$library/COPYING" "$output_dir/licenses/$library.txt"
done
cp "$build_dir/wrapper/LICENSE" "$output_dir/licenses/ffmpeg-wasm.txt"
emscripten_dir=$(dirname "$(command -v emcc)")
cp "$emscripten_dir/LICENSE" "$output_dir/licenses/Emscripten.txt"
cp "$emscripten_dir/system/lib/libc/musl/COPYRIGHT" "$output_dir/licenses/musl.txt"
cp "$emscripten_dir/system/lib/compiler-rt/LICENSE.TXT" "$output_dir/licenses/compiler-rt.txt"
echo "Built MP4 (H.264/AAC) to OGV (Theora/Vorbis) core in $output_dir"
