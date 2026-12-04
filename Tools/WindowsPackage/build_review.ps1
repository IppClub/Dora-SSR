param(
    [Parameter(Mandatory=$true)][string]$StandardZip,
    [Parameter(Mandatory=$true)][string]$OpenGLZip,
    [Parameter(Mandatory=$true)][string]$OutputDirectory,
    [string]$Wix = 'wix'
)
$ErrorActionPreference = 'Stop'
$output = [IO.Directory]::CreateDirectory($OutputDirectory).FullName
$stage = Join-Path $output ('build-' + [guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($stage)
$sources = @(
    @{ Dir='d3d12'; Zip=$StandardZip; Hash='5789e4ef23a89797bc9fbe6283aae636089430e8b86daa9f31c373ab81b68627' }
    @{ Dir='opengl'; Zip=$OpenGLZip; Hash='169de4201e4c7ee192f43e31256c8e09e4c94f76e8c0bf4b4a11ff3510b22b04' }
)
foreach ($source in $sources) {
    if ((Get-FileHash -LiteralPath $source.Zip -Algorithm SHA256).Hash -ne $source.Hash) {
        throw "Wrong revision or archive checksum: $($source.Zip)"
    }
    $destination = [IO.Directory]::CreateDirectory((Join-Path $stage $source.Dir)).FullName
    & tar.exe -xf $source.Zip -C $destination
    if ($LASTEXITCODE) { throw "Archive extraction failed: $($source.Zip)" }
}
$compiler = Join-Path $env:WINDIR 'Microsoft.NET/Framework64/v4.0.30319/csc.exe'
& $compiler /nologo /target:winexe /platform:x64 /optimize+ /utf8output /codepage:65001 /reference:System.Windows.Forms.dll "/out:$stage\DoraReview.exe" (Join-Path $PSScriptRoot 'ReviewLauncher.cs')
if ($LASTEXITCODE) { throw 'Launcher compilation failed.' }
$msi = Join-Path $output 'AtomPie-Dora-Review-1.10.2-r21-x64.msi'
& $Wix build -arch x64 -d "Stage=$stage" -intermediateFolder "$stage/wix" -pdbtype none -o $msi "$PSScriptRoot/ReviewInstaller.wxs"
if ($LASTEXITCODE) { throw 'Installer build failed.' }
Get-FileHash -LiteralPath $msi -Algorithm SHA256
