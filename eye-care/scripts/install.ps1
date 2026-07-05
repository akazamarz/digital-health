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

New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
Copy-Item -Path $ExePath -Destination $TargetExe -Force

$Action = New-ScheduledTaskAction -Execute $TargetExe -WorkingDirectory $InstallDir
$Trigger = New-ScheduledTaskTrigger -AtLogOn
$Principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive
$Settings = New-ScheduledTaskSettingsSet -Hidden `
    -ExecutionTimeLimit ([TimeSpan]::MaxValue) `
    -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1) `
    -StartWhenAvailable -MultipleInstances IgnoreNew `
    -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries

$Settings.RunOnlyIfNetworkAvailable = $false
$Settings.RunOnlyIfIdle = $false
$Settings.WakeToRun = $false
$Settings.IdleSettings.StopOnIdleEnd = $false
$Settings.IdleSettings.RestartOnIdle = $false

Register-ScheduledTask -TaskName $TaskName -Action $Action `
    -Trigger $Trigger -Principal $Principal -Settings $Settings -Force | Out-Null

Start-ScheduledTask -TaskName $TaskName

Write-Host ""
Write-Host "EyeCare installed." -ForegroundColor Green
Write-Host "  Executable: $TargetExe"
Write-Host "  Log file:   $(Join-Path $InstallDir 'eye-care.log')"
Write-Host "  Task:       $TaskName (AtLogOn)"
