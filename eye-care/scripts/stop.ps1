# Stop a running EyeCare instance (dev/testing).
$ErrorActionPreference = "Stop"

$LockFile = Join-Path $env:LOCALAPPDATA "EyeCare\eye-care.lock"
$Stopped = $false

if (Test-Path $LockFile) {
    try {
        $PidText = Get-Content $LockFile -Raw -ErrorAction Stop
        $ProcId = [int]$PidText.Trim()
        $Proc = Get-Process -Id $ProcId -ErrorAction SilentlyContinue
        if ($Proc) {
            Stop-Process -Id $ProcId -Force
            Write-Host "Stopped EyeCare (pid $ProcId)." -ForegroundColor Green
            $Stopped = $true
        }
    } catch {
        # Lock held by live process; fall through to name-based search.
    }
}

if (-not $Stopped) {
    $Procs = Get-CimInstance Win32_Process -Filter "Name = 'python.exe'" |
        Where-Object {
            $_.CommandLine -match 'eye_care' -or $_.CommandLine -match 'EyeCare\.exe'
        }

    foreach ($Proc in $Procs) {
        Stop-Process -Id $Proc.ProcessId -Force -ErrorAction SilentlyContinue
        Write-Host "Stopped EyeCare (pid $($Proc.ProcessId))." -ForegroundColor Green
        $Stopped = $true
    }
}

$ExeProcs = Get-Process -Name "EyeCare" -ErrorAction SilentlyContinue
foreach ($Proc in $ExeProcs) {
    Stop-Process -Id $Proc.Id -Force -ErrorAction SilentlyContinue
    Write-Host "Stopped EyeCare.exe (pid $($Proc.Id))." -ForegroundColor Green
    $Stopped = $true
}

if (-not $Stopped) {
    Write-Host "No running EyeCare instance found."
}
