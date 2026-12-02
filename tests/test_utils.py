"""Unit tests for Phase 0 core utilities (seed and YAML config)."""

from __future__ import annotations

import random
from pathlib import Path

import numpy as np
import pytest

from ids.utils.config import load_base_config, load_config
from ids.utils.seed import set_seed


def test_set_seed_reproducible_stdlib_and_numpy() -> None:
    set_seed(123)
    py_a = [random.random() for _ in range(5)]
    np_a = np.random.rand(5)

    set_seed(123)
    py_b = [random.random() for _ in range(5)]
    np_b = np.random.rand(5)

    assert py_a == py_b
    assert np.allclose(np_a, np_b)


def test_set_seed_reproducible_torch_if_available() -> None:
    torch = pytest.importorskip("torch")
    set_seed(99)
    t_a = torch.rand(4)
    set_seed(99)
    t_b = torch.rand(4)
    assert torch.equal(t_a, t_b)


def test_set_seed_rejects_negative() -> None:
    with pytest.raises(ValueError):
        set_seed(-1)


def test_load_base_config() -> None:
    cfg = load_base_config()
    assert cfg["project"]["name"] == "bank-fl-ids"
    assert cfg["resources"]["max_sample_rows"] == 300000
    assert cfg["testbed"]["subnet_cidr"] == "172.31.0.0/16"
    assert set(cfg["testbed"]["banks"].keys()) == {"A", "B", "C"}


def test_load_config_custom_and_missing(tmp_path: Path) -> None:
    sample = tmp_path / "exp.yaml"
    sample.write_text("seed: 7\nalgorithm: fedavg\n", encoding="utf-8")
    loaded = load_config(sample)
    assert loaded == {"seed": 7, "algorithm": "fedavg"}

    with pytest.raises(FileNotFoundError):
        load_config(tmp_path / "does_not_exist.yaml")
