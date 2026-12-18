#!/usr/bin/env bash
# Start dcgm-exporter + Prometheus + Grafana on one GPU VM (Lab 04).
# All ports are bound to 127.0.0.1 only: reach them from your Mac with an SSH tunnel:
#   ssh -i <key> -L 3000:localhost:3000 -L 9090:localhost:9090 -L 9400:localhost:9400 <user>@<ip>
# Then open http://localhost:3000 (Grafana, admin/admin -> change it), http://localhost:9090 (Prometheus).
#
#   ./run-stack.sh up      start everything
#   ./run-stack.sh down    stop and remove the containers
set -euo pipefail
cd "$(dirname "$0")"

# Pin a tag for repeatable labs (see https://github.com/NVIDIA/dcgm-exporter/releases); 'latest' is the documented default.
DCGM_EXPORTER_TAG="${DCGM_EXPORTER_TAG:-latest}"
NET=gpumon

case "${1:-up}" in
  up)
    docker network inspect "$NET" >/dev/null 2>&1 || docker network create "$NET"

    docker run -d --name dcgm-exporter --network "$NET" --restart unless-stopped \
      --gpus all --cap-add SYS_ADMIN -p 127.0.0.1:9400:9400 \
      "nvcr.io/nvidia/k8s/dcgm-exporter:${DCGM_EXPORTER_TAG}"

    docker run -d --name prometheus --network "$NET" --restart unless-stopped \
      -p 127.0.0.1:9090:9090 \
      -v "$PWD/prometheus.yml:/etc/prometheus/prometheus.yml:ro" \
      prom/prometheus

    docker run -d --name grafana --network "$NET" --restart unless-stopped \
      -p 127.0.0.1:3000:3000 \
      -v "$PWD/grafana-provisioning:/etc/grafana/provisioning:ro" \
      grafana/grafana

    echo "Waiting for dcgm-exporter..."
    for _ in $(seq 1 30); do
      if curl -sf http://localhost:9400/metrics >/dev/null; then break; fi
      sleep 2
    done
    echo "Metric names this exporter version publishes (names changed in exporter 4.9+):"
    curl -s http://localhost:9400/metrics | grep -E '^# HELP' | awk '{print "  " $3}' | sort -u | head -40
    echo
    echo "Prometheus targets: http://localhost:9090/targets (via tunnel)   Grafana: http://localhost:3000"
    ;;
  down)
    docker rm -f grafana prometheus dcgm-exporter 2>/dev/null || true
    docker network rm "$NET" 2>/dev/null || true
    ;;
  *) echo "usage: $0 up|down"; exit 1 ;;
esac
