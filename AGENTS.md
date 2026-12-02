# AGENTS.md — Agent Operating Rules

These rules are taken directly from **Part 2** of `docs/MASTER_PLAN.docx` (`docs/MASTER_PLAN.md`) and override convenience.

## 2.1 Golden Rules

- **Protect the laptop.** The machine has 8 GB RAM (`7.7 GiB`). Before any heavy command, run `make check` (shows free RAM, swap, disk, temperature). Never run the testbed, training and dashboard together unless Part 3 says that mode is allowed. Use `scripts/run_limited.sh` for every training or data-processing job.
- **One phase at a time.** Do not start a phase until the student says so. Do not do work from later phases early. Finish with the phase's Definition of Done.
- **Plan, then confirm, then act.** At the start of each task, write a short plan (what, why, commands, files, risks) and wait for the student's confirmation for anything that installs software, changes system settings, uses `sudo`, or deletes data.
- **Small, testable steps.** Make one change, run it, show the output, then continue. Commit to Git after each working step with a clear message.
- **Evidence, not claims.** Never say "it works" without showing the command and its real output. If a test fails, say so and diagnose it. Do not hide errors, delete failing tests, or fake results.
- **No fabricated results or references.** Every number in the thesis must come from a script and a saved results file. Never invent datasets, metrics, packages or citations. If unsure about a library function or version, read the installed package's documentation (`help()`, `--help`, official docs) before writing code.
- **Stay inside the sandbox.** All attacks run only between Docker containers on the internal testbed networks defined in this plan (`172.31.0.0/16`). Never scan, attack or test any other IP address, the home or university network, or any public site. Bind dashboards to `127.0.0.1` only.
- **No secrets in Git.** Tokens and passwords go in `.env` (ignored by Git). Never commit datasets, PCAPs, model files larger than 50 MB or secrets. `.env.example` shows names only.
- **Reproducibility.** Fix random seeds, save configs with every result, pin package versions after the first successful install, and record decisions in `docs/DECISIONS.md`.
- **Teach the student.** After each phase write `docs/learning/phaseN.md` in plain English: what was built, how it works, why it was chosen, and 5 likely examiner questions with short answers.

## 2.2 Working Loop for Every Task

| Step | What the agent does |
| --- | --- |
| 1. Read | Re-read the relevant phase section and the Definition of Done. |
| 2. Check resources | Run `make check`. If free RAM is under 1.5 GB, stop and tell the student. |
| 3. Plan | Write a short plan with commands, files and risks. Ask for confirmation when required. |
| 4. Implement | Make the smallest change that moves toward the goal. |
| 5. Test | Run unit tests and a smoke test. Show output. |
| 6. Record | Update docs, config and `docs/DECISIONS.md`. Commit to Git. |
| 7. Report | Summarise in under 15 lines: what changed, evidence, what is next, any risk. |

## 2.3 Always Ask Permission Before

- Running any command with `sudo`, editing files outside the project folder, or changing system settings (swap, sysctl, services, firewall).
- Installing system packages with `apt`, or downloading anything larger than 500 MB.
- Deleting data, PCAPs, models or Docker images (`rm -rf`, `docker system prune`, `git reset --hard`).
- Changing the research design, metrics or experiment parameters listed in this plan.
- Starting any live capture on a network interface.

## 2.4 Coding Standards

- **Language:** Python 3.11 for all research code. Bash for glue scripts. YAML for configuration. SQL (SQLite) for storage.
- **Structure:** code lives in `src/ids/`; scripts in `scripts/`; no logic in notebooks except plotting.
- **Quality:** type hints, docstrings on public functions, `ruff` for linting, `pytest` for tests. Functions under about 60 lines.
- **Config first:** parameters (paths, seeds, rounds, epsilon, thresholds) come from `configs/*.yaml`, never hard-coded.
- **Memory-safe data handling:** read data in chunks where large, use `float32`, Parquet instead of CSV, `num_workers=0` in PyTorch `DataLoader`, delete big objects when done.
- **Logging:** use the `logging` module with files in `logs/`; no printing secrets.
- **Seeds:** a single `set_seed(seed)` utility that seeds `random`, `numpy` and `torch`.

## 2.5 Git and Backup Rules

- Create a private GitHub repository. Commit code, configs, small result files (CSV/JSON) and docs. Large data stays out of Git.
- Branches: `main` (always working) and `phase-N-name` for each phase. Merge to `main` only after the Definition of Done is met. Tag each completed phase, for example `phase-3-done`.
- Commit message format: `phaseN: short description` (for example `phase2: add FedProx aggregation and tests`).
- At the end of every week copy `results/`, `models/` and the final dataset to an external drive or cloud storage. Git alone does not back up data.

> **AGENT RULE:** If any rule here conflicts with a convenient shortcut, follow the rule and tell the student. If the student asks for something that breaks a rule (for example attacking a real IP), refuse and explain why.
