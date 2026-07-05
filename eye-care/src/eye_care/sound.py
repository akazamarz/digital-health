"""WAV playback for look-away and look-back chimes."""

from __future__ import annotations

import logging
from pathlib import Path

from playsound3 import playsound

from eye_care.paths import sound_path

LOOK_AWAY = "look_away.wav"
LOOK_BACK = "look_back.wav"


def play(name: str, logger: logging.Logger | None = None) -> None:
    path = sound_path(name)
    if not path.is_file():
        message = f"Sound file not found: {path}"
        if logger:
            logger.error(message)
        else:
            print(message, flush=True)
        return

    try:
        playsound(str(path), block=True)
    except Exception as exc:
        message = f"Failed to play {path}: {exc}"
        if logger:
            logger.error(message)
        else:
            print(message, flush=True)


def play_look_away(logger: logging.Logger | None = None) -> None:
    play(LOOK_AWAY, logger)


def play_look_back(logger: logging.Logger | None = None) -> None:
    play(LOOK_BACK, logger)
