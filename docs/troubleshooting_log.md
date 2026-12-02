# Troubleshooting Log

## 2026-12-02 — Phase 0: `earlyoom.service` missing & `/etc/docker/daemon.json` failed
- **Symptom:** Running the Phase 0 setup block printed `tee: /etc/docker/daemon.json: No such file or directory` and `Failed to enable unit: Unit earlyoom.service does not exist`, while `docker-cli` and `docker-compose` (`2.40.3-3`) got installed.
- **Diagnostics (`apt-cache policy`, `dpkg -l`, `apt-cache search iotop`):**
  - On Kali 2026.3 (`kali-rolling`), `iotop` has no installation candidate (`Candidate: (none)`); it is replaced by `iotop-c` (`1.33-1`), and `docker-compose-v2` is replaced by `docker-compose` (`2.40.3-3`, which already provides `docker compose`).
  - Because `iotop` was missing, the first `apt install` line aborted before installing `earlyoom`, `libpcap-dev`, `suricata`, and `docker.io`.
  - Meanwhile `/etc/sysctl.d/99-swap.conf` (`vm.swappiness=20`) and `usermod -aG docker "$USER"` (`docker:x:131:jambo`) succeeded.
- **Fix:** Replace `iotop` with `iotop-c` (`sudo apt install -y earlyoom iotop-c libpcap-dev suricata docker.io`), create `/etc/docker` (`sudo mkdir -p /etc/docker`) before writing `/etc/docker/daemon.json`, then run `sudo systemctl enable --now earlyoom docker`.
