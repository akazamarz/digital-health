# Run EyeCare in debug mode: chimes every minute (look away + 20s + look back).
# Press Ctrl+C to stop.
param(
    [switch]$Restart
)

$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

if ($Restart) {
    & (Join-Path $PSScriptRoot "stop.ps1")
    Start-Sleep -Seconds 1
}

$VenvPython = Join-Path $Root ".venv\Scripts\python.exe"
$Python = if (Test-Path $VenvPython) { $VenvPython } else { "python" }

$LookAway = Join-Path $Root "assets\sounds\look_away.wav"
$LookBack = Join-Path $Root "assets\sounds\look_back.wav"

if (-not (Test-Path $LookAway)) { throw "Missing sound: $LookAway" }
if (-not (Test-Path $LookBack)) { throw "Missing sound: $LookBack" }

$LogFile = Join-Path $env:LOCALAPPDATA "EyeCare\eye-care.log"

Write-Host "EyeCare test run - reminders every 1 minute" -ForegroundColor Cyan
Write-Host "  look_away -> 20 seconds -> look_back"
Write-Host "  Log: $LogFile"
Write-Host "  Press Ctrl+C to stop"
Write-Host "  If it exits immediately, another copy is already running."
Write-Host "  Run: .\scripts\stop.ps1   or: .\scripts\test-run.ps1 -Restart"
Write-Host ""

& $Python -m eye_care --debug
