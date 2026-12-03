#!/bin/bash
# Study-1 suite: runs E1..E5 in dependency order (see PROTOCOL.md §6). Run from the repository root or anywhere.
set -e
cd "$(dirname "$0")/../.."
for step in run_e1 run_e2 run_e3 run_e4 run_e5; do
  echo "=== $step start $(date +%H:%M:%S) ==="
  uv run --frozen --no-sync python "studies/study1/$step.py"
done
echo "=== SUITE COMPLETE $(date +%H:%M:%S) ==="
