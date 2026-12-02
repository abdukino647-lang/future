#!/usr/bin/env bash
set -u

mkdir -p logs
out="logs/diag_$(date +%Y%m%d_%H%M%S).txt"

{
    echo "## date"
    date
    echo "## system"
    uname -a
    cat /etc/os-release | head -5
    echo "## resources"
    free -h
    df -h .
    swapon --show
    nproc
    sensors 2>/dev/null | head -12 || true
    echo "## python"
    if [ -x ".venv/bin/python" ]; then
        echo "venv: .venv/bin/python"
        .venv/bin/python --version
        if command -v uv >/dev/null 2>&1; then
            uv pip list --python .venv/bin/python 2>/dev/null | head -60 || true
        elif [ -x "$HOME/.local/bin/uv" ]; then
            "$HOME/.local/bin/uv" pip list --python .venv/bin/python 2>/dev/null | head -60 || true
        else
            .venv/bin/python -m pip list 2>/dev/null | head -60 || true
        fi
    else
        which python3 || true
        python3 --version || true
    fi
    echo "## docker"
    if command -v docker >/dev/null 2>&1; then
        docker version --format '{{.Server.Version}}' 2>&1 || true
        docker ps -a --format '{{.Names}} {{.Status}}' 2>&1 || true
        docker stats --no-stream 2>&1 | head -10 || true
    else
        echo "docker not installed"
    fi
    echo "## recent oom kills"
    journalctl -k 2>/dev/null | grep -i -E "oom|killed process" | tail -5 || true
    echo "## git"
    git status --short 2>&1 | head -20 || true
    git log --oneline 2>&1 | head -5 || true
    echo "## last logs"
    ls -t logs 2>/dev/null | head -5 || true
} > "$out" 2>&1

echo "Diagnostic written to $out"
