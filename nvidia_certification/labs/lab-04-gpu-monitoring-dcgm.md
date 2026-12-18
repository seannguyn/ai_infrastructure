# Lab 04: GPU Monitoring with DCGM, Prometheus and Grafana

> **Exam link:** NCA-AIIO 3.1 (monitoring and management), 3.3 (GPU monitoring metrics) · **Notes:** [AIIO 3.3 GPU monitoring](../nca-aiio/03-ai-operations/03-gpu-monitoring.md), [Fundamentals 11 Operations](../00-fundamentals/11-operations-and-monitoring.md)
> **Where:** AWS `g6.xlarge` · **Time:** ~1.5 h · **Cost:** ~$2

## Goal
Use the same tools a GPU cluster operator uses:
- **DCGM** for health checks and diagnostics.
- **dcgm-exporter → Prometheus → Grafana** for fleet dashboards.
- The **"100% utilization" illusion**, which shows why `nvidia-smi` GPU-Util is not a measure of efficiency.

```mermaid
flowchart LR
  G["GPU"] --> H["DCGM host engine"]
  H --> E["dcgm-exporter :9400/metrics"]
  E --> P["Prometheus (scrape every 5 s)"]
  P --> GR["Grafana dashboards"]
  P --> AM["Alertmanager (pro level)"]
  H --> CLI["dcgmi CLI: health, diag, dmon"]
```

## 1. Launch
```bash
INSTANCE_TYPE=g6.xlarge MAX_HOURS=3 ./gpu-up.sh                  # labs/00-setup/aws
```
On the VM: `vm-bootstrap.sh` + `NGC_PYTORCH` (see Lab 01).

## 2. Install DCGM
```bash
dcgmi --version 2>/dev/null || {
  DIST=$(. /etc/os-release; echo ubuntu${VERSION_ID//./})        # ubuntu2204 / ubuntu2404
  wget -q https://developer.download.nvidia.com/compute/cuda/repos/${DIST}/x86_64/cuda-keyring_1.1-1_all.deb
  sudo dpkg -i cuda-keyring_1.1-1_all.deb && sudo apt-get update
  CUDA_MAJOR=$(nvidia-smi | sed -nE 's/.*CUDA Version: ([0-9]+).*/\1/p')
  sudo apt-get install -y --install-recommends datacenter-gpu-manager-4-cuda${CUDA_MAJOR}
}
sudo systemctl --now enable nvidia-dcgm
dcgmi discovery -l
```
> [!CAUTION]
> Adding NVIDIA's CUDA apt repo makes newer **driver** packages visible. Don't run `apt upgrade` blindly on a GPU node: an unplanned driver upgrade breaks `nvidia-smi` until reboot. That's a classic outage cause. In production, pin the driver (`apt-mark hold`) and upgrade it in a maintenance window.

## 3. Health and diagnostics
```bash
dcgmi group -l                                # default group 0 = all GPUs
dcgmi health -g 0 -s a                        # enable all background health watches
dcgmi health -g 0 -c                          # check: should be Healthy
dcgmi diag -r 1                               # quick (seconds): deployment/sanity checks
dcgmi diag -r 2                               # medium (~2 min): adds PCIe, memory and short stress tests
# dcgmi diag -r 3                             # long (~15–30 min): burn-in. Use it for acceptance tests, not here
```
> [!NOTE]
> **What this teaches:** diag levels map to operations:
> - `-r 1`: before every job or node boot.
> - `-r 2`: after maintenance.
> - `-r 3/4`: burn-in and acceptance (commissioning, RMA verification).
>
> Health watches catch **XID errors, ECC/row-remap events, PCIe replays, thermal and power violations** while jobs run.

## 4. Live metrics with `dcgmi dmon`
```bash
dcgmi dmon -l | head -40                      # list field IDs
# 150 temp, 155 power, 203 GPU util, 204 mem-copy util, 252 FB used,
# 1002 SM_ACTIVE, 1004 TENSOR_ACTIVE, 1005 DRAM_ACTIVE
dcgmi dmon -e 150,155,203,204,252,1002,1004,1005
```
Keep this running in **window 2**.

## 5. The "100% utilization" illusion
In **window 1**:
```bash
docker run --rm --gpus all -v ~/scripts:/s $NGC_PYTORCH python /s/util_illusion.py --mode tiny --seconds 60
docker run --rm --gpus all -v ~/scripts:/s $NGC_PYTORCH python /s/util_illusion.py --mode full --seconds 60
```
Fill in from window 2 (and `nvidia-smi` in window 3):

| Mode | nvidia-smi GPU-Util | DCGM 203 GPU_UTIL | 1002 SM_ACTIVE | 1004 TENSOR_ACTIVE | Power (W) |
|---|---|---|---|---|---|
| tiny (1 block) | | | | | |
| full (big matmul) | | | | | |

> [!IMPORTANT]
> **What this teaches** (a favourite exam trap, AIIO 3.3):
> - `utilization.gpu` = **% of time at least one kernel was running.** One thread block on one SM counts as "100%".
> - **SM_ACTIVE** (fraction of SMs busy), **SM_OCCUPANCY**, **TENSOR_ACTIVE** and **DRAM_ACTIVE** are the DCGM **profiling (DCP) metrics** that show real efficiency.
> - **Power draw** is a surprisingly honest proxy: an idle-ish GPU at "100%" draws little power.

## 6. Fleet monitoring: dcgm-exporter + Prometheus + Grafana
```bash
cd ~/scripts/monitoring && ./run-stack.sh up
```
From your **Mac**, open an SSH tunnel. Every port is bound to localhost on the VM, so nothing is exposed to the internet:
```bash
ssh -i ~/.ssh/nvidia-lab-<region>.pem -L 3000:localhost:3000 -L 9090:localhost:9090 -L 9400:localhost:9400 ubuntu@<ip>
```
1. http://localhost:9400/metrics: the raw exporter text format. Find GPU temperature, power, and utilization. The script printed the metric names your exporter version uses; names changed in exporter 4.9+, so use what *your* version shows.
2. http://localhost:9090/targets: the `dcgm-exporter` target should be **UP**.
3. In Prometheus → Graph, try (adjust names to your exporter's):
   ```
   DCGM_FI_DEV_GPU_TEMP
   DCGM_FI_DEV_POWER_USAGE
   avg_over_time(DCGM_FI_DEV_GPU_UTIL[1m])
   DCGM_FI_PROF_SM_ACTIVE          # profiling metric: may need enabling, see "If it fails"
   ```
4. http://localhost:3000 (Grafana, admin/admin, then change it). The Prometheus data source is already provisioned. Import a dashboard: **Dashboards → New → Import** → ID `12239` ("NVIDIA DCGM Exporter Dashboard"), or the JSON in the [dcgm-exporter repo's `grafana/` folder](https://github.com/NVIDIA/dcgm-exporter/tree/main/grafana), which is kept in step with metric renames.
5. Re-run the `tiny` and `full` workloads and watch the dashboards react.

### Write an alert rule (thinking exercise)
Write the PromQL for each alert (answers below):
- (a) GPU temperature above 85 °C for 5 minutes
- (b) a GPU that is "busy" but doing little real work
- (c) any XID error in the last 10 minutes

<details><summary>Example answers</summary>

```
(a) max_over_time(DCGM_FI_DEV_GPU_TEMP[5m]) > 85      # or: DCGM_FI_DEV_GPU_TEMP > 85 with "for: 5m"
(b) avg_over_time(DCGM_FI_DEV_GPU_UTIL[10m]) > 90 and avg_over_time(DCGM_FI_PROF_SM_ACTIVE[10m]) < 0.2
(c) changes(DCGM_FI_DEV_XID_ERRORS[10m]) > 0
```
In production, also alert on: ECC double-bit errors and row-remap failures, NVLink errors, PCIe replay rate, power-violation and thermal-violation time, the GPU "falling off the bus" (missing series), and exporter down (`up == 0`).
</details>

## 7. Read the logs like an operator
```bash
sudo dmesg -T | grep -i -E "nvrm|xid" | tail        # XIDs show up here: e.g. 79 = GPU fell off the bus
nvidia-smi -q -d ECC,PAGE_RETIREMENT,ROW_REMAPPER | less   # ECC (if supported) and memory health
nvidia-smi -q -d PERFORMANCE                          # clock event (throttle) reasons
journalctl -u nvidia-dcgm --since "1 hour ago" --no-pager | tail
```
See the XID table in [AIIO 3.3](../nca-aiio/03-ai-operations/03-gpu-monitoring.md).

## If it fails
| Symptom | Fix |
|---|---|
| `dcgmi` "Unable to connect to host engine" | `sudo systemctl restart nvidia-dcgm` |
| DCP/profiling fields (1002–1005) blank | Only one client can own profiling. Stop the host engine (`sudo systemctl stop nvidia-dcgm`) while the exporter runs, or point the exporter at the host engine. Some cloud VMs don't expose profiling counters |
| Prometheus target DOWN | `docker logs dcgm-exporter`; check the containers share the `gpumon` network |
| Metric names differ from this guide | Exporter 4.9+ renamed metrics. Use `curl localhost:9400/metrics` names |

## Challenge questions
1. Why can a GPU show 100% utilization while doing almost no useful work? Which DCGM metrics reveal it?
2. Which `dcgmi diag` level would you run (a) before each job, (b) after replacing a GPU?
3. Name four GPU metrics you'd alert on in production, and why.
4. With GPU **time-slicing** enabled in Kubernetes, why is per-pod GPU attribution hard?

<details><summary>Answers</summary>

1. GPU-Util only measures time with ≥1 kernel resident, not how many SMs or Tensor Cores are busy. SM_ACTIVE, SM_OCCUPANCY, TENSOR_ACTIVE, DRAM_ACTIVE (and power) reveal it.
2. (a) `-r 1` (quick). (b) `-r 3` (or the extended level), as an acceptance test before returning the node to service.
3. Temperature/thermal violations (throttling and hardware risk), XID errors (driver/hardware faults), ECC/row-remap errors (failing memory → RMA), power (capacity and capping), and NVLink/PCIe errors (degraded collectives).
4. All pods share one physical GPU context in turn, so DCGM sees one device. NVIDIA's docs note that dcgm-exporter can't associate metrics with containers under time-slicing. MIG gives separate instances that *can* be attributed.
</details>

## Teardown
```bash
cd ~/scripts/monitoring && ./run-stack.sh down
exit
cd labs/00-setup/aws && ./gpu-down.sh && ./gpu-status.sh
```

## Lab notes
*Your illusion table, a screenshot of your Grafana dashboard, and your alert rules.*
