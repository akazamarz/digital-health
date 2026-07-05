from datetime import datetime

from eye_care.scheduler import next_trigger, seconds_until


def test_next_trigger_before_first_boundary():
    now = datetime(2026, 7, 5, 12, 10, 30)
    assert next_trigger(now) == datetime(2026, 7, 5, 12, 20, 0)


def test_next_trigger_between_boundaries():
    now = datetime(2026, 7, 5, 12, 21, 0)
    assert next_trigger(now) == datetime(2026, 7, 5, 12, 40, 0)


def test_next_trigger_after_last_boundary():
    now = datetime(2026, 7, 5, 12, 55, 0)
    assert next_trigger(now) == datetime(2026, 7, 5, 13, 0, 0)


def test_next_trigger_on_boundary_is_next_slot():
    now = datetime(2026, 7, 5, 12, 20, 0)
    assert next_trigger(now) == datetime(2026, 7, 5, 12, 40, 0)


def test_next_trigger_late_in_hour():
    now = datetime(2026, 7, 5, 12, 40, 1)
    assert next_trigger(now) == datetime(2026, 7, 5, 13, 0, 0)


def test_seconds_until_future():
    now = datetime(2026, 7, 5, 12, 10, 0)
    target = datetime(2026, 7, 5, 12, 20, 0)
    assert seconds_until(target, now) == 600.0


def test_seconds_until_past_returns_zero():
    now = datetime(2026, 7, 5, 12, 25, 0)
    target = datetime(2026, 7, 5, 12, 20, 0)
    assert seconds_until(target, now) == 0.0
