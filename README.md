# Quantum-Safe, Federated and Explainable AI Defence Framework for Rwandan Banks

Research prototype implementing federated intrusion detection, differential privacy, adversarial robustness, drift adaptation, SHAP plain-language explanations, risk-tiered automated response, and a post-quantum (ML-KEM-768 hybrid) model update channel — engineered to run safely on a modest 8 GB RAM / 2.3 GHz Kali Linux laptop.

## Quick Start

```bash
source .venv/bin/activate
make check      # Check RAM, swap, disk, CPU temp, Docker, Python
make test       # Run unit tests and ruff checks
make diag       # Capture a diagnostic report under logs/
```

## Runtime Modes (Never Mix Modes)

| Mode | Purpose | Expected RAM |
| --- | --- | --- |
| **A: Develop** | Coding, unit tests, small checks | 3–4 GB |
| **B: Capture** | Docker bank testbed + `tcpdump` (no training) | 4.5–5.5 GB |
| **C: Train** | One training/feature job via `scripts/run_limited.sh` (testbed stopped) | Up to 5.5 GB |
| **D: Demo** | One bank testbed + replay detector + dashboard + responder | 5–6 GB |

## Phase Status

| Phase | Name | Mode | Status |
| --- | --- | --- | --- |
| 0 | Environment, safety and repository | A | In progress |
| 1 | Public dataset baseline (CICIDS2017 & UNSW-NB15) | C | Pending |
| 2 | Federated simulator and Flower demo | C | Pending |
| 3 | Docker testbed and own dataset | B then C | Pending |
| 4 | Models and SHAP on testbed data (Tier 1 complete) | C | Pending |
| 5 | Privacy, robustness and drift | C | Pending |
| 6 | Detector, alerts, dashboard and responder | A, D | Pending |
| 7 | Response experiments and analyst study | D | Pending |
| 8 | Post-quantum prototype and agent-SOC design | C | Pending |
| 9 | Final experiments, statistics, figures, reproducibility | C | Pending |
| 10 | Thesis, defence, publication and release | A | Pending |

## Key Documentation

- [docs/MASTER_PLAN.md](docs/MASTER_PLAN.md) — Searchable Markdown copy of the master plan
- [AGENTS.md](AGENTS.md) — Standing agent operating rules
- [docs/DECISIONS.md](docs/DECISIONS.md) — Architectural and experimental decision log
- [docs/hardware.txt](docs/hardware.txt) — Baseline laptop hardware audit
- [docs/learning/phase0.md](docs/learning/phase0.md) — Phase 0 plain-English study note & examiner Q&A

## Repository Layout

- `configs/` — YAML configs (`base.yaml`, `experiments/`, playbooks, explanations, allowlist)
- `data/` — Local datasets & captures (`raw/`, `interim/`, `processed/`, `pcaps/`, gitignored)
- `testbed/` — Docker Compose banks, traffic generators, attacker, and YAML attack schedules
- `src/ids/` — Python 3.11 research & runtime modules (`data/`, `models/`, `fl/`, `privacy/`, `robust/`, `explain/`, `drift/`, `detect/`, `respond/`, `pq/`, `dashboard/`, `eval/`, `utils/`)
- `scripts/` — Resource guard (`run_limited.sh`), hardware check (`check.sh`), diagnostics (`diag.sh`)
- `notebooks/` — Exploration and figure notebooks only (no core logic)
- `results/` — Small CSV/JSON metrics and thesis figures (`results/figures/`)
- `models/` — Saved global model packages (large binaries excluded from Git)
- `logs/` — Runtime and diagnostic logs (gitignored)
- `tests/` — Automated unit, leakage, and smoke tests (`pytest`)
