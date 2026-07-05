"""File logging for the background service."""

from __future__ import annotations

import logging
from logging.handlers import RotatingFileHandler

from eye_care.paths import install_dir, log_path

LOG_MAX_BYTES = 1_048_576
LOG_BACKUP_COUNT = 2


def setup_logging() -> logging.Logger:
    install_dir().mkdir(parents=True, exist_ok=True)

    logger = logging.getLogger("eye_care")
    logger.setLevel(logging.INFO)

    if logger.handlers:
        return logger

    handler = RotatingFileHandler(
        log_path(),
        maxBytes=LOG_MAX_BYTES,
        backupCount=LOG_BACKUP_COUNT,
        encoding="utf-8",
    )
    handler.setFormatter(
        logging.Formatter("%(asctime)s [%(levelname)s] %(message)s")
    )
    logger.addHandler(handler)
    return logger
