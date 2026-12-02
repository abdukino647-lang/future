#!/usr/bin/env bash
# Usage: scripts/run_limited.sh [-m MB] [-t SECONDS] command args...
set -euo pipefail

MEM=5000
TIMEOUT=14400
while getopts "m:t:" o; do
    case "$o" in
        m) MEM="$OPTARG" ;;
        t) TIMEOUT="$OPTARG" ;;
        *) exit 2 ;;
    esac
done
shift $((OPTIND - 1))

if [ "$#" -eq 0 ]; then
    echo "Usage: $0 [-m MB] [-t SECONDS] command [args...]" >&2
    exit 2
fi

bash scripts/check.sh || exit 1
export OMP_NUM_THREADS=${OMP_NUM_THREADS:-2}
export MKL_NUM_THREADS=${MKL_NUM_THREADS:-2}
export OPENBLAS_NUM_THREADS=${OPENBLAS_NUM_THREADS:-2}

if command -v systemd-run >/dev/null 2>&1 && systemd-run --user --scope -q true 2>/dev/null; then
    exec systemd-run --user --scope -q \
        -p "MemoryMax=${MEM}M" \
        -p MemorySwapMax=2G \
        nice -n 10 timeout "$TIMEOUT" "$@"
else
    exec nice -n 10 timeout "$TIMEOUT" "$@"
fi
