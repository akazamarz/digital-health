"""Clock-aligned scheduling for 20-minute eye-care reminders."""

from __future__ import annotations

from datetime import datetime, timedelta

TRIGGER_MINUTES = (0, 20, 40)
BREAK_SECONDS = 20
CHUNK_SLEEP_SECONDS = 30


def next_trigger(now: datetime) -> datetime:
    """Return the next :00, :20, or :40 boundary strictly after *now*."""
    for minute in TRIGGER_MINUTES:
        candidate = now.replace(minute=minute, second=0, microsecond=0)
        if candidate > now:
            return candidate

    next_hour = now.replace(minute=0, second=0, microsecond=0) + timedelta(hours=1)
    return next_hour


def seconds_until(target: datetime, now: datetime | None = None) -> float:
    """Seconds from *now* until *target* (minimum 0)."""
    if now is None:
        now = datetime.now()
    delta = (target - now).total_seconds()
    return max(0.0, delta)
