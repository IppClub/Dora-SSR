param(
    [Parameter(Mandatory=$true)][string]$Installer,
    [Parameter(Mandatory=$true)][string]$InstallRoot,
    [int]$DoraProcessId = 0,
    [string]$LogPath = "$env:TEMP\dora-msi-update.log",
    [switch]$NoLaunch
)
$ErrorActionPreference = 'Stop'
if (-not [IO.Path]::IsPathRooted($InstallRoot)) { throw 'Expected an absolute installation directory' }
if ($DoraProcessId -gt 0) { Wait-Process -Id $DoraProcessId -ErrorAction SilentlyContinue }
$exitCode = 1
$failure = $null
try {
    if (-not [IO.Path]::IsPathRooted($Installer) -or [IO.Path]::GetExtension($Installer) -ne '.msi' -or -not (Test-Path -LiteralPath $Installer -PathType Leaf)) {
        throw "MSI package unavailable: $Installer"
    }
    $arguments = @('/i', ('"'+$Installer+'"'), '/passive', '/norestart', '/L*v', ('"'+$LogPath+'"'), ('INSTALLFOLDER="'+$InstallRoot+'"'))
    # Only a redownload with the same ProductCode should repair the existing product.
    $installerService = New-Object -ComObject WindowsInstaller.Installer
    $database = $installerService.OpenDatabase($Installer, 0)
    $view = $database.OpenView("SELECT Value FROM Property WHERE Property='ProductCode'")
    $view.Execute(); $record=$view.Fetch(); $productCode=$record.StringData(1); $view.Close()
    if ($installerService.ProductState($productCode) -eq 5) { $arguments += @('REINSTALL=ALL','REINSTALLMODE=vomus') }
    $process = Start-Process -FilePath "$env:SystemRoot\System32\msiexec.exe" -ArgumentList $arguments -PassThru -Wait
    $exitCode = $process.ExitCode
    if ($exitCode -notin @(0,3010)) { $failure = "Windows Installer $exitCode. See $LogPath" }
} catch {
    $failure = $_.Exception.Message
} finally {
    # Release the read-only MSI database before deleting the staged file.
    foreach ($obj in @($record, $view, $database, $installerService)) {
        if ($null -ne $obj) { [void][Runtime.InteropServices.Marshal]::ReleaseComObject($obj) }
    }
    # Direct helper callers own their packages. Only clean the updater's single file.
    $stagingRoot = Join-Path $env:APPDATA 'IppClub\DoraSSR\.cache\self-updater\msi'
    $directory = [IO.Path]::GetDirectoryName($Installer)
    if ($DoraProcessId -gt 0 -and $directory -and
        [IO.Path]::GetDirectoryName($directory) -eq $stagingRoot -and
        [IO.Path]::GetFileName($directory) -match '^dora-update-\d+-\d+-(atomgit|github)$' -and
        [IO.Path]::GetFileName($Installer) -match '^dora-ssr-v[\d.]+-windows-x64(-opengl)?\.msi$') {
        try {
            [IO.File]::Delete($Installer)
            [IO.Directory]::Delete($directory, $false)
        } catch { Write-Warning $_.Exception.Message }
    }
}
if (-not $NoLaunch) {
    if ($failure) {
        Add-Type -AssemblyName System.Windows.Forms
        [System.Windows.Forms.MessageBox]::Show("Dora update failed: $failure", 'Dora SSR') | Out-Null
    }
    $dora = Join-Path $InstallRoot 'Dora.exe'
    if (Test-Path -LiteralPath $dora) { Start-Process -FilePath $dora -WorkingDirectory $InstallRoot }
}
if ($failure) {
    if ($NoLaunch) { Write-Warning $failure }
    exit $exitCode
}
# Normalize both successful MSI codes (0 and reboot-required 3010) to success.
exit 0
