"""Main reminder loop for the 20-20-20 rule."""

from __future__ import annotations

import argparse
import os
import time
from datetime import datetime, timedelta

from eye_care import lock, sound
from eye_care.logging_config import setup_logging
from eye_care.scheduler import BREAK_SECONDS, CHUNK_SLEEP_SECONDS, next_trigger, seconds_until

_debug_mode = False


def _debug_intervals() -> bool:
    return _debug_mode


def _next_trigger(now: datetime) -> datetime:
    if not _debug_intervals():
        return next_trigger(now)

    # Debug: fire at the start of every minute.
    candidate = now.replace(second=0, microsecond=0)
    if candidate <= now:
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


def _parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Eye Care 20-20-20 background reminder")
    parser.add_argument(
        "--debug",
        action="store_true",
        help="Fire reminders every minute instead of every 20 (for testing)",
    )
    return parser.parse_args()


def main() -> None:
    global _debug_mode

    args = _parse_args()
    env_debug = os.environ.get("EYE_CARE_DEBUG", "").strip().lower() in {"1", "true", "yes"}
    _debug_mode = args.debug or env_debug
    run()


if __name__ == "__main__":
    main()
