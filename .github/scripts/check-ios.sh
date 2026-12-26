#!/usr/bin/env bash
set -euo pipefail

device=$1
mode=$2
xmake app-package --platform=ios --appledev="$device" --mode="$mode"
if [[ "$device" == device ]]; then
  xcrun otool -l "build/iphoneos/device/arm64/$mode/Dora.app/Dora" | awk '
    $1 == "cmd" { command = $2 }
    command == "LC_BUILD_VERSION" && $1 == "minos" && $2 ~ /^13\.0(\.0)?$/ { minimum_ok = 1 }
    command == "LC_LOAD_DYLIB" && $1 == "name" && $2 ~ /\/UniformTypeIdentifiers\.framework\// { strong_uti = 1 }
    END {
      if (!minimum_ok) print "Dora executable must target iOS 13.0" > "/dev/stderr"
      if (strong_uti) print "UniformTypeIdentifiers must not be a required dependency on iOS 13" > "/dev/stderr"
      exit (!minimum_ok || strong_uti)
    }'
fi
