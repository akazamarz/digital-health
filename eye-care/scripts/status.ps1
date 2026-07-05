# Report EyeCare installation, process, task, and log activity status.
$ErrorActionPreference = "SilentlyContinue"

$InstallDir = Join-Path $env:LOCALAPPDATA "EyeCare"
$TargetExe = Join-Path $InstallDir "EyeCare.exe"
$LogFile = Join-Path $InstallDir "eye-care.log"
$LockFile = Join-Path $InstallDir "eye-care.lock"
$TaskName = "EyeCare"

function Format-Age([TimeSpan]$Span) {
    if ($Span.TotalSeconds -lt 60) {
        return "{0:N0}s ago" -f $Span.TotalSeconds
    }
    if ($Span.TotalMinutes -lt 60) {
        return "{0:N1}m ago" -f $Span.TotalMinutes
    }
    if ($Span.TotalHours -lt 48) {
        return "{0:N1}h ago" -f $Span.TotalHours
    }
    return "{0:N1}d ago" -f $Span.TotalDays
}

function Write-StatusLine([string]$Label, [bool]$Ok, [string]$Detail) {
    $color = if ($Ok) { "Green" } else { "Red" }
    $state = if ($Ok) { "OK" } else { "MISSING" }
    Write-Host ("  {0,-14} [{1}] {2}" -f $Label, $state, $Detail) -ForegroundColor $color
}

function Get-EyeCareProcessInfo {
    $eyeCareProcs = @(Get-CimInstance Win32_Process -Filter "Name = 'EyeCare.exe'")
    $pythonProcs = @(Get-CimInstance Win32_Process -Filter "Name = 'python.exe'" |
        Where-Object { $_.CommandLine -match 'eye_care' })

    if ($pythonProcs.Count -gt 0) {
        $detail = if ($pythonProcs.Count -eq 1) { "1 dev instance (python)" } else { "$($pythonProcs.Count) dev instances (python)" }
        return @{
            InstanceCount = $pythonProcs.Count
            ProcessCount  = $pythonProcs.Count
            WorkerPid     = $pythonProcs[0].ProcessId
            Processes     = $pythonProcs
            Detail        = $detail
        }
    }

    if ($eyeCareProcs.Count -eq 0) {
        return @{
            InstanceCount = 0
            ProcessCount  = 0
            WorkerPid     = $null
            Processes     = @()
            Detail        = "No active process"
        }
    }

    $eyeCareIds = @($eyeCareProcs | ForEach-Object { $_.ProcessId })
    $roots = @($eyeCareProcs | Where-Object { $eyeCareIds -notcontains $_.ParentProcessId })
    $workers = @($eyeCareProcs | Where-Object { $eyeCareIds -contains $_.ParentProcessId })
    $instanceCount = [Math]::Max(1, $roots.Count)

    if ($eyeCareProcs.Count -gt $instanceCount) {
        $detail = "$instanceCount instance (PyInstaller: $($eyeCareProcs.Count) processes, bootloader + worker)"
    } else {
        $detail = "$instanceCount instance ($($eyeCareProcs.Count) process)"
    }

    $workerPid = if ($workers.Count -gt 0) { $workers[0].ProcessId } else { $roots[0].ProcessId }

    return @{
        InstanceCount = $instanceCount
        ProcessCount  = $eyeCareProcs.Count
        WorkerPid     = $workerPid
        Processes     = $eyeCareProcs
        Detail        = $detail
    }
}

Write-Host ""
Write-Host "EyeCare Status" -ForegroundColor Cyan
Write-Host "=============="

$exeInstalled = Test-Path $TargetExe
$task = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
$taskPresent = $null -ne $task

$procInfo = Get-EyeCareProcessInfo
$instanceCount = $procInfo.InstanceCount
$isRunning = $instanceCount -gt 0
$healthyInstances = $instanceCount -eq 1

$lockPid = $null
$lockPidAlive = $false
$lockStale = $false
if (Test-Path $LockFile) {
    try {
        $lockPid = (Get-Content $LockFile -Raw).Trim()
        if ($lockPid -match '^\d+$') {
            $lockProc = Get-Process -Id ([int]$lockPid) -ErrorAction SilentlyContinue
            $lockPidAlive = $null -ne $lockProc
            if (-not $lockPidAlive -and $procInfo.WorkerPid -eq [int]$lockPid) {
                $lockPidAlive = $true
            }
            if (-not $lockPidAlive) {
                $lockStale = $true
            }
        }
    } catch {
        $lockPidAlive = $isRunning
    }
}

$logExists = Test-Path $LogFile
$logRecent = $false
$logAgeText = "n/a"
$logLastWrite = $null

if ($logExists) {
    $logItem = Get-Item $LogFile
    $logLastWrite = $logItem.LastWriteTime
    $logAge = (Get-Date) - $logLastWrite
    $logAgeText = Format-Age $logAge
    # Log updates each cycle; 25 min covers normal 20-min schedule plus buffer.
    $logRecent = $logAge.TotalMinutes -lt 25
}

Write-Host ""
Write-Host "Summary"
Write-StatusLine "Installed" $exeInstalled $(if ($exeInstalled) { $TargetExe } else { "Run install.ps1" })
Write-StatusLine "Task" $taskPresent $(if ($taskPresent) { "EyeCare scheduled task present" } else { "Task not registered" })
Write-StatusLine "Running" $healthyInstances $procInfo.Detail
Write-StatusLine "Log activity" $logRecent $(if ($logExists) { "last write $logAgeText" } else { "no log file yet" })

Write-Host ""
Write-Host "Installation"
if ($exeInstalled) {
    $exeItem = Get-Item $TargetExe
    Write-Host "  Path:      $($exeItem.FullName)"
    Write-Host ("  Size:      {0:N0} bytes" -f $exeItem.Length)
    Write-Host "  Modified:  $($exeItem.LastWriteTime) ($(Format-Age ((Get-Date) - $exeItem.LastWriteTime)))"
} else {
    Write-Host "  Executable not found at $TargetExe" -ForegroundColor Red
}

Write-Host ""
Write-Host "Scheduled Task"
if ($taskPresent) {
    $taskInfo = Get-ScheduledTaskInfo -TaskName $TaskName
    Write-Host "  Name:        $TaskName"
    Write-Host "  State:       $($task.State)"
    Write-Host "  Last run:    $($taskInfo.LastRunTime)"
    Write-Host "  Last result: $($taskInfo.LastTaskResult)"
    Write-Host "  Next run:    $($taskInfo.NextRunTime)"
} else {
    Write-Host "  Task '$TaskName' not found." -ForegroundColor Red
}

Write-Host ""
Write-Host "Process"
if ($isRunning) {
    $eyeCareIds = @($procInfo.Processes | ForEach-Object { $_.ProcessId })
    foreach ($proc in $procInfo.Processes) {
        $role = if ($eyeCareIds -contains $proc.ParentProcessId) { "worker" }
                elseif (@($procInfo.Processes | Where-Object { $_.ParentProcessId -eq $proc.ProcessId }).Count -gt 0) { "bootloader" }
                else { "app" }
        Write-Host "  PID $($proc.ProcessId)  $($proc.Name)  [$role]"
    }
    if ($procInfo.WorkerPid) {
        Write-Host "  Active worker PID: $($procInfo.WorkerPid)"
    }
} else {
    Write-Host "  No EyeCare process detected."
}

if (Test-Path $LockFile) {
    Write-Host ""
    Write-Host "Lock file"
    Write-Host "  Path: $LockFile"
    if ($lockPid) {
        Write-Host "  PID:  $lockPid $(if ($lockPidAlive) { '(alive)' } elseif ($lockStale) { '(stale - process not running)' } else { '' })"
    } else {
        Write-Host "  PID:  (lock held by running process)"
    }
}

Write-Host ""
Write-Host "Log"
if ($logExists) {
    Write-Host "  Path:       $LogFile"
    Write-Host "  Last write: $logLastWrite ($logAgeText)"
    Write-Host "  Recent:"
    Get-Content $LogFile -Tail 8 -ErrorAction SilentlyContinue | ForEach-Object {
        Write-Host "    $_"
    }
} else {
    Write-Host "  Log file not found at $LogFile"
}

Write-Host ""
