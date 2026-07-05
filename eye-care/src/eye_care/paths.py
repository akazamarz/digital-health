"""Path resolution for dev, PyInstaller bundle, and install locations."""

from __future__ import annotations

import sys
from pathlib import Path


def project_root() -> Path:
    """Repository root (eye-care/)."""
    return Path(__file__).resolve().parents[2]


def bundle_root() -> Path:
    """Root of bundled resources (PyInstaller _MEIPASS or project root in dev)."""
    if getattr(sys, "frozen", False):
        return Path(sys._MEIPASS)
    return project_root()


def sounds_dir() -> Path:
    return bundle_root() / "assets" / "sounds"


def sound_path(name: str) -> Path:
    return sounds_dir() / name


def install_dir() -> Path:
    local_app = Path.home() / "AppData" / "Local" / "EyeCare"
    if sys.platform == "win32":
        return local_app
    return Path.home() / ".local" / "share" / "eye-care"


def log_path() -> Path:
    return install_dir() / "eye-care.log"


def lock_path() -> Path:
    return install_dir() / "eye-care.lock"
