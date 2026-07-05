"""Single-instance lock so only one reminder process runs."""

from __future__ import annotations

import atexit
import os
import sys

import portalocker

from eye_care.paths import install_dir, lock_path

_lock_handle = None


def acquire() -> bool:
    """Acquire the instance lock. Returns False if another instance is running."""
    global _lock_handle

    install_dir().mkdir(parents=True, exist_ok=True)
    path = lock_path()
    handle = open(path, "a+", encoding="utf-8")

    try:
        portalocker.lock(handle, portalocker.LOCK_EX | portalocker.LOCK_NB)
    except portalocker.exceptions.LockException:
        handle.close()
        return False

    handle.seek(0)
    handle.truncate()
    handle.write(str(os.getpid()))
    handle.flush()

    _lock_handle = handle
    atexit.register(release)
    return True


def release() -> None:
    global _lock_handle

    if _lock_handle is None:
        return

    try:
        portalocker.unlock(_lock_handle)
    except OSError:
        pass
    finally:
        _lock_handle.close()
        _lock_handle = None


def exit_if_locked() -> None:
    if not acquire():
        path = lock_path()
        pid = "unknown"
        try:
            pid = path.read_text(encoding="utf-8").strip() or "unknown"
        except OSError:
            pass
        print(
            f"EyeCare is already running (pid {pid}). "
            f"Stop it first with .\\scripts\\stop.ps1 or Task Manager.",
            file=sys.stderr,
        )
        sys.exit(0)
