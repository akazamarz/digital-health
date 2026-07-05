"""Main reminder loop for the 20-20-20 rule."""

from __future__ import annotations

import os
import time
from datetime import datetime

from eye_care import lock, sound
from eye_care.logging_config import setup_logging
from eye_care.scheduler import BREAK_SECONDS, CHUNK_SLEEP_SECONDS, next_trigger, seconds_until


def _debug_intervals() -> bool:
    return os.environ.get("EYE_CARE_DEBUG", "").strip() in {"1", "true", "yes"}


def _next_trigger(now: datetime) -> datetime:
    if not _debug_intervals():
        return next_trigger(now)

    # Debug: fire at the start of every minute.
    candidate = now.replace(second=0, microsecond=0)
    if candidate <= now:
        from datetime import timedelta

        candidate += timedelta(minutes=1)
    return candidate


def sleep_until(target: datetime, logger) -> None:
    """Sleep in chunks so clock drift and wake-from-sleep recover cleanly."""
    while True:
        remaining = seconds_until(target)
        if remaining <= 0:
            return

        time.sleep(min(remaining, CHUNK_SLEEP_SECONDS))


def run() -> None:
    lock.exit_if_locked()
    logger = setup_logging()
    logger.info("EyeCare started (pid=%s)", os.getpid())

    if _debug_intervals():
        logger.info("Debug mode: reminders every minute")

    while True:
        now = datetime.now()
        target = _next_trigger(now)
        logger.info("Next reminder at %s", target.strftime("%H:%M:%S"))

        sleep_until(target, logger)

        logger.info("Look away")
        sound.play_look_away(logger)

        time.sleep(BREAK_SECONDS)

        logger.info("Look back")
        sound.play_look_back(logger)


def main() -> None:
    run()


if __name__ == "__main__":
    main()
