# Eye Care — 20-20-20 Rule Reminder

Background reminder for the **20-20-20 rule**: every **20 minutes** (at **:00**, **:20**, **:40**), look away for **20 seconds**, then look back. Two chimes mark each cycle — a long tone to look away, a short tone to resume.

No GUI. No pause. Runs silently after install.

## Requirements (end users)

- Windows 10 or 11
- No Python installation required (uses a packaged `.exe`)

## Quick start

From the `eye-care` folder in PowerShell:

```powershell
# 1. Build the executable
.\scripts\build.ps1

# 2. Install (copies exe + registers logon scheduled task)
.\scripts\install.ps1

# 3. Uninstall when done
.\scripts\uninstall.ps1
```

After install:

- **Executable:** `%LOCALAPPDATA%\EyeCare\EyeCare.exe`
- **Log file:** `%LOCALAPPDATA%\EyeCare\eye-care.log`
- **Task name:** `EyeCare` (runs at user logon)

To update after rebuilding:

```powershell
.\scripts\update.ps1
```

## How timing works

The app computes the next clock boundary at **:00**, **:20**, or **:40**, waits until that moment, then:

1. Plays `look_away.wav` (long chime)
2. Waits 20 seconds
3. Plays `look_back.wav` (short chime)
4. Repeats

Sleep/wake is handled by sleeping in short chunks and rechecking the clock.

## Developer setup

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements-dev.txt   # editable install puts eye_care on PYTHONPATH

# Generate placeholder sounds
python scripts\generate_sounds.py

# Run in dev mode
python -m eye_care

# Debug: fire every minute instead of every 20
$env:EYE_CARE_DEBUG = "1"
python -m eye_care

# Tests (use pytest — do not run test files directly with python)
pytest
```

## Project layout

```text
eye-care/
├── src/eye_care/       # Application code
├── assets/sounds/    # WAV chimes (bundled into exe)
├── build/              # PyInstaller spec
├── scripts/            # build, install, uninstall, update
├── tests/
└── packaging/systemd/  # Linux service template (future)
```

## Sounds

Replace the generated placeholder WAV files in `assets/sounds/` with your preferred chimes, then rebuild:

- `look_away.wav` — long chime (~1–2 s)
- `look_back.wav` — short chime (~0.3–0.5 s)

## Linux (future)

The Python code is cross-platform. Linux install will use a systemd user service (`packaging/systemd/eye-care.service`) and shell install scripts.
