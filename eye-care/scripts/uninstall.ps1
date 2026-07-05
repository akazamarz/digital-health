# Remove EyeCare scheduled task and install directory.
$ErrorActionPreference = "Stop"

$InstallDir = Join-Path $env:LOCALAPPDATA "EyeCare"
$TaskName = "EyeCare"

Stop-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue

if (Test-Path $InstallDir) {
    Remove-Item -Path $InstallDir -Recurse -Force
}

Write-Host ""
Write-Host "EyeCare uninstalled." -ForegroundColor Green
