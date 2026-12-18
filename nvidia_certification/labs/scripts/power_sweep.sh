#!/usr/bin/env bash
# Power-cap sweep (Lab 09): how much performance do you lose per watt saved?
#   For each power limit: set it (nvidia-smi -pl), run a 30 s matmul load in the NGC container,
#   sample power/clock/temperature every second, record TFLOPS -> compute TFLOPS per watt.
# Restores the default power limit on exit (even on Ctrl-C).
#
# Usage:  sudo -E ./power_sweep.sh [gpu_index]        (needs NGC_PYTORCH exported, see vm-bootstrap.sh)
# Output: ~/power_sweep_<timestamp>.csv
set -euo pipefail

GPU="${1:-0}"
IMG="${NGC_PYTORCH:-nvcr.io/nvidia/pytorch:25.01-py3}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DURATION=30
OUT="${HOME}/power_sweep_$(date +%Y%m%d_%H%M%S).csv"

read -r PMIN PMAX PDEF < <(nvidia-smi -i "$GPU" --query-gpu=power.min_limit,power.max_limit,power.default_limit \
  --format=csv,noheader,nounits | tr -d ' ' | tr ',' ' ')
PMIN=${PMIN%.*}; PMAX=${PMAX%.*}; PDEF=${PDEF%.*}   # nvidia-smi -pl wants whole watts
echo "GPU $GPU power limits: min=${PMIN}W default=${PDEF}W max=${PMAX}W"

restore() { nvidia-smi -i "$GPU" -pl "$PDEF" >/dev/null 2>&1 && echo "Restored power limit to ${PDEF}W"; }
trap restore EXIT

# Can we change the limit at all? (Many cloud VMs say "not supported in current scope".)
if ! nvidia-smi -i "$GPU" -pl "$PDEF" >/dev/null 2>&1; then
  echo "WARNING: this VM does not allow changing the power limit. Running ONE pass at the default limit."
  echo "         (You still learn power-vs-load from telemetry. Try Nebius or bare metal for capping.)"
  LIMITS="$PDEF"
else
  LIMITS=""
  for pct in 100 85 70 55; do
    L=$(awk -v d="$PDEF" -v p="$pct" -v m="$PMIN" 'BEGIN{v=d*p/100; if (v<m) v=m; printf "%d", v}')
    LIMITS="$LIMITS $L"
  done
fi

echo "limit_w,avg_power_w,avg_sm_clock_mhz,max_temp_c,tflops,tflops_per_watt" > "$OUT"
for L in $LIMITS; do
  nvidia-smi -i "$GPU" -pl "$L" >/dev/null 2>&1 || true
  SAMPLES=$(mktemp)
  nvidia-smi -i "$GPU" --query-gpu=power.draw,clocks.sm,temperature.gpu --format=csv,noheader,nounits -l 1 > "$SAMPLES" &
  SMI_PID=$!
  RESULT=$(docker run --rm --gpus "\"device=${GPU}\"" -v "${SCRIPT_DIR}:/s" "$IMG" \
           python /s/matmul_bench.py --duration "$DURATION" 2>/dev/null | sed -n 's/.*RESULT tflops=\([0-9.]*\).*/\1/p')
  kill "$SMI_PID" 2>/dev/null || true
  # Ignore the first 8 samples (container start + warm-up)
  STATS=$(tail -n +9 "$SAMPLES" | awk -F', *' '{p+=$1; c+=$2; if ($3>t) t=$3; n++} END{if(n) printf "%.1f,%.0f,%d", p/n, c/n, t}')
  rm -f "$SAMPLES"
  AVGP=$(echo "$STATS" | cut -d, -f1)
  PERW=$(awk -v t="${RESULT:-0}" -v p="${AVGP:-1}" 'BEGIN{ if (p>0) printf "%.4f", t/p; else print "nan"}')
  echo "${L},${STATS},${RESULT:-nan},${PERW}" | tee -a "$OUT"
done

echo
echo "Saved: $OUT"
column -s, -t < "$OUT"
echo
echo "Look for the knee: the limit where TFLOPS drops slowly but watts drop quickly = best perf/W."
