MASTER'S RESEARCH PROJECT

IMPLEMENTATION MASTER PLAN
AND AGENT OPERATING GUIDE

A Quantum-Safe, Federated and Explainable AI Defence Framework with Human-Supervised Automated Incident Response for Rwandan Banks
Prepared for: the VS Code AI coding agent and the project owner (moderator)
Target machine: Kali Linux, 8 GB RAM, 125 GB SSD, 2.3 GHz CPU
Principle: free tools only, one heavy job at a time, never freeze the laptop
Version 1.0
November 2026

TABLE OF CONTENTS

# HOW TO USE THIS DOCUMENT
This document is the single source of truth for building the project "A Quantum-Safe, Federated and Explainable AI Defence Framework with Human-Supervised Automated Incident Response for Rwandan Banks" on one modest laptop. It is written for two readers:
- The AI coding agent in VS Code (the builder). It must read the whole document, follow Part 2 (operating rules) strictly, and work through the phases in Part 6 in order.
- The project owner, a master's student (the moderator). You do not need to be an expert coder. Your job is to give the agent one phase at a time, check the evidence it shows you using the Moderator check boxes, and keep the project safe. Each phase also produces a short learning note so you can explain every part of the system at your defence.
### Quick start for the student
- Create the project folder and put this Word file (or a Markdown copy of it) in docs/MASTER_PLAN.docx. Ask the agent to also keep a Markdown copy at docs/MASTER_PLAN.md that it can search easily.
- Open the folder in VS Code and start the agent. Paste the Starter Prompt from Appendix A.
- Ask the agent to create AGENTS.md (or the file name your agent uses for standing instructions) from Part 2. This makes the rules permanent.
- Work one phase at a time. At the start of each phase paste the phase prompt from Appendix A. At the end, run the Moderator check and only then say "continue".
- Commit to Git after every working step. If something breaks, use Part 9 (Troubleshooting) before asking for help.

```text
WARNING
Your laptop has 8 GB of RAM and a 125 GB SSD. The biggest risk to this project is not the science. It is the laptop freezing and losing your work. Part 3 (Resource Safety) is mandatory reading for the agent and must be applied in Phase 0 before anything heavy is installed.
```

### Document map

| Part | Content | Who uses it |
| --- | --- | --- |
| 1 | Project overview: what we build, what problem it solves, how alerts and response work | Both |
| 2 | Agent operating rules (copy into AGENTS.md) | Agent |
| 3 | Hardware profile and resource safety plan | Agent + student |
| 4 | Technology stack: every tool, why, cost, fallback | Both |
| 5 | Repository structure, configuration and Makefile | Agent |
| 6 | Phase-by-phase implementation plan (Phases 0 to 10) | Agent (student checks) |
| 7 | Operating the finished system: users, alerts, response | Student, analysts |
| 8 | Testing and quality | Agent |
| 9 | Troubleshooting guide | Both |
| 10 | After the project: what comes next | Student |
| Appx | Prompts, command cheat sheet, code skeletons, schemas, glossary, master checklist | Both |

# PART 1: PROJECT OVERVIEW
## 1.1 What We Are Building
We are building a research prototype of a cyber defence system for banks. Several simulated banks each watch their own network traffic with an AI model. The banks learn together using federated learning: they share only model updates, never raw traffic. When the AI detects an attack, the system creates an alert that explains why in plain language, and proposes or performs a response such as blocking an attacker. Low-risk responses run automatically; high-risk responses wait for a human analyst to approve.
### The problems it solves
- Banks cannot share raw logs because of confidentiality and data protection law, so each bank defends alone. Federated learning lets them learn from each other without sharing data.
- Published AI results use foreign, old datasets. We create a banking-oriented local testbed and dataset.
- Security teams are small and overloaded. Explained alerts and risk-tiered automation reduce analyst workload and speed up containment.
- Future threats. We test attacks on the AI itself (evasion, poisoning), add differential privacy, and prototype post-quantum protection of model updates.
## 1.2 What the Finished Project Must Produce

| ID | Deliverable | Where in this plan |
| --- | --- | --- |
| D1 | Banking testbed (Docker) and labelled dataset with documentation | Phase 3 |
| D2 | Federated intrusion detection models plus single-bank and centralised baselines | Phases 1, 2, 4 |
| D3 | Privacy (differential privacy) and robustness (evasion, poisoning, drift) results | Phase 5 |
| D4 | Explainable alerts, SOC dashboard, risk-tiered response engine, analyst study | Phases 6, 7 |
| D5 | Post-quantum (ML-KEM hybrid) prototype for model updates | Phase 8 |
| D6 | Reference architecture and 20-year roadmap, agent-assisted SOC design | Phases 8, 10 |
| D7 | Thesis, paper(s), reproducibility package | Phases 9, 10 |

## 1.3 System Overview

Figure 1: End-to-end pipeline of the system (build phase and operate phase)
The system has two phases. In the build phase we generate traffic in a Docker testbed, capture it, turn it into features, label it, and train the federated model. In the operate phase the trained model is loaded into a detector that creates alerts, stores them in a database, shows them on a dashboard, and passes approved actions to a responder that acts on the testbed.
## 1.4 How an Attack Is Detected, Reported and Handled (Alert Lifecycle)
This is the most important story of the project. Every component exists to support one of these steps.
- Attack happens. The attacker container launches an attack (for example password guessing) against a simulated bank's gateway.
- Traffic is observed. The testbed network is monitored. Packets are grouped into flows and turned into numbers (features) such as packet counts, durations and byte rates.
- AI scores the flow. The detector loads the current global model and gives each flow a score and a predicted class (normal, scan, brute force, and so on).
- Flows are grouped into an incident. To avoid flooding the analyst, flows from the same source, class and bank within a 30-second window become one incident with a count.
- Explanation is generated. SHAP finds the features that pushed the score up. A template turns them into a sentence, for example: "Many failed login requests from one source in a short time."
- Alert is stored and shown. The incident is written to the SQLite database with its risk level and proposed action. The dashboard shows it immediately. Optional notifications go to the desktop, Telegram or a local email inbox.
- Decision. Low-risk actions (for example tag and rate-limit) run automatically. Medium-risk actions (for example block the attacking IP) run automatically with immediate notification and an undo button. High-risk actions (for example isolate a server) wait on the dashboard for an analyst to press Approve or Reject.
- Response is executed and verified. The responder runs the action against the Docker testbed, checks that the attack is contained, and writes everything to an audit log.
- Metrics are recorded. Time to detect, time to respond, time to contain, false actions, and analyst decisions are saved for the thesis.
## 1.5 Users and Roles

| Role | What they do | How they interact |
| --- | --- | --- |
| SOC analyst | Reviews incidents, reads explanations, approves or rejects high-risk actions | Dashboard (Alerts, Incident detail, Approvals) |
| Security manager | Watches overall health, trends, privacy budget, model version, response times | Dashboard (Metrics page) |
| Researcher / admin (the student) | Starts and stops the testbed, runs experiments, retrains models, exports results | Terminal commands via make targets, notebooks |
| Study participant | Triages sample alerts with and without explanations during the analyst study | Dashboard in Study Mode |
| Bank (federated client) | Trains locally and shares only model updates | Automated by the training code |

## 1.6 Scope Guardrails and Approved Deviations from the Proposal
The research proposal listed some tools that are too heavy for an 8 GB laptop. The following changes are approved. They must be recorded in the thesis as design decisions with the reasons given.

| Proposal item | Implementation decision | Reason |
| --- | --- | --- |
| Wazuh for response actions | Custom Python responder with a clean action interface (dry-run, execute, verify, rollback). Wazuh is documented as a pluggable backend, not run. | The full Wazuh stack (manager, indexer, dashboard) needs more RAM than is available. |
| Flower as the training framework | A small custom FL simulator (pure PyTorch, single process) for all experiments, plus a Flower demonstration with real server and client processes on localhost to prove deployability. Results from both are compared once as a sanity check. | Flower simulation uses extra memory and its API changes between versions. A simple simulator gives full control for privacy and attack experiments. |
| LSTM candidate model | Optional. Main models are a small MLP (federated), XGBoost (baseline and tree SHAP) and an autoencoder (unknown-attack detection, optional). | LSTM needs sequence data and more compute. The proposal listed it only as a candidate. |
| Metasploit for attacks | nmap, hydra, sqlmap, hping3 and custom Python scripts inside one attacker container. | Metasploit is large. These tools cover the planned MITRE ATT&CK techniques. |
| Zeek and CICFlowMeter | NFStream (Python) for flow features. Suricata used offline on PCAPs as a rule-based baseline. | NFStream installs with pip and has a small footprint. CICFlowMeter needs Java and is fragile. |
| Real-time everything | Primary evidence comes from recorded traffic replayed through the detector. A short live demonstration is done for one bank. | Running capture, detection, dashboard and training together would exceed 8 GB. |


```text
NOTE
If a supervisor asks why these choices were made, the answer is: the framework is modular, the interfaces are the same, and the choices were driven by the documented resource limits of the research environment. This is acceptable and honest as long as it is stated in the Limitations section.
```

# PART 2: AGENT OPERATING RULES
Agent: copy this entire part into `AGENTS.md` at the repository root (and into `.github/copilot-instructions.md` or `CLAUDE.md` if your tool uses them). These rules override convenience.
## 2.1 Golden Rules
- Protect the laptop. The machine has 8 GB RAM. Before any heavy command, run make check (shows free RAM, swap, disk, temperature). Never run the testbed, training and dashboard together unless Part 3 says that mode is allowed. Use scripts/run_limited.sh for every training or data-processing job.
- One phase at a time. Do not start a phase until the student says so. Do not do work from later phases early. Finish with the phase's Definition of Done.
- Plan, then confirm, then act. At the start of each task, write a short plan (what, why, commands, files, risks) and wait for the student's confirmation for anything that installs software, changes system settings, uses sudo, or deletes data.
- Small, testable steps. Make one change, run it, show the output, then continue. Commit to Git after each working step with a clear message.
- Evidence, not claims. Never say "it works" without showing the command and its real output. If a test fails, say so and diagnose it. Do not hide errors, delete failing tests, or fake results.
- No fabricated results or references. Every number in the thesis must come from a script and a saved results file. Never invent datasets, metrics, packages or citations. If unsure about a library function or version, read the installed package's documentation (help(), --help, official docs) before writing code.
- Stay inside the sandbox. All attacks run only between Docker containers on the internal testbed networks defined in this plan. Never scan, attack or test any other IP address, the home or university network, or any public site. Bind dashboards to 127.0.0.1 only.
- No secrets in Git. Tokens and passwords go in .env (ignored by Git). Never commit datasets, PCAPs, model files larger than 50 MB or secrets. .env.example shows names only.
- Reproducibility. Fix random seeds, save configs with every result, pin package versions after the first successful install, and record decisions in docs/DECISIONS.md.
- Teach the student. After each phase write docs/learning/phaseN.md in plain English: what was built, how it works, why it was chosen, and 5 likely examiner questions with short answers.
## 2.2 Working Loop for Every Task

| Step | What the agent does |
| --- | --- |
| 1. Read | Re-read the relevant phase section and the Definition of Done. |
| 2. Check resources | Run make check. If free RAM is under 1.5 GB, stop and tell the student. |
| 3. Plan | Write a short plan with commands, files and risks. Ask for confirmation when required. |
| 4. Implement | Make the smallest change that moves toward the goal. |
| 5. Test | Run unit tests and a smoke test. Show output. |
| 6. Record | Update docs, config and docs/DECISIONS.md. Commit to Git. |
| 7. Report | Summarise in under 15 lines: what changed, evidence, what is next, any risk. |

## 2.3 Always Ask Permission Before
- Running any command with sudo, editing files outside the project folder, or changing system settings (swap, sysctl, services, firewall).
- Installing system packages with apt, or downloading anything larger than 500 MB.
- Deleting data, PCAPs, models or Docker images (rm -rf, docker system prune, git reset --hard).
- Changing the research design, metrics or experiment parameters listed in this plan.
- Starting any live capture on a network interface.
## 2.4 Coding Standards
- Language: Python 3.11 for all research code. Bash for glue scripts. YAML for configuration. SQL (SQLite) for storage.
- Structure: code lives in src/ids/; scripts in scripts/; no logic in notebooks except plotting.
- Quality: type hints, docstrings on public functions, ruff for linting, pytest for tests. Functions under about 60 lines.
- Config first: parameters (paths, seeds, rounds, epsilon, thresholds) come from configs/*.yaml, never hard-coded.
- Memory-safe data handling: read data in chunks where large, use float32, Parquet instead of CSV, num_workers=0 in PyTorch DataLoader, delete big objects when done.
- Logging: use the logging module with files in logs/; no printing secrets.
- Seeds: a single set_seed(seed) utility that seeds random, numpy and torch.
## 2.5 Git and Backup Rules
- Create a private GitHub repository. Commit code, configs, small result files (CSV/JSON) and docs. Large data stays out of Git.
- Branches: main (always working) and phase-N-name for each phase. Merge to main only after the Definition of Done is met. Tag each completed phase, for example phase-3-done.
- Commit message format: phaseN: short description (for example phase2: add FedProx aggregation and tests).
- At the end of every week copy results/, models/ and the final dataset to an external drive or cloud storage. Git alone does not back up data.

```text
AGENT RULE
If any rule here conflicts with a convenient shortcut, follow the rule and tell the student. If the student asks for something that breaks a rule (for example attacking a real IP), refuse and explain why.
```

# PART 3: HARDWARE PROFILE AND RESOURCE SAFETY PLAN
## 3.1 The Machine and What It Means

| Resource | Value | Consequence for the project |
| --- | --- | --- |
| Operating system | Kali Linux (Debian-based) | Use apt for system tools, Python virtual environments for libraries, Docker for the testbed. |
| RAM | 8 GB | Tight. Kali desktop and VS Code can use 2.5 to 3 GB alone. Heavy jobs must be run one at a time with limits. |
| Storage | 125 GB SSD | Keep at least 20 GB free at all times. Delete PCAPs after feature extraction. Do not download raw PCAP datasets. |
| CPU | 2.3 GHz (core count not stated) | Agent must run nproc and lscpu in Phase 0. Assume 2 to 4 cores. Use at most cores - 1 workers. Plan for slow, steady runs. |
| GPU | None assumed | Use CPU-only PyTorch. Keep models small (MLP with 64 to 128 units). Free Google Colab or Kaggle may be used for optional heavy runs. |

## 3.2 Runtime Modes (Never Mix Them)
The most effective way to prevent freezing is to run only one heavy activity at a time. The project uses four runtime modes. The agent must tell the student which mode is active before starting any job.

| Mode | What runs | Expected RAM use | When |
| --- | --- | --- | --- |
| A: Develop | VS Code, terminal, small tests, notebooks with sampled data | 3 to 4 GB | Writing code, small experiments |
| B: Capture | Docker testbed (3 banks + attacker) and tcpdump. No training. | 4.5 to 5.5 GB | Phase 3 data generation |
| C: Train | One training or processing job under run_limited.sh. Testbed is stopped. | Up to 5.5 GB for the job | Phases 1, 2, 4, 5, 9 |
| D: Demo | Testbed for one bank, detector, dashboard, responder. Tiny model. No training. | 5 to 6 GB | Phases 6, 7 and the defence |

Table 3.1: Approximate memory budget

| Component | Budget |
| --- | --- |
| Kali desktop + VS Code + browser (few tabs) | 2.5 to 3.0 GB |
| Docker daemon | 0.3 GB |
| Each bank gateway container (limit) | 192 MB |
| Each traffic generator container (limit) | 128 MB |
| Attacker container (limit) | 384 MB |
| Training job (MLP, sampled data) | 1.5 to 3.0 GB |
| Streamlit dashboard + detector + responder | 0.6 to 0.9 GB |
| Safety margin (never use) | At least 1 GB |

## 3.3 One-Time System Hardening (Phase 0)
These commands protect the laptop from freezing. The agent must show each command, explain it in one line, and wait for the student to confirm, because they use sudo.
### Step 1: Record the hardware

```text
nproc; lscpu \| head -20; free -h; df -h /; swapon --show; uname -a
python3 --version; lsb_release -a 2>/dev/null \|\| cat /etc/os-release
```

### Step 2: Make sure there is enough swap (about 8 GB total)
Swap is slower than RAM but prevents sudden crashes. Check existing swap first. If total swap is under 6 GB, add a swap file.

```text
sudo fallocate -l 8G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' \| sudo tee -a /etc/fstab
echo 'vm.swappiness=20' \| sudo tee /etc/sysctl.d/99-swap.conf
sudo sysctl --system
```

### Step 3: Install an out-of-memory guard (earlyoom)
earlyoom kills the heaviest process before the whole system freezes, so you lose one job instead of the laptop. Check man earlyoom for the exact options on this version.

```text
sudo apt update && sudo apt install -y earlyoom
sudo systemctl enable --now earlyoom
systemctl status earlyoom --no-pager
```

### Step 4: Install base tools

```text
sudo apt install -y git build-essential cmake pkg-config curl wget htop iotop \
tcpdump libpcap-dev python3-dev python3-venv jq sqlite3 lm-sensors tree make \
suricata
# Docker (verify package names with: apt search docker)
sudo apt install -y docker.io
sudo systemctl enable --now docker
sudo usermod -aG docker $USER      # then log out and log in again
docker compose version \|\| sudo apt install -y docker-compose-v2 \|\| sudo apt install -y docker-compose
```

### Step 5: Limit Docker logs (stops disk filling)

```text
# /etc/docker/daemon.json
{ "log-driver": "json-file", "log-opts": { "max-size": "10m", "max-file": "3" } }
# then: sudo systemctl restart docker
```

### Step 6: Python with uv (handles Python 3.11 cleanly on Kali)

```text
curl -LsSf https://astral.sh/uv/install.sh \| sh
uv python install 3.11
uv venv --python 3.11 .venv
source .venv/bin/activate
python --version      # must show 3.11.x
```


```text
NOTE
Kali often ships a newer system Python than machine-learning libraries support, and it blocks global pip install. That is why every project command runs inside .venv created with Python 3.11. Never use --break-system-packages.
```

### Step 7: Reduce desktop load
- Use the XFCE desktop (lighter than GNOME). Disable desktop effects, animations and unused startup applications.
- Keep VS Code extensions to the essentials (Python, Pylance, Docker, YAML, GitLens optional). The AI agent itself runs in the cloud, so it does not use laptop RAM.
- Use one browser with few tabs. Close it during training.
- Put the laptop on a hard surface with free airflow. Check temperature with sensors.
## 3.4 Rules for Heavy Jobs
- Always use the wrapper. Run training, feature extraction and large processing as scripts/run_limited.sh <command> (Appendix E). It applies a memory cap, lower CPU priority and a timeout.
- Sample before scaling. Start every new pipeline on 5 percent of the data. Only scale up if memory stays below 70 percent.
- Limit dataset size. Use a stratified sample of at most 300,000 rows per public dataset for federated experiments. Keep the full file only for the centralised reference if memory allows.
- Memory-friendly data. Read CSV in chunks, convert to float32, save as Parquet, drop unused columns immediately, call del and gc.collect() after large steps.
- Small models. MLP with 2 hidden layers of 64 to 128 units, batch size 256 to 512, num_workers=0. No GPU libraries.
- One job at a time. Do not run two experiments in parallel. Use a queue script that runs configs one after another.
- Checkpoint often. Save results after each experiment run (CSV/JSON) and model checkpoints each few rounds so a crash loses minutes, not hours.
- Stop conditions. If available RAM drops under 1 GB, swap used exceeds 4 GB, or CPU temperature exceeds 85 C, stop the job and report.
## 3.5 Disk Budget (125 GB)

| Item | Budget | Notes |
| --- | --- | --- |
| Operating system and tools | About 30 GB | Already used. Check with df -h. |
| Docker images and containers | 5 to 8 GB | Use slim base images. Remove unused images. |
| Public datasets (CSV versions only) | 3 to 5 GB | CICIDS2017 MachineLearningCSV and UNSW-NB15 CSV files. Do not download the raw PCAP packages (tens of GB). |
| Own PCAPs | Up to 10 GB at a time | Rotate files. Delete after features are extracted and verified. Keep only small samples. |
| Processed Parquet and models | 2 to 4 GB | Sampled and compressed. |
| Swap file | 8 GB | Fixed. |
| Free space to keep | At least 20 GB | SSD needs free space to stay fast. |

## 3.6 Monitoring and Early Warning

```text
free -h                         # memory and swap
htop                            # live CPU/RAM per process (press F6 to sort)
docker stats --no-stream        # container usage
df -h /                         # disk
sensors                         # temperatures
journalctl -k \| grep -i -E "oom\|killed process" \| tail   # past out-of-memory kills
```


| Signal | Meaning | Action |
| --- | --- | --- |
| Available RAM under 1.5 GB | Danger zone | Stop starting new things. Close browser tabs. |
| Swap used over 3 GB and rising | Thrashing begins | Stop the job, reduce sample size or batch size. |
| CPU above 85 C | Thermal risk | Pause 10 minutes, improve airflow, lower workers. |
| Disk free under 20 GB | SSD slowdown and risk of failure | Delete PCAPs, docker image prune, old logs. |
| Laptop laggy, mouse stutters | Memory pressure | Wait for earlyoom or press the stop command in the terminal. Do not power-cycle during writes. |


```text
MODERATOR CHECK (for the student)
After Phase 0, ask the agent to show: free -h (swap about 8 GB), systemctl is-active earlyoom (active), docker run --rm hello-world (works without sudo), and python --version inside the venv (3.11.x). If any is missing, Phase 0 is not finished.
```

# PART 4: TECHNOLOGY STACK
## 4.1 Languages

| Language | Used for |
| --- | --- |
| Python 3.11 | Everything research related: data, ML, federated learning, privacy, explanations, detector, dashboard, responder, post-quantum prototype, evaluation, plotting. |
| Bash | Glue scripts (resource wrapper, capture, diagnostics) and Makefile targets. |
| YAML | Configuration (experiments, testbed, thresholds, explanation phrases, playbooks). |
| SQL (SQLite) | Alert, incident, action, audit and study storage. |
| Dockerfile and Compose | Testbed definition. |
| Markdown / LaTeX or Word | Documentation and thesis writing. |

## 4.2 Tools, Purpose, Cost and Fallback
All tools below are free and open source. No paid trial is required. Versions: install the current stable release, confirm it works, then pin it in requirements.lock. The agent must check each tool's official documentation for the exact commands of the installed version.

| Layer | Tool | Purpose | Approx. RAM | Fallback if it fails |
| --- | --- | --- | --- | --- |
| IDE and agent | VS Code + AI agent | Development and guided coding | 0.6 GB | Terminal editor (nano/vim) |
| Version control | Git + GitHub (free private repo) | History, backup, collaboration with supervisor | Low | Local Git only |
| Python env | uv + venv | Python 3.11 and isolated packages | Low | pyenv |
| Containers | Docker Engine + Compose | Testbed banks, traffic generators, attacker | 0.3 GB + containers | Podman, or fewer banks |
| Bank services | FastAPI + Uvicorn + SQLite (inside Docker) | Simulated core banking, mobile, ATM and mobile money endpoints | About 100 MB per bank | Flask |
| Normal traffic | Python asyncio + httpx | Scripted users with different profiles per bank | About 80 MB | Locust (heavier) |
| Attacks | nmap, hydra, sqlmap, hping3 + Python scripts (Kali tools inside attacker container) | Scenarios mapped to MITRE ATT&CK | Up to 384 MB | Run tools from host Kali against container IPs |
| Capture | tcpdump | Record PCAP per bank network | Low | tshark |
| Flow features | NFStream (needs libpcap-dev) | Convert PCAP to flows with statistical features | Moderate (offline) | Zeek in Docker reading PCAP, then parse conn.log |
| Rule-based baseline | Suricata (offline PCAP mode) | Signature baseline to compare against AI | Moderate (offline) | Skip, cite as limitation |
| Data | pandas, pyarrow, numpy | Cleaning, Parquet storage | Depends on sample | Chunked reading |
| Classical ML | scikit-learn, XGBoost | Baselines, tree SHAP | Moderate | Random forest only |
| Deep learning | PyTorch (CPU build) | MLP, autoencoder, custom FL simulator | 1 to 3 GB | scikit-learn MLP |
| Federated learning | Custom simulator + Flower (flwr, current Flower app workflow with flwr new and flwr run) | Experiments (custom), real-process demo (Flower) | Low to moderate | Simulator only, Flower described as design |
| Privacy | Opacus | DP-SGD and epsilon accounting | Moderate | Manual clipping and Gaussian noise |
| Explainability | SHAP (Tree, Gradient or Deep explainer), LIME for comparison | Alert explanations | Moderate | Feature importance only |
| Storage | SQLite (WAL mode) | Alerts, incidents, actions, audit, study data | Negligible | CSV files |
| Dashboard | Streamlit | SOC analyst dashboard | About 150 MB | Gradio or plain HTML |
| Notifications | Desktop notify-send; Telegram Bot API (free); Mailpit container (optional local email) | Alert delivery to people | Low | Dashboard only |
| Response actions | Docker SDK for Python + iptables inside gateway containers | Block, rate-limit, isolate, pause, lock account | Low | docker CLI via subprocess |
| Post-quantum | liboqs-python (ML-KEM-768) + cryptography (X25519, HKDF, AES-GCM) | Hybrid key exchange for model updates | Low | kyber-py pure-Python ML-KEM, or design-only analysis |
| Statistics and plots | scipy, statsmodels, matplotlib | Wilcoxon tests, confidence intervals, thesis figures | Low | None needed |
| Quality | pytest, ruff, pre-commit (optional) | Tests and linting | Low | None |
| Writing | Zotero, Word or LaTeX, Mermaid or draw.io for diagrams | Thesis and references | Low | None |

## 4.3 Free Resources and Trials
- Everything above is free. There is nothing to buy to complete Tiers 1 and 2.
- GitHub: free private repositories. Google Colab and Kaggle: free CPU/GPU sessions for optional heavy runs (data must be sampled and non-sensitive; the testbed dataset is synthetic, so this is acceptable).
- Telegram bot: free. Zotero: free. Draw.io: free.
- AI agent: use whichever agent your account provides in VS Code. Free trial or free tier limits can run out, so commit often and keep this document and docs/DECISIONS.md current so another agent can continue the work.
## 4.4 Datasets

| Dataset | Use | Notes |
| --- | --- | --- |
| CICIDS2017 (MachineLearningCSV files) | Phase 1 and 2 benchmark; federated experiments with non-IID partitions | 78 numeric flow features. Known issues: duplicate column, NaN and infinity values, some mislabelled flows, some files need latin-1 encoding. Clean carefully. |
| UNSW-NB15 (CSV, training and testing sets) | Second benchmark for generality | Different feature set from CICIDS2017. Never mix feature sets in one model. |
| Own testbed dataset (NFStream features) | Main contribution; Phases 4 to 9 | Synthetic and generated by us. Fully documented with a datasheet. |


```text
WARNING
CICIDS2017 and UNSW-NB15 have different feature columns from NFStream. Public datasets are used for benchmark and method validation. The main framework results come from the testbed dataset. Do not train one model on a mixture of different feature definitions.
```

# PART 5: REPOSITORY STRUCTURE, CONFIGURATION AND MAKEFILE
## 5.1 Folder Structure
The agent creates this structure in Phase 0 (empty folders with .gitkeep and a README line each).

```text
bank-fl-ids/
AGENTS.md                  # agent rules (Part 2)
README.md                  # how to run, status of each phase
Makefile                   # one-line commands (see 5.3)
requirements.txt           # top-level packages
requirements.lock          # pinned after first success
.env.example               # variable names only (no secrets)
.gitignore                 # data/, pcaps, models/*.pt >50MB, .env, .venv
docs/
MASTER_PLAN.docx         # this document
DECISIONS.md             # decision log (date, decision, reason)
learning/                # phase1.md ... phase10.md
datasheet.md             # testbed dataset documentation
configs/
base.yaml                # paths, seeds, resource limits
experiments/             # one YAML per experiment
explanations.yaml        # feature -> plain-language phrases
playbooks.yaml           # attack class -> action -> risk tier
allowlist.yaml           # hosts that must never be blocked
data/                      # NOT in Git
raw/ interim/ processed/ pcaps/
testbed/
docker-compose.yml
images/bank-gw/          # FastAPI simulated bank
images/traffic-gen/      # normal traffic scripts
images/attacker/         # Kali tools container
scenarios/               # attack schedules (YAML)
src/ids/
data/                    # loaders, cleaning, partitioning
models/                  # mlp.py, autoencoder.py, baselines.py
fl/                      # simulator.py, aggregators.py, flower_demo/
privacy/                 # dp.py
robust/                  # evasion.py, poisoning.py, defences.py
explain/                 # shap_explainer.py, phrases.py
drift/                   # detectors.py
detect/                  # detector.py, incidents.py
respond/                 # executor.py, actions.py, verify.py
pq/                      # hybrid_channel.py, bench.py
dashboard/               # app.py, pages/
eval/                    # metrics.py, stats.py, plots.py
utils/                   # seed.py, config.py, db.py, logging.py
scripts/                   # run_limited.sh, diag.sh, check.sh, queue.sh
notebooks/                 # exploration and plotting only
results/                   # CSV/JSON per experiment (small files in Git)
models/                    # trained models (large ones not in Git)
logs/
tests/
```

## 5.2 Key Configuration Files

| File | Content |
| --- | --- |
| configs/base.yaml | Random seeds (0 to 9), data paths, max sample rows, number of workers, memory limit for run_limited.sh, SQLite path, testbed subnets and IPs. |
| configs/experiments/*.yaml | One file per experiment: dataset, partition type, algorithm (fedavg, fedprox, median, trimmed_mean, krum), rounds, local epochs, learning rate, epsilon, attack settings. |
| configs/explanations.yaml | Mapping from feature names and direction (high or low) to plain-language phrases, for example high packet rate gives "a very large number of packets in a short time". |
| configs/playbooks.yaml | For each attack class: proposed action, risk tier (low, medium, high), whether auto-execution is allowed, confidence threshold. |
| configs/allowlist.yaml | IPs and containers that can never be blocked or isolated (gateways, dashboard host, DNS). |
| .env | Optional TELEGRAM_BOT_TOKEN, TELEGRAM_CHAT_ID, SMTP_HOST. Never committed. |

## 5.3 Makefile Targets
The student should be able to run the whole project with short commands. The agent creates and maintains these targets.

| Command | Does | Mode |
| --- | --- | --- |
| make check | Prints RAM, swap, disk, temperature, Docker status, Python version | Any |
| make setup | Creates venv, installs packages, runs smoke imports | A |
| make test | Runs unit tests and a tiny end-to-end smoke test | A |
| make data-public | Cleans CICIDS2017 and UNSW-NB15 into sampled Parquet | C |
| make baseline | Trains single-bank and centralised baselines | C |
| make fl EXP=<name> | Runs one federated experiment config | C |
| make up / make down | Starts or stops the Docker testbed | B |
| make capture | Runs a scenario schedule and captures PCAPs | B |
| make features | PCAP to labelled Parquet with NFStream | C |
| make detect-replay | Replays recorded flows through the detector into the database | D |
| make dashboard | Starts Streamlit on 127.0.0.1 | D |
| make respond | Starts the responder loop (dry-run by default) | D |
| make bench-pq | Runs the post-quantum benchmark | C |
| make reproduce | Runs the small reproducible pipeline (under 10 minutes, under 3 GB) | C |
| make clean-pcaps | Deletes processed PCAPs (after confirmation) | Any |
| make diag | Creates a diagnostic report for troubleshooting | Any |


```text
AGENT RULE
Every make target that is heavy must call scripts/run_limited.sh internally and must print which runtime mode it needs. make up must refuse to run if available RAM is under 3 GB.
```

# PART 6: PHASE-BY-PHASE IMPLEMENTATION PLAN
Each phase has: goal, timing, runtime mode, tasks, files to produce, Definition of Done (DoD), a Moderator check for the student and a learning note. The timeline fits the 12-month (48-week) proposal.

| Phase | Name | Weeks | Mode | Result |
| --- | --- | --- | --- | --- |
| 0 | Environment, safety and repository | 1-2 | A | Safe working machine and repo skeleton |
| 1 | Public dataset baseline | 2-5 | C | First real numbers (single-bank vs centralised) |
| 2 | Federated simulator and Flower demo | 5-9 | C | Federated results on public data (Tier 1 core) |
| 3 | Docker testbed and own dataset | 9-14 | B then C | Labelled banking dataset (D1) |
| 4 | Models and SHAP on testbed data | 14-17 | C | Tier 1 complete (thesis-safe point) |
| 5 | Privacy, robustness, drift | 17-22 | C | Tier 2 results (D3) |
| 6 | Detector, alerts, dashboard, responder | 20-27 | A, D | Working end-to-end system (D4) |
| 7 | Response experiments and analyst study | 27-32 | D | Time-to-contain and usability data |
| 8 | Post-quantum prototype and agent-SOC design | 32-35 | C | Tier 3 (D5, D6) |
| 9 | Final experiments, statistics, figures, reproducibility | 35-40 | C | All results frozen |
| 10 | Thesis, defence, publication, release | 36-48 | A | Thesis defended (D7) |


```text
NOTE
Phase 1 and 2 come before the testbed on purpose. They give you real results within two months using public data, so you have something to show even if the testbed takes longer. Phase 4 is the thesis-safe point: if time runs out after Phase 4, the thesis still stands.
```

## Phase 0: Environment, Safety and Repository (Weeks 1-2)

| Item | Detail |
| --- | --- |
| Goal | Prepare a laptop that cannot easily freeze, and a clean repository ready for work. |
| Mode | A (Develop) |
| Depends on | Nothing |


### Tasks
- Run the hardware report (Section 3.3 Step 1). Save it to docs/hardware.txt. Record in docs/DECISIONS.md the number of CPU cores and the free disk space.
- Apply Section 3.3 Steps 2 to 7 one at a time, asking for confirmation before each sudo command: swap, earlyoom, base tools, Docker, Docker log limit, uv and Python 3.11.
- Create the folder structure from Section 5.1 and initialise Git. Add a .gitignore that excludes data/, .venv/, .env, *.pcap, logs/, and large models.
- Create requirements.txt with: numpy, pandas, pyarrow, scikit-learn, xgboost, scipy, statsmodels, matplotlib, pyyaml, python-dotenv, tqdm, joblib, pytest, ruff. Install CPU-only PyTorch with uv pip install torch --index-url https://download.pytorch.org/whl/cpu. Do not install Opacus, SHAP, Flower, NFStream or Streamlit yet; they are added in the phases that need them.
- Write scripts/check.sh (resource report), scripts/run_limited.sh and scripts/diag.sh from Appendix E, and the first version of the Makefile with check, setup, test, diag.
- Write src/ids/utils/seed.py (set_seed), config.py (load YAML) and one test for each. Run pytest.
- Create AGENTS.md from Part 2, docs/DECISIONS.md and README.md with the status table of all phases.
- Create a private GitHub repository, push, and tag phase-0-done.
### Definition of Done
- free -h shows about 8 GB swap, earlyoom is active, Docker runs without sudo, Python 3.11 venv works, make check and make test pass.
- Repository pushed with the structure, AGENTS.md and the three scripts.

```text
MODERATOR CHECK (for the student)
Ask the agent to run make check and make test in front of you and paste the real output. Confirm docker run --rm hello-world works. Confirm git log shows commits and the GitHub page shows the files. Read docs/learning/phase0.md.
```

## Phase 1: Public Dataset Baseline (Weeks 2-5)

| Item | Detail |
| --- | --- |
| Goal | Get trustworthy baseline numbers on CICIDS2017 and UNSW-NB15 and learn the data pipeline safely. |
| Mode | C (Train). Testbed not running. |
| Depends on | Phase 0 |
| Research link | Objective 3 (baselines), RQ1 |


### Tasks
- Download only the CSV packages: CICIDS2017 MachineLearningCSV files and UNSW-NB15 training/testing CSV files (about 1 GB and under 1 GB). Do not download PCAP packages. Store in data/raw/. Record source URLs and file hashes in docs/datasheet_public.md.
- Cleaning pipeline for CICIDS2017 (src/ids/data/cicids.py): read each file with encoding='latin-1' if UTF-8 fails; strip spaces from column names; replace inf and -inf with NaN and drop NaN rows; remove duplicate rows; drop duplicated columns; normalise label text (fix the corrupted "Web Attack" characters); group labels into: Benign, DoS/DDoS, PortScan, BruteForce (FTP/SSH patator), WebAttack, Bot, Infiltration (rare). Print class counts before and after cleaning.
- Cleaning for UNSW-NB15 (unsw.py): use the provided training and testing split, drop identifier columns, one-hot or ordinal-encode categorical columns (proto, service, state) with a fixed mapping saved to disk.
- Leakage rules (mandatory): drop identifier and time columns (flow ID, IPs, timestamps); remove exact duplicates before splitting; fit scalers on training data only; never resample before splitting; split by time or by file where the dataset allows, otherwise use stratified split with duplicates removed.
- Sampling: stratified sample to at most 300,000 rows per dataset. Keep all rows of rare classes. Save as Parquet (float32) in data/processed/.
- Baselines (src/ids/models/baselines.py): Random Forest (n_jobs limited), XGBoost (tree_method='hist', small depth), and a small PyTorch MLP. Report precision, recall, F1 (macro and per class), ROC-AUC for binary, false positive rate, and confusion matrix.
- Single-bank vs centralised preview: split the training data into 5 uneven shards, train one model per shard and one on all shards pooled. Evaluate on a common test set. Save to results/phase1_baselines.csv.
- Add tests: no duplicate rows across train and test, scaler fitted only on train, label set equals the expected list.
### Definition of Done
- make data-public and make baseline run end to end within memory limits (peak RAM below 5.5 GB).
- Result table exists with at least 3 models, binary and multi-class, and a short written interpretation in docs/learning/phase1.md.
- Leakage tests pass.

```text
WARNING
If any model scores above 99.9 percent F1, assume leakage or duplicates until proven otherwise. The agent must investigate (feature importance, duplicate check, time split) before reporting it as a result.
```


```text
MODERATOR CHECK (for the student)
Ask: "Show me the class counts before and after cleaning, the confusion matrix, and the peak memory use." Ask the agent to explain in two sentences why duplicates are removed before splitting.
```

## Phase 2: Federated Simulator and Flower Demo (Weeks 5-9)

| Item | Detail |
| --- | --- |
| Goal | Implement federated learning for intrusion detection and compare it with single-bank and centralised models on public data. |
| Mode | C (Train) |
| Depends on | Phase 1 processed data |
| Research link | Objective 3, RQ1, hypothesis H1 |


### Tasks
- Non-IID partitioning (src/ids/data/partition.py): create 3 to 5 "banks" using (a) Dirichlet label partitions with alpha values 0.1, 0.5 and 5.0 and (b) a hand-made bank profile partition where each bank has a different class mix and size (for example Bank A mostly benign plus brute force, Bank B web attacks, Bank C scans and DoS). Reserve one extra bank as a hold-out never used in training.
- Simulator (src/ids/fl/simulator.py): single-process PyTorch loop. Each round: server sends global weights; each selected client trains locally for E epochs on its own shard; server aggregates. Clients are processed one after another to save memory. Must support: number of rounds, local epochs, client fraction, learning rate, seeds.
- Aggregators (aggregators.py): fedavg (weighted by sample count), fedprox (proximal term mu in the local loss), median (coordinate-wise), trimmed_mean, krum. Each aggregator gets a unit test with tiny tensors.
- Local fine-tuning: after the final round, each bank fine-tunes the global model for 1 to 2 epochs on local data and is evaluated again (personalisation).
- Experiments: compare single-bank, federated (FedAvg and FedProx) and centralised on each partition type; evaluate on a shared test set, on each bank's local test set and on the hold-out bank. Record F1, recall, FPR, per-class recall, rounds to reach target F1 and communication cost (bytes per round). Use seeds 0 to 4 for now (10 later in Phase 9).
- Flower demonstration (src/ids/fl/flower_demo/): install flwr. Create the app with the current official workflow (flwr new and flwr run; read the quickstart for the installed version). Run one server and 3 client processes on localhost with the same small MLP and bank shards. The goal is to show it works over a real network connection, not to rerun every experiment. Compare its final F1 with the simulator for the same settings and record the difference.
- Plot learning curves (F1 vs round) and a summary bar chart per partition. Save figures to results/figures/.
### Definition of Done
- A results table comparing single-bank, FedAvg, FedProx, centralised and hold-out performance, with at least 5 seeds each.
- Flower demo runs with 3 clients and produces a final model.
- Aggregator tests pass. Peak RAM stays below 5.5 GB.

```text
AGENT RULE
Do not use the Flower simulation engine if it exceeds the memory limit. If flwr[simulation] pulls in heavy dependencies, use only the deployment-style server and clients in separate processes. Ask the student before installing large packages.
```


```text
MODERATOR CHECK (for the student)
Ask the agent to draw a one-page picture (text is fine) of one federated round. You should be able to explain it. Check that the hold-out bank results are reported separately from the training banks.
```

## Phase 3: Docker Testbed and Own Dataset (Weeks 9-14)

| Item | Detail |
| --- | --- |
| Goal | Build the simulated banks, generate normal and attack traffic, capture it, extract features, label it and publish a documented dataset. |
| Mode | B (Capture) for generation, then C (Train) for feature extraction. Never both at once. |
| Depends on | Phase 0 (Docker). Phases 1 to 2 recommended but not required. |
| Research link | Objective 2, deliverable D1 |


### 3.1 Testbed design

| Item | Specification |
| --- | --- |
| Networks | bankA_net 172.31.1.0/24, bankB_net 172.31.2.0/24, bankC_net 172.31.3.0/24. Each is a Docker bridge with internal: true (no internet access from containers) and a fixed bridge name (br-bankA, br-bankB, br-bankC) so capture commands are predictable. |
| Per bank | bankX-gw (simulated bank gateway, .10) and bankX-traffic (normal users, .20). |
| Shared | attacker container attached to all three networks at .66. |
| Limits | gateway 192 MB RAM and 0.5 CPU; traffic generator 128 MB and 0.3 CPU; attacker 384 MB and 1 CPU; pids_limit set; restart: "no". |
| Isolation | No network_mode: host. No published ports except optionally the gateway to 127.0.0.1. The attacker can reach only the three testbed networks. |


### 3.2 Bank gateway application (FastAPI + SQLite)
A small web service that behaves like the digital channels of a bank. It does not need to be a real bank; it needs realistic request patterns.

| Endpoint | Simulates | Notes |
| --- | --- | --- |
| POST /login | Internet and mobile banking login | Returns token; failed attempts are logged; account lock supported. |
| GET /balance, POST /transfer | Core banking operations | Synthetic accounts only. |
| POST /momo/transfer, GET /momo/balance | Mobile money integration | Synthetic wallets. |
| POST /atm/withdraw, POST /pos/pay | ATM and POS switch messages | Short JSON messages. |
| GET /search?q= | Customer search page | Deliberately vulnerable to SQL injection for attack testing. Isolated testbed only; clearly commented in code. |
| GET /export, PUT /files/{id} | Bulk data export and file share | Used for exfiltration and ransomware-like mass modification scenarios. |
| POST /admin/lock, POST /admin/unlock | Response hooks | Used by the responder to lock or unlock a user. Allowed only from the responder address. |
| GET /health | Health check | Used by compose and verification. |


### 3.3 Normal traffic generator
An asyncio script using httpx that creates users with realistic behaviour: logins, balance checks, transfers, mobile money, ATM and POS messages. Each bank has a different profile (request rate, daily pattern, mix of endpoints, number of users) so the data is naturally non-IID. Profiles are in YAML and the random seed is recorded.

| Bank | Profile idea |
| --- | --- |
| A (large retail) | High request rate, heavy mobile money, many users. |
| B (corporate) | Lower rate, larger transfers, business-hour peaks. |
| C (small / microfinance) | Low rate, ATM/POS heavy, bursts at month-end. |


### 3.4 Attack scenarios (inside the attacker container)

| Class label | Technique (ATT&CK) | Tool or script | Notes |
| --- | --- | --- | --- |
| recon_scan | T1046 | nmap (limited scan types and rates) | Several speeds and port ranges. |
| bruteforce | T1110 | hydra against /login (http-post-form) | Different wordlist sizes and thread counts. |
| cred_stuffing | T1078 | Python script with valid and invalid pairs at low rate | Slow and distributed-looking. |
| web_exploit | T1190 | sqlmap against /search | Level and risk kept low. |
| dos | T1498 | hping3 SYN flood at capped rate; slow-request script | Always rate-capped to protect the laptop. |
| exfil_beacon | T1041 | Compromised traffic container beacons and uploads to attacker listener | Periodic small posts plus larger uploads. |
| ransomware_sim | T1486 (simulated) | Script that rapidly overwrites many files through /files endpoint | Harmless; no real malware. |


Each scenario run is described in a YAML schedule: bank, class, tool settings, start offset and duration. Attack share must be small and varied across banks (for example Bank A mostly scans and brute force, Bank B web exploit and DoS, Bank C exfiltration and ransomware simulation, plus a little of everything) to create realistic imbalance and non-IID data.
### 3.5 Capture and feature extraction

```text
# Capture one bank network (rotate files every 5 minutes), run via sudo, in Mode B
sudo tcpdump -i br-bankA -w data/pcaps/bankA_%Y%m%d_%H%M%S.pcap -G 300 -z gzip -s 128
# -s 128 keeps headers only: smaller files, enough for flow statistics
```

- Capture headers only (-s 128) to save disk. Stop capture when the scenario ends. Never leave tcpdump running unattended.
- After capture, run make down to stop containers (free RAM), then make features in Mode C.
- src/ids/data/testbed_features.py reads each PCAP with NFStream (NFStreamer(source=pcap, statistical_analysis=True, n_dissections=0); check docs for the installed version) and writes flows to Parquet. NFStream provides roughly 48 per-flow statistical features (packet size and inter-arrival statistics in each direction, TCP flag counts, durations).
- If NFStream will not install or run, use the fallback: Zeek in a short-lived Docker container reading the PCAP and parse conn.log.
### 3.6 Labelling rules
- A flow is malicious if its source or destination IP is the attacker IP (.66) and its first-seen time falls within a scenario window in the schedule log. The class comes from that scenario.
- Beacon and exfiltration flows initiated by the compromised container toward the attacker are malicious (exfil_beacon).
- All other flows are benign. Flows involving the attacker IP outside any scenario window are flagged uncertain and excluded.
- Verify that no benign traffic generator ever uses the attacker IP.
- Drop identifiers from model inputs: source and destination IPs, MACs, timestamps. Keep protocol. Treat destination port as an ablation: train with and without it and report both (port can create shortcuts because services are fixed).
### 3.7 Dataset validation and datasheet
- Class counts per bank, flows per class, benign-to-attack ratio, feature statistics, missing values, duplicates.
- Sanity tests: attack flows from each scenario are separable by a quick classifier but not trivially (not 100 percent); labels agree with the schedule; no label leakage through time or IP.
- Write docs/datasheet.md: purpose, generation process, tools, versions, schedules, label rules, known limitations, intended use, ethical notes. The dataset is synthetic and contains no real customer data.
### Definition of Done
- make up starts all containers under the RAM caps; make down stops them; docker stats shows limits respected.
- At least 3 bank profiles and 7 scenario classes captured, with at least 20 runs of each attack class spread across banks, and a target of 100,000+ labelled flows per bank (adjust to what the laptop allows).
- data/processed/testbed/bank{A,B,C}.parquet plus docs/datasheet.md exist. Validation report saved.

```text
AGENT RULE
Before make up, run make check. Never start more than the 3 banks and 1 attacker. If RAM is short, run one bank at a time and combine datasets afterwards. Always cap attack rates. Never run capture with -s 0 (full packets) for long sessions.
```


```text
MODERATOR CHECK (for the student)
Ask the agent to show docker stats --no-stream during a capture, the final class-count table per bank, and the datasheet. Ask for a 60-second demonstration of one attack (for example hydra) running only between containers. Verify disk space with df -h after capture.
```

## Phase 4: Models and SHAP on Testbed Data (Weeks 14-17)

| Item | Detail |
| --- | --- |
| Goal | Repeat the federated study on the testbed dataset and add explanations. This completes Tier 1. |
| Mode | C (Train) |
| Depends on | Phases 2 and 3 |
| Research link | RQ1, RQ4 (technical part), deliverables D2 and D4 (explanations) |


### Tasks
- Load the three bank datasets. Fit a single scaler per bank is not allowed (it would leak information between banks). Use a shared, fixed feature scaling method that works federatedly: compute global mean and standard deviation from per-bank sums (a simple federated statistics round), or use quantile-free scaling such as log1p followed by min-max with bounds fixed from the config. Document the choice in DECISIONS.md.
- Time-based split per bank (train earlier, validation next, test last). Keep one full bank as hold-out in a second experiment (leave-one-bank-out).
- Run baselines (RF, XGBoost, MLP): single-bank, centralised, and federated MLP (FedAvg, FedProx, fine-tuned). Optionally add an autoencoder trained on benign flows for unknown-attack detection; evaluate on a class withheld during training.
- Thresholds: choose the alert threshold on validation data to meet a target false positive rate (start with 1 percent). Save as configs/threshold.yaml with the model version.
- Install SHAP. Implement src/ids/explain/shap_explainer.py: TreeExplainer for XGBoost; GradientExplainer or DeepExplainer for the MLP (check which works with the installed versions). Use a background set of at most 100 samples. Explain single flows on demand; target under 1 second per explanation.
- Implement phrases.py using configs/explanations.yaml: for each of the top 3 contributing features, choose a phrase based on the feature and whether its value is high or low relative to benign statistics. Output a sentence of the form: "Flagged as brute force because: <phrase 1>; <phrase 2>; <phrase 3>."
- Explanation quality tests: fidelity (mask the top-k features and measure the score drop), stability (rank correlation of top features across similar flows) and a short manual review of 20 explanations for plausibility. Save to results/phase4_explain.csv.
- Export the chosen global model package: models/global_v1/ with weights, scaler parameters, feature list, class list, threshold and a model_card.md.
### Definition of Done
- Federated vs single-bank vs centralised results on the testbed data, per-class and per-bank, plus hold-out bank results.
- models/global_v1/ loads in a fresh Python session and scores a sample flow with an explanation sentence.
- Tier 1 is complete. Tag `tier-1-complete` and back up data and results externally.

```text
MODERATOR CHECK (for the student)
Ask the agent to show 5 real alerts with their explanation sentences and ask yourself: would an analyst understand them? Check that explanation phrases never name individual customers or contain raw IPs inside the model input list.
```

## Phase 5: Privacy, Robustness and Drift (Weeks 17-22)

| Item | Detail |
| --- | --- |
| Goal | Measure the privacy-accuracy trade-off, test attacks on the AI, and handle changing traffic. |
| Mode | C (Train) |
| Depends on | Phase 4 |
| Research link | RQ2, RQ3, H2, H3, deliverable D3 |


### 5.1 Differential privacy
- Install Opacus (pin a version compatible with the installed PyTorch). Read the Opacus documentation before coding. Opacus requires models without BatchNorm (use GroupNorm or no normalisation) and uses Poisson-sampled batches; the agent must validate the model with the Opacus validator.
- Implement DP-SGD inside each client's local training (src/ids/privacy/dp.py) with per-sample gradient clipping (max norm from config) and a noise multiplier. Track the privacy budget (epsilon) across all local steps and rounds with the Opacus accountant, using a fixed delta (for example 1e-5, smaller than 1 over the number of training records).
- Run a grid: no DP, and noise levels giving approximate epsilon targets from tight to loose (for example 1, 3, 8, 20). Plot F1 vs epsilon for each aggregator.
- Run a simple membership-inference test (loss-threshold attack) against the global model with and without DP and report attack success.

```text
NOTE
State clearly in the thesis that this is record-level DP at each bank (it protects individual flow records), not protection of a whole bank's identity or behaviour. Honest scoping is better than overclaiming.
```

### 5.2 Robustness

| Test | Method | Metric |
| --- | --- | --- |
| Evasion | Feature-space attack on the MLP (iterative gradient method) that changes only attacker-controllable features (for example packet sizes, inter-arrival times, duration) within valid ranges. Also try random padding and slow-rate versions of real attacks in the testbed. | Detection rate drop, attack success rate |
| Label-flipping poisoning | One malicious bank flips 10, 20 and 30 percent of its attack labels to benign. | Global F1 and recall drop |
| Model poisoning | Malicious client sends scaled or sign-flipped updates. | Global F1 and attack success |
| Backdoor (optional) | Trigger pattern in a few features mapped to benign. | Trigger success rate |

- Defences: adversarial training for evasion; coordinate-wise median, trimmed mean, Krum and update-norm clipping for poisoning. Report effect on both attack success and clean accuracy.
- Run each test with seeds 0 to 4 (10 in Phase 9).
### 5.3 Drift adaptation
- Create drift scenarios: (a) temporal split of normal traffic; (b) a changed traffic profile (for example 3 times the request rate, new endpoint mix) captured from the testbed; (c) a modified attack variant (slower brute force, different tool options).
- Implement detectors in src/ids/drift/detectors.py: two-sample Kolmogorov-Smirnov test or Population Stability Index per feature on a recent window; performance monitoring on a recent labelled sample.
- When drift is flagged, trigger a federated fine-tuning round set. Measure accuracy drop, detection delay and recovery rounds.
### Definition of Done
- Tables and plots: privacy-accuracy curve; evasion and poisoning results with and without defences; drift recovery.
- All runs saved with their configs; any failed or unstable runs documented, not deleted.
- Tier 2 (detection side) complete. Tag tier-2-ml-complete.

```text
WARNING
DP-SGD is slower and uses more memory. Use smaller batches or fewer clients per round if needed. If a run diverges, lower the learning rate or clipping norm before changing the research design.
```


```text
MODERATOR CHECK (for the student)
Ask the agent to show one plot: epsilon on the x-axis, F1 on the y-axis. Ask: "What does a smaller epsilon mean in plain words?" You should be able to answer in your own words at the defence.
```

## Phase 6: Detector, Alerts, Dashboard and Responder (Weeks 20-27)

| Item | Detail |
| --- | --- |
| Goal | Turn the trained model into a working system where people see alerts, understand them and respond. |
| Mode | A for coding, D for testing. No training in Mode D. |
| Depends on | Phase 4 (model package). Can overlap with Phase 5. |
| Research link | RQ4, RQ5, deliverable D4 |


### 6.1 Database (SQLite, WAL mode)
Create src/ids/utils/db.py with init_db() and helper functions. Enable PRAGMA journal_mode=WAL and use short transactions so the detector, dashboard and responder can share the file.

| Table | Main fields |
| --- | --- |
| incidents | id, created_ts, bank, src_ip, dst_ip, dst_port, attack_class, score, flow_count, first_flow_ts, last_flow_ts, model_version, status (new, acknowledged, contained, closed, false_positive), explanation_text, top_features_json, risk_tier, proposed_action |
| actions | id, incident_id, action_type (tag, rate_limit, block_ip, lock_account, isolate_container, pause_container), target, params_json, risk_tier, status (proposed, approved, rejected, executed, failed, rolled_back), requested_ts, decided_ts, decided_by, executed_ts, verified_ts, dry_run |
| audit_log | id, ts, actor (system or analyst id), event, details_json |
| flows_seen | id, ts, bank, label_true (if known), score, predicted_class (for metrics only) |
| study_sessions, study_events | participant_code, condition (with or without explanation), incident_id, shown_ts, decision_ts, decision, confidence, trust_rating |
| models | version, path, created_ts, epsilon, notes |


### 6.2 Detector service (`src/ids/detect/`)
- Load the model package and threshold. Provide two sources: replay (read a Parquet of recorded flows and emit them with an adjustable speed, for example 20 times faster than real time) and live (NFStream on a bridge such as br-bankA, requires sudo or capabilities; use only for the short live demonstration).
- Score each flow in small batches. If score is above the threshold, mark it suspicious.
- Incident grouping (incidents.py): group suspicious flows by (bank, source IP, predicted class) in 30-second windows into one incident with a count and highest score. Update an open incident rather than creating many alerts.
- Create the explanation sentence for the highest-scoring flow (SHAP + phrases).
- Look up the playbook for the class (configs/playbooks.yaml) to set risk_tier and proposed_action. Insert the incident and the proposed action into SQLite. Write an audit event.
- Record ground truth when replaying testbed data so detection time and false alerts can be measured later.
### 6.3 Playbooks (risk-tiered response)

| Attack class | Proposed action | Tier | Automatic? |
| --- | --- | --- | --- |
| recon_scan | Tag source and apply temporary rate limit | Low | Yes |
| bruteforce, cred_stuffing | Block source IP at the bank gateway; lock targeted account if known | Medium | Yes, with notification and undo |
| web_exploit | Block source IP; if repeated, isolate the web service container | Medium then High | Block yes; isolate needs approval |
| dos | Rate limit then block source | Low then Medium | Yes |
| exfil_beacon | Block egress to the destination; isolate the affected container | High | Approval required |
| ransomware_sim | Isolate the affected container from the network | High | Approval required |
| Low confidence (score between threshold and 0.9) | Tag only and notify analyst | Low | Yes |


### 6.4 Responder (`src/ids/respond/`)
A loop that reads the actions table and executes allowed actions. It is separate from the dashboard so approvals are recorded in the database and every action leaves an audit trail.

| Action | How it is done in the testbed | Rollback |
| --- | --- | --- |
| tag | Write tag in the incident record | Remove tag |
| rate_limit(ip) | docker exec bankX-gw iptables with a limit rule for that source | Delete the rule |
| block_ip(ip) | docker exec bankX-gw iptables -I INPUT -s <ip> -j DROP | Delete the rule |
| lock_account(user) | Call the gateway /admin/lock endpoint | Call /admin/unlock |
| isolate_container(name) | docker network disconnect <net> <container> | docker network connect --ip <ip> <net> <container> |
| pause_container(name) | docker pause <container> | docker unpause |

- Implement every action behind one interface: plan(), dry_run(), execute(), verify(), rollback(). This is the interface that a Wazuh or EDR backend could implement later.
- Dry-run is the default. Real execution only when RESPONDER_ENABLED=true in .env.
- Safeguards: allow-list check (never block gateways, the responder or the dashboard host), rate limit on actions per minute, maximum number of simultaneous blocks, cooling-off period before re-blocking, automatic expiry of blocks after a configurable time, and mandatory approval for High tier.
- Verify: after an action, test that the attacker can no longer reach the target (for example a short curl from the attacker container fails) and record verified_ts.
- Write every step to audit_log.
### 6.5 Dashboard (Streamlit, bound to 127.0.0.1)

| Page | Content |
| --- | --- |
| Alerts | Table of incidents (time, bank, class, count, score, risk tier, status), filters, auto-refresh every few seconds, colour-coded risk, counter of new incidents. |
| Incident detail | Plain-language explanation sentence, top features with bars, timeline of flows, recommended action, buttons: Acknowledge, Mark false positive. |
| Approvals | Queue of high-risk actions with explanation and impact text ("Isolating bankA-traffic will stop its traffic"). Buttons Approve and Reject with a mandatory short reason. Shows undo for executed actions. |
| Metrics | Detection counts, false positive rate, time to detect and contain, model version, privacy budget, drift status, actions executed, analyst workload. |
| Audit | Searchable audit log and export to CSV. |
| Study mode | Consent screen, participant code, randomised incidents shown with or without explanation, timing, decision, confidence and trust questions, export of anonymous results. |

Keep the interface simple: no login system, no external CDN assets, and no heavy plotting libraries beyond Streamlit's own charts and matplotlib. A role switch in the sidebar (Analyst, Manager) is enough.
### 6.6 How people are told about an attack (notification levels)

| Level | Channel | Required? | Notes |
| --- | --- | --- | --- |
| 1 | Dashboard: new-incident banner, sound optional, counter, alert table | Yes | Primary channel for the study and the defence. |
| 2 | Desktop notification (notify-send) | Optional | Works on the laptop, no internet needed. |
| 3 | Telegram bot message with class, bank, short explanation and incident number | Optional | Free. Needs internet and a bot token in .env. Never send raw customer data. |
| 4 | Local email to a Mailpit container (SMTP) | Optional | Shows email alerting offline. Very small footprint. |

Messages contain only: incident number, bank, attack class, severity, one-line explanation and a link to the local dashboard. High-risk actions always require the analyst to open the dashboard to approve.
### Definition of Done
- make detect-replay, make dashboard and make respond work together in Mode D with a tiny model and one bank, using under 6 GB RAM.
- A staged attack (for example hydra on Bank A) produces an incident within seconds, shows an explanation, and the responder blocks the attacker automatically (Medium) or waits for approval (High).
- Audit log shows each step. Rollback works. Dry-run mode tested. Unit tests exist for incident grouping, playbook lookup, allow-list and rollback.

```text
AGENT RULE
The responder must refuse any target not inside the testbed subnets and any target on the allow-list. Real execution must never touch the host Kali system firewall. All firewall changes happen only inside testbed containers.
```


```text
MODERATOR CHECK (for the student)
Ask for a live demonstration: start the system, launch one attack, show the alert, read the explanation aloud, approve one high-risk action, then roll it back. Record a short screen video for the thesis appendix and the defence.
```

## Phase 7: Response Experiments and Analyst Study (Weeks 27-32)

| Item | Detail |
| --- | --- |
| Goal | Measure whether explanations and tiered response help, with data. |
| Mode | D (Demo) |
| Depends on | Phase 6; ethics approval for the analyst study |
| Research link | RQ4, RQ5, H4 |


### 7.1 Response experiments (automated measurements)

| Condition | Description |
| --- | --- |
| C0 No response | Attack runs for its full duration. Baseline damage and duration. |
| C1 Automatic, no explanation | All actions that the playbook allows run automatically without tier limits. |
| C2 Proposed tiered response | Risk tiers and human approval for High tier (analyst delay measured in the study; in automated runs use a recorded distribution of approval times). |

- For each condition and each attack class, repeat runs (at least 10) and record: T0 first malicious flow, T1 alert created, T2 approval (if required), T3 action executed, T4 containment verified. Compute time to detect (T1-T0), time to respond (T3-T1) and time to contain (T4-T0).
- Also run benign-heavy sessions to count harmful actions: actions taken against legitimate traffic. Report the count and which safeguards prevented others.
- Save all timing data to results/phase7_response.csv and plot distributions.
### 7.2 Analyst study
- Obtain written ethics approval and prepare the consent form and information sheet (Appendix D).
- Recruit 10 to 15 participants (security practitioners, network administrators or postgraduate security students). Anonymous participant codes only.
- Prepare 12 recorded incidents (varied classes, some false positives). Use a counterbalanced design: each participant sees 6 with explanations and 6 without, in different orders.
- Run sessions in Study Mode on the dashboard. Capture decision accuracy, time per incident, confidence and trust ratings. Administer the System Usability Scale after the session.
- Export results, analyse with Wilcoxon signed-rank tests, report medians and confidence intervals, and describe the study as indicative because of the small sample.
### Definition of Done
- Response timing table for C0, C1 and C2, and a harmful-action count.
- Study data for at least 10 participants, analysed, with consent records stored securely and separately from responses.
- Tier 2 (response side) complete. Tag tier-2-complete.

```text
MODERATOR CHECK (for the student)
You run the study yourself. The agent only builds the tool and analysis script. Check that no personal names are stored with answers and that consent was collected before the first incident was shown.
```

## Phase 8: Post-Quantum Prototype and Agent-SOC Design (Weeks 32-35)

| Item | Detail |
| --- | --- |
| Goal | Show a working quantum-safe key exchange for model updates and describe the future agent-assisted SOC. |
| Mode | C (Train / compute only) |
| Depends on | Phase 2 (model update size) |
| Research link | RQ6, H5, deliverables D5 and D6 |


### Tasks
- Install the build tools (cmake, ninja-build, libssl-dev, a C compiler) and pip install liboqs-python. On first import oqs the package builds liboqs automatically if it is not found (needs git, CMake and a compiler). Verify with a short script that lists enabled mechanisms and runs a key encapsulation with ML-KEM-768. Fallback if the build fails: kyber-py (pure Python ML-KEM) and state that timings are not optimised.
- Implement src/ids/pq/hybrid_channel.py: (1) X25519 key agreement using the cryptography library; (2) ML-KEM-768 encapsulation using liboqs; (3) combine both shared secrets with HKDF-SHA256 into one session key; (4) encrypt each model update with AES-256-GCM using that key; (5) a small TCP client and server (asyncio) so a client sends encrypted updates to the coordinator.
- Benchmark (bench.py): classical only (X25519), post-quantum only, and hybrid. Record handshake time, extra bytes sent, CPU time and the effect on one federated round for update sizes taken from the real MLP. Repeat 30 times and report mean and confidence interval.
- Optional stretch: a simple pairwise-mask secure-aggregation demonstration with 3 clients to show that the server sees only the sum. Label it as a demonstration, not a production protocol.
- Agent-assisted SOC design (docs/agent_soc_design.md): describe how an AI agent could triage and propose responses: allowed tools, policy limits, tiering, human approval, audit, kill switch, evaluation plan and risks (prompt injection, over-automation, accountability). This is a design document only; no autonomous agent is built.
- Regional scaling model (docs/eac_scaling.md): a short analysis of how the framework could extend to EAC banks (governance agreement, data protection across borders, bandwidth and update frequency).
### Definition of Done
- Benchmark table and a working encrypted update transfer on localhost.
- Two design documents and a clear statement of limitations (research prototype, not audited cryptography).
- Tier 3 complete. Tag tier-3-complete.

```text
WARNING
Never implement your own cryptographic primitives. Use the libraries named above only. State in the thesis that the code is a research prototype and has not been security audited.
```

## Phase 9: Final Experiments, Statistics, Figures and Reproducibility (Weeks 35-40)

| Item | Detail |
| --- | --- |
| Goal | Freeze the system, rerun key experiments with 10 seeds, and produce every table and figure for the thesis. |
| Mode | C (Train) |
| Depends on | Phases 1 to 8 |


### Tasks
- Freeze the code: tag v1.0-experiments, pin requirements.lock, store configs with each result. After this tag, no changes to experiment logic without a documented reason.
- Rerun the main experiments for RQ1, RQ2, RQ3 and RQ6 with seeds 0 to 9 using scripts/queue.sh, one at a time, under run_limited.sh, saving after each run.
- src/ids/eval/stats.py: means with 95 percent confidence intervals, Wilcoxon signed-rank (or paired t-test if assumptions hold), and correction for multiple comparisons (Holm).
- src/ids/eval/plots.py: generate every thesis figure from saved CSV files (never from memory): learning curves, per-class recall, privacy-accuracy curve, robustness bars, drift recovery, response times, SUS and trust results, PQ overhead.
- Create a results index results/INDEX.md that maps every table and figure in the thesis to the script and config that produced it.
- Reproducibility package: make reproduce runs a small pipeline (about 10 percent of the data, 2 seeds) in under 10 minutes and under 3 GB RAM. The README explains hardware needs and each command.
- Create the dataset release: docs/datasheet.md, a sample of the Parquet files, label schema, licence, and a short citation text. Review for misuse risk before publishing.
### Definition of Done
- Every number in the thesis is traceable to a file in results/ and a script.
- make reproduce succeeds on a clean checkout. Final backup completed to external storage.
## Phase 10: Thesis, Defence, Publication and Release (Weeks 36-48)

| Item | Detail |
| --- | --- |
| Goal | Write, defend and publish. |
| Mode | A (Develop) |
| Depends on | Results from earlier phases (writing runs in parallel from week 36) |


### Tasks
- Use the thesis structure in the proposal (Appendix A of the proposal). Chapter 4 (Design and Implementation) can be drafted directly from this plan and the docs/learning/ notes. Chapter 5 uses the results index.
- Ask the agent to draft sections only from saved results and to mark any claim that lacks evidence with [NEEDS EVIDENCE]. The student rewrites everything in their own words and checks every reference.
- Prepare the defence deck (about 20 slides) and a 5-minute screen recording of the system working (attack, alert, explanation, approval, containment).
- Prepare answers to expected questions using the learning notes (why federated, why not centralised, why the hold-out bank, limits of simulation, DP scope, why human approval, why post-quantum, what next).
- Submit one or two papers. Publish the open-source repository and dataset release (after supervisor approval).
- Brief a bank or regulator contact with a two-page practitioner summary.
### Definition of Done
- Thesis submitted and defended. Code and dataset released. Manuscript submitted.
# PART 7: OPERATING THE FINISHED SYSTEM
## 7.1 Starting and Stopping (Demo Mode D)

```text
make check                 # confirm free RAM and disk
make up BANK=A             # start one bank + attacker only (low memory)
make detect-replay         # start detector (replay) in one terminal
make dashboard             # open http://127.0.0.1:8501 in the browser
make respond               # start responder (dry-run by default)
# to allow real actions inside the testbed only:
#   set RESPONDER_ENABLED=true in .env, then restart: make respond
make down                  # stop everything when finished
```

## 7.2 What an Analyst Does When an Alert Arrives
- A new incident appears on the Alerts page (and optionally on Telegram or desktop).
- Open the incident. Read the explanation sentence and look at the top features.
- Decide: Acknowledge (real attack) or Mark false positive.
- If the proposed action is Low or Medium, it has already run. Check that it worked and use Undo if it is wrong.
- If the action is High risk, open Approvals, read the impact text, then press Approve or Reject and give a reason.
- Watch the incident status change to contained after verification. Close it.
## 7.3 What the Student (Admin) Does

| Task | How |
| --- | --- |
| Retrain or update the model | make fl EXP=final_fedavg (Mode C), then export a new package models/global_v2/ and restart the detector. |
| Change an alert threshold | Edit configs/threshold.yaml, restart the detector, record in DECISIONS.md. |
| Change a response rule | Edit configs/playbooks.yaml (action, tier, automatic yes or no), restart the responder. |
| Add an allow-listed system | Edit configs/allowlist.yaml. |
| Run a new attack scenario | Add a YAML schedule in testbed/scenarios/, make up, make capture SCENARIO=<name>. |
| Export results for the thesis | make reproduce or the specific script listed in results/INDEX.md. |
| Back up | Copy results/, models/, data/processed/ to external storage weekly. |

## 7.4 Daily and Weekly Checklist
- Start of day: make check, git status, pull latest, read yesterday's notes.
- Before heavy jobs: confirm Mode, close browser tabs, check free RAM above 5 GB.
- End of day: commit, push, make down, docker ps shows nothing running.
- Weekly: external backup, delete processed PCAPs, docker image prune (after confirmation), review disk space.
# PART 8: TESTING AND QUALITY

| Level | What is tested | Examples | When |
| --- | --- | --- | --- |
| Unit tests | Small functions | Aggregators on tiny tensors; incident grouping; playbook lookup; allow-list; phrase generator; PQ encrypt then decrypt returns the original bytes | Every commit (make test) |
| Data tests | Leakage and quality | No duplicate rows across splits; scaler fitted on train only; label set expected; attacker IP never in benign | After every data change |
| Smoke test | Whole pipeline on tiny data | 100-row dataset through train, detect, alert, action in dry-run | Before each tag |
| Integration test | Testbed behaviour | /health OK for all containers; one scenario creates labelled flows; block action stops an attack | After testbed changes |
| Resource test | Memory and time | Peak RAM and runtime recorded for each heavy job in logs/resources.csv | Every heavy run |
| Result sanity | Plausibility | F1 above 99.9 percent triggers investigation; metrics reproduced with another seed | Before reporting |

### Quality rules
- No phase is "done" until its tests pass and its learning note exists.
- Fixed seeds: the same seed must give the same result (within small floating point differences).
- Keep a results/failures.md for runs that failed or behaved badly, with the reason. Honest negative results are valuable in a thesis.
# PART 9: TROUBLESHOOTING GUIDE
Always start here: run make diag and read the output. Then find the symptom below. If still stuck, give the agent the diagnostic report, the exact command that failed, and the full error text. Change one thing at a time and re-test.
## 9.1 Troubleshooting Protocol for the Agent
- Reproduce the problem with the smallest possible command. Copy the full error.
- Run make check and make diag. Is memory, disk or temperature the cause?
- Search this guide. Then read the official documentation or --help of the exact installed version.
- Form one hypothesis, change one thing, and re-run. Record what worked in docs/troubleshooting_log.md.
- If two attempts fail, stop and ask the student. Do not install random packages or edit system files to try to fix things.
## 9.2 Problem Tables
### A. Laptop freezes, slows down or crashes

| Symptom | Likely cause | What to do |
| --- | --- | --- |
| Whole system freezes while training | RAM exhausted and swap thrashing | Stop the job. Lower sample size, batch size or clients per round. Use run_limited.sh. Confirm earlyoom is active. Close the browser and stop Docker (make down) before training. |
| Process disappears with "Killed" | Kernel or earlyoom killed it for memory | journalctl -k \| grep -i killed. Reduce data (float32, sampling), reduce DP or SHAP background size, run one experiment at a time. |
| Mouse lags, fan loud, temperature high | Sustained CPU load | sensors; pause 10 minutes; use nice; reduce workers to 1; improve airflow. |
| No space left on device | Disk full (PCAPs, Docker images, logs) | df -h; make clean-pcaps; docker system df; docker image prune (ask first); delete old logs. |
| Swap is not active after reboot | Missing fstab entry | swapon --show; check /etc/fstab has the swap file line; sudo swapon -a. |


### B. Docker and the testbed

| Symptom | Likely cause | What to do |
| --- | --- | --- |
| permission denied on docker | User not in docker group | sudo usermod -aG docker $USER, then log out and in. Check with groups. |
| docker compose not found | Compose plugin not installed | Try sudo apt install docker-compose-v2 or docker-compose. Adjust the Makefile to use the available command. |
| Docker daemon not running | Service stopped | sudo systemctl status docker; sudo systemctl start docker; check daemon.json for JSON errors. |
| Container exits immediately | App error or memory limit too low | docker logs <name>; raise mem_limit slightly; check the Dockerfile CMD. |
| Container killed (OOMKilled) | Memory limit exceeded | docker inspect <name> --format '{{.State.OOMKilled}}'; optimise the app or raise the limit within the budget. |
| Subnet or bridge name conflict | Old network or VPN uses the same range | docker network ls; docker network rm <old>; choose another subnet in the compose file. |
| Cannot reach container from host | Internal network rules | Use docker exec for tests, or run tests from the attacker container. |
| Image build fails (apt/pip) | No internet during build, mirror issue | Build with internet; retry; pin a Debian slim base; build one image at a time. |


### C. Python environment and packages

| Symptom | Likely cause | What to do |
| --- | --- | --- |
| externally-managed-environment error | Using system pip on Kali | Activate .venv (source .venv/bin/activate). Never use --break-system-packages. |
| Torch, Opacus or SHAP will not install | Python version too new or version mismatch | Use Python 3.11 via uv. Install CPU torch from the PyTorch CPU index first, then Opacus and SHAP. Pin versions that work together in requirements.lock. |
| NFStream install or import fails | Missing libpcap-dev or compiler, or wheel unavailable | sudo apt install libpcap-dev build-essential python3-dev; reinstall in the venv; fallback: Zeek in Docker. |
| ImportError: numpy ... binary incompatibility | Mixed numpy versions | Recreate the venv; install in order: numpy, pandas, then others; avoid mixing pip and apt Python packages. |
| Agent suggests a package that does not exist | Hallucinated name | Check the exact name and project page on PyPI before installing. Prefer well-known packages. |


### D. Data and machine learning

| Symptom | Likely cause | What to do |
| --- | --- | --- |
| CSV read error (UnicodeDecodeError) | CICIDS2017 files contain non-UTF-8 text | Read with encoding='latin-1'. |
| NaN or inf in features | Division by zero in the original feature extraction | Replace inf with NaN and drop or impute; log how many rows were removed. |
| F1 above 99.9 percent | Leakage or duplicates; trivial feature | Remove duplicates before splitting; drop IDs and timestamps; check feature importance; use time split; compare with a shuffled-label model. |
| Model predicts all benign | Severe class imbalance | Use class weights or focal loss; stratified sampling; lower threshold; report per-class recall, not accuracy. |
| Results change every run | Seeds not fixed | Call set_seed; set DataLoader generator; record seeds in output. |
| Federated model worse than local models | Strong non-IID data or too few rounds | Try FedProx, more rounds, smaller learning rate, local fine-tuning; check each bank's class mix. |
| Training too slow | CPU only and large data | Sample data, smaller MLP, fewer rounds for development; run final runs overnight under run_limited.sh. |


### E. Capture and feature extraction

| Symptom | Likely cause | What to do |
| --- | --- | --- |
| tcpdump: no such device | Wrong bridge name | ip -br link \| grep br-; use fixed names in compose (com.docker.network.bridge.name). |
| Permission denied for capture | Needs privileges | Run tcpdump with sudo. Do not run the whole Python environment as root. |
| PCAP files huge | Full packet capture | Use -s 128; rotate with -G; compress; delete after extraction. |
| No attack flows in output | Scenario not running or wrong window | Check scenario logs and timestamps; verify the attacker IP; confirm capture started before the attack. |
| Labels do not match schedule | Clock or window offset | All containers share the host clock; allow a small tolerance; mark overlap flows uncertain. |
| NFStream produces almost no flows | Wrong timeouts or filtered packets | Check idle_timeout and active_timeout; confirm packets exist with tcpdump -r file.pcap \| head. |


### F. Federated learning, privacy and robustness

| Symptom | Likely cause | What to do |
| --- | --- | --- |
| Flower API errors (start_server not found, etc.) | Flower changes between versions | Read the quickstart for the installed version; use flwr new templates; pin the version. |
| Flower uses too much memory | Simulation engine overhead | Use the custom simulator for experiments; use Flower only for the 3-client demo. |
| Opacus error about BatchNorm or unsupported layer | Layer not supported | Replace with GroupNorm or remove; validate with the Opacus validator. |
| DP training diverges or accuracy collapses | Noise too high or clip too small | Lower noise multiplier, raise clipping norm slightly, increase batch size, train longer; report the trade-off. |
| Epsilon grows too large | Many rounds and steps | Reduce local steps or rounds; use a larger noise multiplier; compute epsilon with the accountant over total steps. |
| Poisoning defence hurts clean accuracy | Aggregator too aggressive | Tune trim ratio; use norm clipping; report the trade-off honestly. |


### G. Explanations, dashboard and database

| Symptom | Likely cause | What to do |
| --- | --- | --- |
| SHAP is very slow | Large background or many samples | Background of 100 or fewer; explain only alerted flows; use TreeExplainer for trees; cache. |
| SHAP errors with the PyTorch model | Explainer type or version issue | Try GradientExplainer instead of DeepExplainer; set the model to eval mode; pass float32 tensors. |
| Streamlit shows old data | No refresh | Use auto-refresh (the Streamlit fragment run_every option or the streamlit-autorefresh package). |
| Streamlit port already in use | Previous instance running | pkill -f streamlit or use --server.port 8502. |
| database is locked | Concurrent writes | Enable WAL; use short transactions; one writer per table; retry with small backoff. |
| Telegram message fails | Token, chat id or internet | Test the token with a simple request; check .env; keep Telegram optional. |


### H. Response engine

| Symptom | Likely cause | What to do |
| --- | --- | --- |
| iptables fails inside the container | Missing capability or backend mismatch | Container needs cap_add: [NET_ADMIN]; if you see nftables errors, install iptables-legacy and use update-alternatives. |
| Block does not stop the attack | Rule order or wrong container | Use -I INPUT (insert at top); confirm target container with docker exec <c> iptables -L -n; verify the attacker IP. |
| docker network disconnect fails | Wrong network name | docker network ls; compose prefixes names with the project name. |
| Responder blocked the wrong system | Allow-list missing | Stop responder; roll back; add the host to allowlist.yaml; add a test. |


### I. Post-quantum prototype

| Symptom | Likely cause | What to do |
| --- | --- | --- |
| import oqs tries to build and fails | Missing git, CMake or compiler | sudo apt install git cmake ninja-build build-essential libssl-dev; retry. Fallback: kyber-py. |
| Algorithm name not enabled | Naming difference in installed version | Print oqs.get_enabled_kem_mechanisms() and use the listed name (ML-KEM-768 or Kyber768). |
| Timings look too good or too bad | Warm-up and noise | Warm up first; repeat 30 times; report mean and confidence interval. |


### J. Git, VS Code and the agent

| Symptom | Likely cause | What to do |
| --- | --- | --- |
| Large file rejected by GitHub | Data or model committed | Remove from history (ask the student), add to .gitignore, store outside Git. |
| Secret committed by accident | Token in a file | Revoke the token immediately, remove it from history, use .env. |
| Agent loses context | Long session | Start a new session, paste the Starter Prompt, point to docs/DECISIONS.md and the last learning note. |
| Agent makes huge changes | Task too big | Revert with Git; ask for one small step with a plan first. |
| Agent says it works but shows no output | Unverified claim | Reply: "Show the command and the exact output." |

## 9.3 Red Flags the Student Must Watch For
- The agent runs sudo commands, rm -rf or docker system prune without asking.
- Any scan or attack command with an IP outside 172.31.0.0/16.
- Metrics that look perfect with no explanation. Results that cannot be reproduced.
- New packages added without checking the official page, or versions changed without re-testing.
- Secrets, datasets or large models appearing in git status.
- Changes to the research design (metrics, hypotheses, scope) without a note in DECISIONS.md.
# PART 10: AFTER THE PROJECT
## 10.1 Master Plan Summary

| When | Milestone | Tag |
| --- | --- | --- |
| Week 2 | Safe environment and repository | phase-0-done |
| Week 5 | Public baseline results | phase-1-done |
| Week 9 | Federated results on public data and Flower demo | phase-2-done |
| Week 14 | Testbed and own dataset | phase-3-done |
| Week 17 | Tier 1 complete (thesis-safe) | tier-1-complete |
| Week 22 | Privacy, robustness and drift results | tier-2-ml-complete |
| Week 27 | Working detector, dashboard and responder | phase-6-done |
| Week 32 | Response experiments and study | tier-2-complete |
| Week 35 | Post-quantum prototype and designs | tier-3-complete |
| Week 40 | Results frozen, reproducibility package | v1.0-experiments |
| Week 48 | Thesis defended, release published | v1.0-release |

## 10.2 What Comes Next After the Thesis
- Publish: one paper on the federated banking IDS and dataset, and one on explainable tiered response. Present at a regional cybersecurity or AI conference.
- Pilot with a bank (6 to 12 months): with a supporting letter and regulator guidance, run the framework on anonymised, aggregated telemetry from one real institution in read-only mode, with human approval for every action.
- Governance: draft a data-sharing and model-governance agreement for federated defence among banks (who trains, who audits, incident handling, liability).
- Integrate real tools: implement the responder interface for Wazuh or a commercial EDR so the framework plugs into existing security operations.
- Strengthen security: independent review of the cryptography and the federated protocol; add secure aggregation to production-grade standard; adopt full post-quantum TLS as libraries mature.
- Extend beyond banking: mobile money operators, telecoms, health and e-government with the same federated approach.
- Regional scaling: EAC cross-border cooperation using the scaling model from Phase 8.
- PhD direction: federated and privacy-preserving defence, robust learning against adaptive adversaries, safe autonomy for security agents.
## 10.3 If Things Go Wrong: Fallback Plan

| If this happens | Do this | Thesis still valid? |
| --- | --- | --- |
| Testbed cannot run with 3 banks | Run one bank at a time; combine datasets offline; use 2 banks plus public partitions | Yes |
| NFStream will not work | Use Zeek in Docker to produce flows | Yes |
| Opacus or SHAP incompatible | Manual DP-SGD (clip and noise) and permutation importance | Yes (state the limitation) |
| Analyst study has too few participants | Report as a pilot with qualitative feedback | Yes |
| Post-quantum library will not build | Use pure-Python ML-KEM or present design analysis | Yes |
| Time is running out after Phase 4 | Stop adding features; write the thesis on Tier 1 plus whatever Tier 2 is finished | Yes |
| Laptop fails | Restore from GitHub and external backup; use Colab or Kaggle for compute | Yes |

# APPENDICES
## Appendix A: Prompts the Student Can Paste to the Agent
### A.1 Starter prompt (paste at the start of every new session)

```text
You are my coding agent for a master's research project on a federated, explainable,
quantum-safe AI defence framework for banks in Rwanda.
1. Read docs/MASTER_PLAN (all parts) and AGENTS.md. Follow Part 2 rules strictly.
2. My laptop: Kali Linux, 8 GB RAM, 125 GB SSD, 2.3 GHz CPU. Never freeze it:
use make check, run_limited.sh, one heavy job at a time, and the runtime modes.
3. I am not an expert coder. Explain each step in simple words, show real command
output as evidence, and ask before using sudo, installing system packages, or deleting.
4. Work only on the phase I name. Read docs/DECISIONS.md and the last learning note first.
5. Start by telling me: the current phase, the mode, your plan in under 10 lines,
the files you will create, and any risk. Then wait for my "go".
```

### A.2 Phase kickoff prompt

```text
Start Phase <N> from the master plan. Re-read its Definition of Done.
Run make check. Give me the plan (commands, files, risks, expected RAM use).
Wait for my confirmation before any sudo, install or delete.
```

### A.3 Debug prompt

```text
This failed: <command>. Here is the full error: <paste>.
Run make diag and read it. Follow the troubleshooting protocol in Part 9:
reproduce small, one hypothesis at a time, check the official docs for the installed
version. Do not install random packages. Tell me what you changed and show the result.
```

### A.4 Review prompt (end of phase)

```text
Phase <N> is finished? Show: (1) tests passing with output, (2) the Definition of Done
checklist with evidence, (3) peak RAM and runtime of heavy jobs, (4) files created,
(5) docs/learning/phaseN.md in simple English with 5 examiner questions and answers.
Then commit and tag phase-N-done.
```

### A.5 Safety prompt (if the agent behaves risky)

```text
Stop. Do not run more commands. Explain what you were about to do and why.
Check it against Part 2 rules and the allow-list of safe targets (172.31.0.0/16 only).
Propose a safer way and wait for my approval.
```

## Appendix B: Command Cheat Sheet

| Task | Command |
| --- | --- |
| Activate Python environment | source .venv/bin/activate |
| Resource report | make check; free -h; htop; df -h /; sensors |
| Docker status | docker ps; docker stats --no-stream; docker logs <name> |
| Start or stop testbed | make up; make down |
| Enter a container | docker exec -it bankA-gw sh |
| List bridge interfaces | ip -br link \| grep br- |
| Read a PCAP | tcpdump -nr file.pcap \| head |
| Run tests | make test; pytest -q |
| Lint | ruff check src tests |
| Git save | git add -A && git commit -m "phaseN: message" && git push |
| Tag a phase | git tag phase-N-done && git push --tags |
| Past memory kills | journalctl -k \| grep -i -E "oom\|killed process" \| tail |
| Open dashboard | make dashboard, then browse to http://127.0.0.1:8501 |

## Appendix C: Glossary for the Moderator

| Term | Plain meaning |
| --- | --- |
| Flow | A summary of one conversation between two computers: who, which port, how many packets, how long. |
| Feature | A number describing a flow (for example packets per second). |
| Non-IID | Each bank's data looks different from the others, which makes shared learning harder. |
| Federated learning | Banks train locally and share only model updates. |
| FedAvg / FedProx | Ways to average the banks' updates. FedProx helps when data is very different. |
| Differential privacy (epsilon) | A mathematical privacy guarantee. Smaller epsilon means stronger privacy and usually lower accuracy. |
| Evasion attack | Changing an attack slightly so the AI does not notice it. |
| Poisoning attack | Feeding bad training data or bad updates to damage the model. |
| SHAP | A method that shows which features pushed the AI toward its decision. |
| Incident | A group of related alerts treated as one case. |
| Playbook | A written plan: if attack type X, do action Y. |
| Risk tier | How dangerous an automatic action could be: low, medium or high. |
| Dry-run | Pretend to run an action and only print what would happen. |
| Time to contain | Time from the first malicious packet until the attack is stopped. |
| ML-KEM / Kyber | A quantum-resistant way to agree on a secret key. |
| Hybrid key exchange | Combine classical and quantum-resistant methods so you are safe if either is broken. |
| Hold-out bank | A bank kept completely out of training to test how well the model works on a new institution. |

## Appendix D: Ethics and Consent Checklist

| Item | Done when |
| --- | --- |
| Ethics approval | Written approval from the university before any participant sees the dashboard. |
| Information sheet | Explains purpose, tasks (about 30 to 40 minutes), voluntary participation, right to withdraw, anonymity. |
| Consent form | Signed or recorded before the session. Stored separately from responses. |
| Anonymity | Participant codes only. No names, emails or IP addresses stored with answers. |
| Data storage | Study data in an encrypted or access-controlled folder. Retention period stated. |
| Testbed safety | Confirm attacks ran only on internal Docker networks. Screenshot of docker network ls and subnet list in the appendix. |
| Release review | Dataset, scripts and playbooks checked for misuse risk before open release. |

## Appendix E: Code Skeletons for Phase 0 and Phase 3
These are starting points. The agent must test and adapt them, and must read official documentation for the installed versions.
### E.1 `scripts/check.sh`

```text
#!/usr/bin/env bash
echo "== RAM/Swap =="; free -h
echo "== Disk ==";    df -h / \| tail -1
echo "== CPU =="; nproc; uptime
echo "== Temp =="; sensors 2>/dev/null \| grep -E "Core\|temp" \| head -4
echo "== Docker =="; docker ps --format '{{.Names}}\t{{.Status}}' 2>/dev/null
echo "== Python =="; python --version 2>/dev/null
avail=$(awk '/MemAvailable/ {printf "%d", $2/1024}' /proc/meminfo)
echo "Available RAM: ${avail} MB"
if [ "$avail" -lt 1500 ]; then echo "WARNING: under 1.5 GB free. Stop and close apps."; exit 1; fi
```

### E.2 `scripts/run_limited.sh` (memory cap, low priority, timeout)

```text
#!/usr/bin/env bash
# usage: scripts/run_limited.sh [-m MB] [-t SECONDS] command args...
MEM=5000; TIMEOUT=14400
while getopts "m:t:" o; do case $o in m) MEM=$OPTARG;; t) TIMEOUT=$OPTARG;; esac; done
shift $((OPTIND-1))
bash scripts/check.sh \|\| exit 1
export OMP_NUM_THREADS=${OMP_NUM_THREADS:-2} MKL_NUM_THREADS=${MKL_NUM_THREADS:-2}
if command -v systemd-run >/dev/null; then
# cgroup memory cap; swap use limited. If this fails, see troubleshooting A
exec systemd-run --user --scope -q -p MemoryMax=${MEM}M -p MemorySwapMax=2G \
nice -n 10 timeout $TIMEOUT "$@"
else
exec nice -n 10 timeout $TIMEOUT "$@"
fi
```

### E.3 `scripts/diag.sh` (diagnostic bundle for troubleshooting)

```text
#!/usr/bin/env bash
out=logs/diag_$(date +%Y%m%d_%H%M%S).txt; mkdir -p logs
{
echo "## date"; date
echo "## system"; uname -a; cat /etc/os-release \| head -3
echo "## resources"; free -h; df -h /; nproc; sensors 2>/dev/null \| head -8
echo "## python"; which python; python --version; pip list 2>/dev/null \| head -60
echo "## docker"; docker version --format '{{.Server.Version}}' 2>&1
docker ps -a --format '{{.Names}} {{.Status}}'; docker stats --no-stream 2>&1 \| head -10
echo "## recent oom kills"; journalctl -k 2>/dev/null \| grep -i -E "oom\|killed process" \| tail -5
echo "## git"; git status --short \| head -20; git log --oneline \| head -5
echo "## last logs"; ls -t logs \| head -5
} > "$out" 2>&1
echo "Diagnostic written to $out"
```

### E.4 `testbed/docker-compose.yml` (skeleton for banks A and B; repeat for C)

```text
name: bankfl
x-gw: &gw
build: ./images/bank-gw
cap_add: [NET_ADMIN]
mem_limit: 192m
cpus: 0.5
pids_limit: 200
restart: "no"
x-traffic: &traffic
build: ./images/traffic-gen
mem_limit: 128m
cpus: 0.3
pids_limit: 100
restart: "no"
networks:
bankA_net:
driver: bridge
internal: true
driver_opts: { com.docker.network.bridge.name: br-bankA }
ipam: { config: [ { subnet: 172.31.1.0/24 } ] }
bankB_net:
driver: bridge
internal: true
driver_opts: { com.docker.network.bridge.name: br-bankB }
ipam: { config: [ { subnet: 172.31.2.0/24 } ] }
services:
bankA-gw:
<<: *gw
container_name: bankA-gw
environment: { BANK_ID: A }
networks: { bankA_net: { ipv4_address: 172.31.1.10 } }
bankA-traffic:
<<: *traffic
container_name: bankA-traffic
environment: { BANK_ID: A, TARGET: "172.31.1.10", PROFILE: /cfg/profile_A.yaml }
networks: { bankA_net: { ipv4_address: 172.31.1.20 } }
depends_on: [bankA-gw]
# bankB-gw, bankB-traffic: same pattern with 172.31.2.x
attacker:
build: ./images/attacker
container_name: attacker
mem_limit: 384m
cpus: 1.0
pids_limit: 300
cap_add: [NET_RAW]
restart: "no"
networks:
bankA_net: { ipv4_address: 172.31.1.66 }
bankB_net: { ipv4_address: 172.31.2.66 }
```

### E.5 Alert record (JSON) stored in `incidents`

```text
{
"id": 1042, "created_ts": "2026-11-30T10:21:07Z", "bank": "A",
"src_ip": "172.31.1.66", "dst_ip": "172.31.1.10", "dst_port": 8000,
"attack_class": "bruteforce", "score": 0.97, "flow_count": 214,
"model_version": "global_v1", "risk_tier": "medium",
"proposed_action": {"type": "block_ip", "target": "172.31.1.66"},
"explanation_text": "Flagged as brute force because: a very large number of short requests from one source; almost no data returned; repeated connections to the login service.",
"top_features": [["bidirectional_packets", 0.31], ["dst2src_bytes", -0.22], ["bidirectional_duration_ms", -0.18]],
"status": "new"
}
```

### E.6 `configs/playbooks.yaml` (example)

```text
bruteforce:
action: block_ip
tier: medium
auto: true
min_score: 0.90
recon_scan:
action: rate_limit
tier: low
auto: true
min_score: 0.80
exfil_beacon:
action: isolate_container
tier: high
auto: false        # analyst must approve
min_score: 0.85
ransomware_sim:
action: isolate_container
tier: high
auto: false
min_score: 0.85
default_low_confidence:
action: tag
tier: low
auto: true
```

### E.7 `configs/explanations.yaml` (example)

```text
bidirectional_packets:
high: "a very large number of packets"
low:  "very few packets"
bidirectional_duration_ms:
high: "a connection that stays open for a long time"
low:  "a very short connection"
dst2src_bytes:
high: "a large amount of data sent back to the client"
low:  "almost no data returned"
src2dst_syn_packets:
high: "many connection attempts in a short time"
bidirectional_rst_packets:
high: "many connections reset or refused"
```

## Appendix F: Master Checklist

| Done | Item | Phase |
| --- | --- | --- |
| [ ] | Swap, earlyoom, Docker, Python 3.11 venv, repo with AGENTS.md | 0 |
| [ ] | CICIDS2017 and UNSW-NB15 cleaned, leakage tests pass, baselines reported | 1 |
| [ ] | FL simulator with FedAvg, FedProx, median, trimmed mean, Krum, fine-tuning; hold-out bank; Flower demo | 2 |
| [ ] | Docker testbed (3 banks + attacker) under memory limits; 7 attack classes captured; labelled dataset; datasheet | 3 |
| [ ] | Federated models on testbed data; SHAP explanations; global_v1 model package; tag tier-1-complete | 4 |
| [ ] | DP-SGD with epsilon curve; evasion, poisoning and drift results; defences | 5 |
| [ ] | Detector, incident grouping, SQLite, Streamlit dashboard, notifications, responder with rollback | 6 |
| [ ] | Response experiments (C0, C1, C2); ethics approval; analyst study with at least 10 participants | 7 |
| [ ] | Hybrid ML-KEM channel prototype and benchmark; agent-SOC design; EAC scaling note | 8 |
| [ ] | 10-seed final runs; statistics; all figures; results index; make reproduce; dataset release | 9 |
| [ ] | Thesis written and defended; paper submitted; repository released | 10 |

