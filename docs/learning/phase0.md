# Phase 0 Learning Note: Environment, Safety, and Repository

## 1. What Was Built
In Phase 0 we set up the safety foundations and project skeleton for the research prototype:
- **Hardware baseline (`docs/hardware.txt`)**: Recorded your laptop's exact profile — Intel Core i5-5300U (2 physical cores / 4 threads, 2.30 GHz), 7.7 GiB RAM, 7.9 GiB swap partition on `/dev/sda5`, and 48 GB free disk space on `/dev/sda1`.
- **Resource safety scripts (`scripts/check.sh`, `scripts/run_limited.sh`, `scripts/diag.sh`)**:
  - `check.sh` verifies RAM, swap, disk, CPU load, temperature, Docker status, and Python version, and aborts if available RAM drops below 1,500 MB.
  - `run_limited.sh` wraps heavy commands with `systemd-run --user --scope` memory limits (`MemoryMax=5000M`, `MemorySwapMax=2G`), low CPU scheduling priority (`nice -n 10`), thread caps (`OMP_NUM_THREADS=2`), and timeouts.
  - `diag.sh` collects a timestamped diagnostic report into `logs/` whenever something goes wrong.
- **Project structure & standing rules**: Created `AGENTS.md` (operating rules), `docs/MASTER_PLAN.md` (searchable plan), `docs/DECISIONS.md` (decision log), `.gitignore`, `.env.example`, `configs/base.yaml`, `Makefile`, `pyproject.toml`, and `requirements.txt`.
- **Core utilities & tests**: Implemented `src/ids/utils/seed.py` (`set_seed`) and `src/ids/utils/config.py` (`load_config`, `load_base_config`) with automated unit tests in `tests/test_utils.py`.

## 2. How It Works
- **Isolated Python 3.11 (`.venv` via `uv`)**: Kali Linux ships Python 3.13 globally and protects system packages (`externally-managed-environment`). Using `uv` creates a self-contained Python 3.11 environment inside `.venv/` with exact pinned libraries without modifying the operating system's Python.
- **CPU-only PyTorch**: Installs PyTorch without multi-gigabyte CUDA/GPU libraries that your laptop does not use, saving RAM and SSD space.
- **Reproducibility**: `set_seed(seed)` fixes Python's `random`, `NumPy`, and `PyTorch` random generators together so experiments produce consistent, verifiable numbers.
- **OS hardening (`earlyoom`, `vm.swappiness=20`, Docker log rotation)**: Ensures that if a job ever tries to exhaust RAM, `earlyoom` terminates that single process before the laptop freezes, and Docker cannot fill your 125/226 GB disk with unbounded container logs.

## 3. Why These Choices Were Made
- **Why `uv` + Python 3.11 instead of system Python 3.13?** Machine-learning, federated learning (`flwr`), differential privacy (`opacus`), and flow-extraction (`nfstream`) libraries lag behind cutting-edge Python releases; Python 3.11 gives stable wheels for all phases.
- **Why keep an existing swap partition instead of making a second swapfile?** Your `/dev/sda5` already provides 7.9 GiB of swap, so adding an 8 GB `/swapfile` would waste disk space without adding safety; setting `vm.swappiness=20` simply tells Linux to prefer keeping active programs in RAM until needed.
- **Why strict runtime modes and `run_limited.sh`?** Running Docker testbed containers, model training, and Streamlit simultaneously on 7.7 GiB RAM causes swap thrashing and freezes. Separating work into Modes A, B, C, and D guarantees at least ~1 GB safety margin at all times.

## 4. Five Likely Examiner Questions & Short Answers

1. **Q: Why did you design custom resource wrappers and runtime modes instead of running all components together in real time?**
   **A:** Our research environment has 7.7 GiB of physical RAM and a dual-core CPU without a discrete GPU. Separating capture (Mode B), model training (Mode C), and replay/dashboard demo (Mode D) behind `run_limited.sh` and cgroup memory caps guarantees reproducible experiments without memory exhaustion or thermal throttling, while keeping identical modular interfaces for production deployment.

2. **Q: How do you ensure experiments are reproducible across runs and machines?**
   **A:** Every experiment reads parameters from versioned YAML configs (`configs/*.yaml`), fixes Python/NumPy/PyTorch RNG seeds via a single `set_seed()` utility, pins exact library versions in `requirements.lock`, logs decisions in `docs/DECISIONS.md`, and commits code/configs/small result summaries to Git while excluding raw datasets and secrets.

3. **Q: Why use a virtual environment with Python 3.11 and CPU-only PyTorch?**
   **A:** Kali Linux enforces PEP 668 (`externally-managed-environment`) on system Python 3.13, and specialised libraries such as Opacus, SHAP, Flower, and NFStream require stable 3.11 binary compatibility. CPU-only PyTorch avoids multi-gigabyte GPU dependencies on non-CUDA hardware and forces lightweight architectures (2-layer MLPs) suitable for modest bank edge hardware.

4. **Q: What security and safety guardrails prevent your testbed or responder from affecting real networks?**
   **A:** All testbed Docker bridges use `internal: true` on private RFC1918 subnets (`172.31.0.0/16`) with no external internet routing, dashboards bind strictly to `127.0.0.1`, secrets live in `.env` (gitignored), and the responder defaults to dry-run mode while enforcing an allow-list and subnet validation so host firewalls and external IPs are never touched.

5. **Q: Why did you build `AGENTS.md` and a decision log (`DECISIONS.md`) at the very start of the project?**
   **A:** Clear engineering governance ensures every architectural deviation (such as resource-driven choices), hardware constraint, and experimental parameter is transparently documented before any training begins, protecting scientific integrity and preventing accidental data leakage or fabricated results.
