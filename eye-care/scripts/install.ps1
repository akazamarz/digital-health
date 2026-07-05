# Install EyeCare to %LOCALAPPDATA%\EyeCare and register a logon scheduled task.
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
$CurrentUser = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name

Stop-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
& (Join-Path $PSScriptRoot "stop.ps1")
Start-Sleep -Seconds 2

New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
Copy-Item -Path $ExePath -Destination $TargetExe -Force

$Action = New-ScheduledTaskAction -Execute $TargetExe -WorkingDirectory $InstallDir
$Trigger = New-ScheduledTaskTrigger -AtLogOn -User $CurrentUser
$Settings = New-ScheduledTaskSettingsSet -Hidden `
    -ExecutionTimeLimit ([TimeSpan]::Zero) `
    -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1) `
    -StartWhenAvailable -MultipleInstances IgnoreNew `
    -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries

$Settings.RunOnlyIfNetworkAvailable = $false
$Settings.RunOnlyIfIdle = $false
$Settings.WakeToRun = $false
$Settings.IdleSettings.StopOnIdleEnd = $false
$Settings.IdleSettings.RestartOnIdle = $false

# Do not set -Principal with bare $env:USERNAME; Task Scheduler requires
# the full account name (e.g. MACHINE\User) or registration fails with
# "Access is denied" (HRESULT 0x80070005).
Register-ScheduledTask -TaskName $TaskName -Action $Action `
    -Trigger $Trigger -Settings $Settings -Force -ErrorAction Stop | Out-Null

Start-ScheduledTask -TaskName $TaskName -ErrorAction Stop

Write-Host ""
Write-Host "EyeCare installed." -ForegroundColor Green
Write-Host "  Executable: $TargetExe"
Write-Host "  Log file:   $(Join-Path $InstallDir 'eye-care.log')"
Write-Host "  Task:       $TaskName (AtLogOn for $CurrentUser)"
Write-Host "  Check:      .\scripts\status.ps1"
