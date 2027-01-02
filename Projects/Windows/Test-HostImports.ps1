param(
    [Parameter(Mandatory)][string]$Directory
)
$ErrorActionPreference = 'Stop'
$dir = (Resolve-Path $Directory).Path
$readobj = Join-Path $env:DORA_LLVM_MINGW 'bin/llvm-readobj.exe'
function Read-Coff([string]$file, [string]$option) {
    $lines = & $readobj $option $file
    if ($LASTEXITCODE) { throw "Cannot inspect $file" }
    return $lines
}
$exe = Join-Path $dir 'Dora.exe'
$imports = Read-Coff $exe '--coff-imports'
if ($imports -match '^\s*Name: .*?(godot|jolt|WebView2Loader).*\.dll$') {
    throw 'Dora.exe imports an optional component at startup'
}
$exports = @{}
foreach ($line in (Read-Coff $exe '--coff-exports')) {
    if ($line -cmatch '^\s*Name: (\S+)$') { $exports[$Matches[1]] = $true }
}
if (Get-ChildItem -Path $dir -Recurse -File -Filter WebView2Loader.dll) { throw 'Unexpected dynamic WebView2 loader' }
$plugins = @(Get-ChildItem -Path $dir -Recurse -File -Filter dora_godot.dll)
if (!$plugins.Count) { throw 'Expected at least one Godot backend' }
foreach ($plugin in $plugins) {
    $hostImport = $false
    $symbols = @()
    foreach ($line in (Read-Coff $plugin.FullName '--coff-imports')) {
        if ($line -match '^\s*Name: (\S+)$') { $hostImport = $Matches[1] -eq 'Dora.exe' }
        if ($hostImport -and $line -cmatch '^\s*Symbol: (\S+) ') {
            $name = $Matches[1]
            if (!$exports.ContainsKey($name)) { throw "Missing Dora.exe export $name" }
            $symbols += $name
        }
    }
    if (!($symbols -cmatch '3JPH') -or 'dora_jolt_retain' -notin $symbols -or 'dora_jolt_release' -notin $symbols) {
        throw "Missing host Jolt imports in $plugin"
    }
    Write-Output "$plugin resolves $($symbols.Count) symbols from Dora.exe"
}
# Exercise the Windows loader without touching the packaged DLLs.
$temp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $temp | Out-Null
try {
    Copy-Item $exe $temp
    $process = Start-Process "$temp\Dora.exe" -ArgumentList '--help' -WorkingDirectory $temp -Wait -PassThru
    if ($process.ExitCode -ne 0) { throw "Dora.exe failed without plugins: $($process.ExitCode)" }
} finally {
    Remove-Item -LiteralPath $temp -Recurse -Force
}
