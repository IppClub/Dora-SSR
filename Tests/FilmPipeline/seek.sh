#!/bin/sh
set -eu
cd "$(dirname "$0")"/../..
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
lib=Source/3rdParty/soloud
wav=$lib/audiosource/wav
"${CC:-cc}" -O1 -I"$lib" -c "$wav/stb_vorbis.c" -o "$out/vorbis.o"
"${CXX:-c++}" -std=c++17 -O1 -DWITH_NULL -I"$lib" Tests/FilmPipeline/seek.cpp \
    "$lib"/core/*.cpp "$wav"/dr_impl.cpp "$wav"/soloud_wav*.cpp "$out/vorbis.o" -pthread -o "$out/seek"
# Optional test fixtures only. Neither the engine nor PCM tests need FFmpeg.
if command -v ffmpeg >/dev/null 2>&1; then
    ffmpeg -v error -f lavfi -i 'aevalsrc=0.45*sin((733+t*50)*t*2*PI)|0.33*cos((55+t*70)*t*2*PI):s=48000:d=24' \
        -c:a vorbis -strict experimental "$out/test.ogg" -c:a flac "$out/test.flac" \
        -c:a libmp3lame -b:a 128k "$out/test.mp3" -c:a libmp3lame -q:a 2 "$out/vbr.mp3" \
        -c:a libmp3lame -ar 22050 -b:a 48k "$out/low.mp3"
    "$out/seek" "$out/test.ogg" "$out/test.flac" "$out"/*.mp3
    echo "SoLoud WAV, Vorbis, FLAC and MP3 seek samples OK"
else
    "$out/seek"
    echo "SoLoud WAV seek samples OK (compressed fixtures skipped without FFmpeg)"
fi
