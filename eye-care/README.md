# Eye Care — 20-20-20 Rule Reminder

Background reminder for the **20-20-20 rule**: every **20 minutes** (at **:00**, **:20**, **:40**), look away for **20 seconds**, then look back. Two chimes mark each cycle — a long tone to look away, a short tone to resume.

No GUI. No pause. Runs silently after install.

## Requirements (end users)

- Windows 10 or 11
- No Python installation required (uses a packaged `.exe`)

## Test before you ship

### 1. Quick sound check

```powershell
python -c "from eye_care.sound import play_look_away, play_look_back; play_look_away(); play_look_back()"
```

### 2. Full loop test (every 1 minute)

Runs the real app logic with a 1-minute interval instead of 20. Press **Ctrl+C** to stop.

```powershell
.\scripts\test-run.ps1
# or
python -m eye_care --debug
```

Watch the log while testing:

```powershell
Get-Content "$env:LOCALAPPDATA\EyeCare\eye-care.log" -Wait
```

You should hear **look_away** → 20 s silence → **look_back**, then again at the next minute mark.

### 3. Unit tests

```powershell
pytest
```

## Compile and ship

From the `eye-care` folder:

```powershell
# 1. Build standalone exe (bundles Python + your sounds — no Python needed on target PC)
.\scripts\build.ps1

# 2. Test the exe locally before installing
.\dist\EyeCare.exe --debug

# 3. Install (copies exe + registers logon scheduled task, normal 20-min schedule)
.\scripts\install.ps1

# 4. Uninstall when done
.\scripts\uninstall.ps1

# Check installation / running status anytime
.\scripts\status.ps1
```

To update after rebuilding:

```powershell
.\scripts\update.ps1
```

**Shipping:** copy `dist\EyeCare.exe` to another PC and run `install.ps1`, or zip `dist\EyeCare.exe` + `scripts\install.ps1` + `scripts\uninstall.ps1` together.

After install (production — no `--debug`):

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

# Run in dev mode (production 20-min schedule)
python -m eye_care

# Debug: fire every minute instead of every 20
python -m eye_care --debug
# or: .\scripts\test-run.ps1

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
