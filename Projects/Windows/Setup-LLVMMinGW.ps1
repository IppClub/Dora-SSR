# Pinned UCRT toolchain shared by Dora, Jolt, LibGodot and Go cgo.
$ErrorActionPreference = 'Stop'
$version = '20261215'
$sha256 = '3a8a99a53ba23f48e8f9c41214e3170a97aeb1b0b7d9dd2eb4e2c514669a2797'
$name = "llvm-mingw-$version-ucrt-x86_64"
$archive = Join-Path $env:RUNNER_TEMP "$name.zip"
Invoke-WebRequest "https://github.com/mstorsjo/llvm-mingw/releases/download/$version/$name.zip" -OutFile $archive
if ((Get-FileHash $archive -Algorithm SHA256).Hash -ne $sha256) { throw 'LLVM-MinGW checksum mismatch' }
tar.exe -xf $archive -C $env:RUNNER_TEMP
if ($LASTEXITCODE) { throw 'LLVM-MinGW extraction failed' }
$sdk = Join-Path $env:RUNNER_TEMP $name
& "$sdk\bin\x86_64-w64-mingw32-clang++.exe" --version
if ($LASTEXITCODE) { throw 'LLVM-MinGW compiler unavailable' }
"$sdk\bin" >> $env:GITHUB_PATH
"DORA_LLVM_MINGW=$sdk" >> $env:GITHUB_ENV
