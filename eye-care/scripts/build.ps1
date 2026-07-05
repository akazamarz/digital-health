# Build EyeCare.exe with PyInstaller (no Python required on target machine).
$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

$VenvPython = Join-Path $Root ".venv\Scripts\python.exe"
$GenerateSounds = Join-Path $Root "scripts\generate_sounds.py"
$Spec = Join-Path $Root "build\eye-care.spec"

if (-not (Test-Path $VenvPython)) {
    python -m venv .venv
}

& $VenvPython -m pip install --upgrade pip
& $VenvPython -m pip install -r requirements-dev.txt

& $VenvPython $GenerateSounds
& $VenvPython -m PyInstaller $Spec --noconfirm --clean

$Exe = Join-Path $Root "dist\EyeCare.exe"
if (-not (Test-Path $Exe)) {
    throw "Build failed: $Exe not found"
}

$Info = Get-Item $Exe
Write-Host ""
Write-Host "Build complete:" -ForegroundColor Green
Write-Host "  Path: $($Info.FullName)"
Write-Host ("  Size: {0:N0} bytes" -f $Info.Length)
