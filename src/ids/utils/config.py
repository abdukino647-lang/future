"""YAML configuration loader utilities."""

from __future__ import annotations

from pathlib import Path
from typing import Any

import yaml

DEFAULT_BASE_CONFIG = Path("configs/base.yaml")


def load_config(path: str | Path) -> dict[str, Any]:
    """Load a YAML configuration file into a Python dictionary."""
    cfg_path = Path(path)
    if not cfg_path.exists():
        raise FileNotFoundError(f"Config file not found: {cfg_path}")

    with cfg_path.open("r", encoding="utf-8") as fh:
        data = yaml.safe_load(fh)

    if data is None:
        return {}
    if not isinstance(data, dict):
        raise ValueError(f"Expected YAML mapping at top level in {cfg_path}")
    return data


def load_base_config(path: str | Path = DEFAULT_BASE_CONFIG) -> dict[str, Any]:
    """Load the default project base configuration."""
    return load_config(path)
