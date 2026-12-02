#!/usr/bin/env bash
set -u

echo "== RAM/Swap =="
free -h

echo "== Disk =="
df -h . | tail -1

echo "== CPU =="
nproc
uptime

echo "== Temp =="
sensors 2>/dev/null | grep -E "Package|Core|temp" | head -6 || echo "sensors unavailable"

echo "== Services =="
if command -v systemctl >/dev/null 2>&1; then
    echo "earlyoom: $(systemctl is-active earlyoom 2>/dev/null || echo unknown)"
    echo "docker:   $(systemctl is-active docker 2>/dev/null || echo unknown)"
fi

echo "== Docker =="
if command -v docker >/dev/null 2>&1; then
    docker ps --format '{{.Names}}\t{{.Status}}' 2>&1 || true
else
    echo "docker not installed"
fi

echo "== Python =="
if [ -x ".venv/bin/python" ]; then
    .venv/bin/python --version
else
    python3 --version 2>/dev/null || echo "python not found"
fi

avail=$(awk '/MemAvailable/ {printf "%d", $2/1024}' /proc/meminfo)
echo "Available RAM: ${avail} MB"
if [ "$avail" -lt 1500 ]; then
    echo "WARNING: under 1.5 GB free. Stop and close apps."
    exit 1
fi
