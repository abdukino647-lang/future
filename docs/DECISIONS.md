# Decision Log

All architectural, environmental, and research decisions are logged here with date, decision, and rationale.

---

## 2026-12-02 — Phase 0: Hardware Baseline and Project Root
- **Decision:** Initialize the project repository directly in `/home/jambo/FUTURE/` (preserving `Implementation_Master_Plan_and_Agent_Guide.docx` and storing a copy at `docs/MASTER_PLAN.docx` plus searchable `docs/MASTER_PLAN.md`).
  - **Reason:** Keeps the active workspace as the repository root without breaking paths.
- **Hardware recorded (`docs/hardware.txt`):**
  - **CPU:** Intel(R) Core(TM) i5-5300U CPU @ 2.30 GHz — **2 physical cores / 4 logical threads** (`nproc = 4`). Use at most `cores - 1` (or `OMP_NUM_THREADS=2`) workers for parallel jobs.
  - **RAM:** 7.7 GiB total (`~2.8–3.3 GiB` available at idle desktop load).
  - **Swap:** **7.9 GiB swap partition already exists** on `/dev/sda5` (`swapon --show`), so creating an extra 8 GB `/swapfile` is unnecessary and would waste SSD space. Only `vm.swappiness=20` is needed (default was `60`).
  - **Disk:** `/dev/sda1` is 226 GB total with **48 GB available** (`78%` used) at the project workspace — above the 20 GB minimum free-space threshold.
- **Decision:** Check disk free space on the project path (`df -h .`) in `scripts/check.sh` and `scripts/diag.sh` (with fallback to `/`).
  - **Reason:** Inside isolated execution environments `/` may mount a smaller tmpfs overlay while `.` reflects the real `/dev/sda1` disk.
- **Decision:** Use `xgboost-cpu` instead of `xgboost` in `requirements.txt` alongside CPU-only `torch`.
  - **Reason:** Standard `xgboost` on Linux pulls `nvidia-nccl-cu12` (~321 MB) and CUDA wheel binaries (~125.6 MB), whereas `xgboost-cpu` provides the exact `xgboost` module at ~5.5 MB with zero GPU dependencies (matching Part 3.4 "No GPU libraries").
- **Decision:** Use Kali 2026.3 package names `iotop-c` (for `iotop`) and `docker-compose` (`2.40.3-3`, which supplies `docker compose` v2).
  - **Reason:** `iotop` and `docker-compose-v2` have no installation candidates in `kali-rolling` (`apt-cache policy`).
- **Decision:** Use **Docker on-demand** (`sudo systemctl disable docker`, started only in Phases 3/6/7, running **1 bank + attacker at a time** by default under hard `mem_limit`/`cpus`/`pids_limit` caps and `10m x 3` log rotation).
  - **Reason:** Keeps RAM/CPU overhead at **0 MB** during all ML/FL phases (1, 2, 4, 5, 8, 9, 10), caps testbed capture/demo to ~0.7–1.0 GB RAM with cgroup protection against runaway attack tools, protects the host firewall, and preserves 100% compatibility with the master plan.
