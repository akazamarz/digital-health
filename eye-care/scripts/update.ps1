# Replace EyeCare.exe and restart the scheduled task.
param(
    [string]$ExePath = ""
)

$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
if (-not $ExePath) {
    $ExePath = Join-Path $Root "dist\EyeCare.exe"
}

if (-not (Test-Path $ExePath)) {
    throw "EyeCare.exe not found at '$ExePath'. Run scripts\build.ps1 first."
}

$InstallDir = Join-Path $env:LOCALAPPDATA "EyeCare"
$TargetExe = Join-Path $InstallDir "EyeCare.exe"
$TaskName = "EyeCare"

if (-not (Test-Path $TargetExe)) {
    throw "EyeCare is not installed. Run scripts\install.ps1 first."
}

Stop-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
& (Join-Path $PSScriptRoot "stop.ps1")
Start-Sleep -Seconds 2
Copy-Item -Path $ExePath -Destination $TargetExe -Force
Start-ScheduledTask -TaskName $TaskName

Write-Host ""
Write-Host "EyeCare updated." -ForegroundColor Green
Write-Host "  Executable: $TargetExe"
