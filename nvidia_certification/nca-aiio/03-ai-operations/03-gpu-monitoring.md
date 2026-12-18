# D3-03 · Monitoring GPUs: Key Measures & Criteria

> **Exam:** NCA-AIIO · Domain 3 · Objective **3.3**
> **Lab:** 🧪 [Lab 04 – DCGM monitoring](../../labs/lab-04-gpu-monitoring-dcgm.md) (includes the "100% util illusion" experiment) · 🧪 [Lab 09 – Power & thermal](../../labs/lab-09-power-thermal-telemetry.md)

## What the exam wants
Name the **metrics** to monitor on GPUs, what **normal vs abnormal** looks like, which **tools** expose them, and how to interpret common conditions: underutilisation, throttling, memory errors, XID errors.

---

## The metric catalogue

| Category | Metric | nvidia-smi field | DCGM field (example) | Why it matters |
|---|---|---|---|---|
| **Utilisation** | GPU utilisation % | `utilization.gpu` | `DCGM_FI_DEV_GPU_UTIL` | % of time **any** kernel was running. ⚠️ Coarse (see below) |
| | SM activity | — | `DCGM_FI_PROF_SM_ACTIVE` | Fraction of SMs busy. The better measure of real usage |
| | Tensor Core activity | — | `DCGM_FI_PROF_PIPE_TENSOR_ACTIVE` | Are you actually using Tensor Cores (mixed precision)? |
| | Memory bandwidth utilisation | `utilization.memory` | `DCGM_FI_PROF_DRAM_ACTIVE` | Memory-bound workloads |
| **Memory** | Framebuffer used / free | `memory.used`, `memory.total` | `DCGM_FI_DEV_FB_USED` / `FREE` | Out-of-memory risk, right-sizing, MIG profile choice |
| **Thermal** | GPU temperature | `temperature.gpu` | `DCGM_FI_DEV_GPU_TEMP` | Throttling and reliability |
| | Memory (HBM) temperature | `temperature.memory` | `DCGM_FI_DEV_MEMORY_TEMP` | HBM throttles separately |
| **Power** | Power draw vs limit | `power.draw`, `power.limit` | `DCGM_FI_DEV_POWER_USAGE` | Power capping, efficiency, facility budget |
| | Energy consumed | — | `DCGM_FI_DEV_TOTAL_ENERGY_CONSUMPTION` | Energy per job, chargeback |
| **Clocks** | SM and memory clocks | `clocks.sm`, `clocks.mem` | `DCGM_FI_DEV_SM_CLOCK` | Below expected means throttling |
| | **Throttle / clock-event reasons** | `clocks_event_reasons.*` | `DCGM_FI_DEV_CLOCK_THROTTLE_REASONS` | *Why* clocks dropped: power cap, thermal, hardware slowdown |
| **Reliability** | **ECC errors**: single-bit (corrected) / double-bit (uncorrected) | `ecc.errors.*` | `DCGM_FI_DEV_ECC_SBE_*` / `DBE_*` | Rising SBEs warn of trouble. **DBE = immediate action** |
| | Row remapping / retired pages | `remapped_rows.*` | `DCGM_FI_DEV_ROW_REMAP_*` | Memory repair status. A pending remap needs a GPU reset |
| | **XID errors** | (kernel log) | `DCGM_FI_DEV_XID_ERRORS` | Driver-reported faults (see table) |
| **Interconnect** | NVLink bandwidth / errors | `nvidia-smi nvlink -s/-e` | `DCGM_FI_PROF_NVLINK_TX/RX_BYTES`, NVLink CRC errors | Degraded links slow collectives |
| | PCIe throughput / replays | — | `DCGM_FI_PROF_PCIE_TX/RX_BYTES`, `PCIE_REPLAY_COUNTER` | Host transfer bottlenecks, bad risers or links |
| **Processes** | Per-process GPU memory | `--query-compute-apps` | job stats (`dcgmi stats`) | Who is using what |
| **Air-cooled only** | Fan speed | `fan.speed` | `DCGM_FI_DEV_FAN_SPEED` | Rising fan speed means thermal stress |

### ⚠️ The "100% utilisation" illusion
`utilization.gpu` means "a kernel was running at some point during the sample period". It says nothing about **how much of the GPU** that kernel used. A tiny kernel occupying 2 of 132 SMs still reports **100%**.
**Use SM activity, SM occupancy and Tensor Core activity** (DCGM profiling metrics) to judge real efficiency. You'll reproduce this in Lab 04.

## Common XID errors (recognise the pattern)

| XID | Meaning (simplified) | Typical action |
|---|---|---|
| 13 | Graphics engine exception (often an application bug) | Check the application |
| 31 | GPU memory page fault (often an application bug) | Check the application |
| 43 | GPU stopped processing (application error) | Restart the application |
| 48 | **Double-bit ECC error** | Drain the node; GPU reset or replacement |
| 63 / 64 | ECC page retirement / row-remapping event or failure | Monitor; reset to apply; replace if it fails |
| 74 | **NVLink error** | Check NVLink and the baseboard; may need service |
| 79 | **GPU has fallen off the bus** | Hardware or PCIe problem: drain, power-cycle, RMA |
| 92 | High single-bit ECC rate | Monitor and plan replacement |
| 94 / 95 | Contained / uncontained ECC error | 94: the app is affected and you reset the GPU. 95: drain the node |

Find XIDs with `sudo dmesg -T | grep -i xid` or through DCGM. Exact semantics and actions are in NVIDIA's XID documentation.

## Throttle reasons (clock-event reasons)
| Reason | Meaning | Look at |
|---|---|---|
| **SW power cap** | Drawing at the power limit; clocks reduced to stay under it | Expected at full load. Check whether the power limit was lowered on purpose |
| **HW slowdown** | Hardware protection (power brake, over-temperature) | PSU, power delivery, facility issues |
| **SW / HW thermal slowdown** | Too hot | Cooling: inlet temperature, airflow, CDU flow, cold plate contact |
| **Sync boost** | Clocks synchronised across GPUs | Usually benign |
| **Idle** | No work | Normal |

## Criteria: what does "healthy" look like?
- **Training job:** high SM activity (> 60–80%), Tensor Core activity present, power near the limit, no throttling except SW power cap, stable temperatures, no XIDs or DBEs.
- **Inference service:** utilisation follows traffic; latency SLOs met; memory sized for model + KV cache.
- **Fleet:** ECC counts flat, no XID 48/79/94/95, temperatures within spec, all NVLinks up, health checks passing (`dcgmi health -c`), diagnostics pass (`dcgmi diag`).

## Diagnosing low utilisation (Run:ai "6 reasons" style)
| Cause | Fix |
|---|---|
| Data loading / CPU bottleneck | More workers, DALI, faster storage, caching |
| Small batch or small model (GPU too big) | Bigger batch, MIG or fractional GPU, a smaller GPU type |
| Communication overhead (multi-GPU) | Faster interconnect, overlap compute and communication, better parallelism plan |
| Idle allocations (notebooks holding GPUs) | Idle timeouts, Run:ai reclaim, quotas |
| Poor scheduling / fragmentation | Bin packing, backfill, topology-aware scheduling |
| Not using Tensor Cores (FP32 only) | Mixed precision (BF16/FP8), TF32 |

## DCGM essentials
```bash
dcgmi discovery -l            # list GPUs
dcgmi health -s a             # enable all health watches
dcgmi health -c               # check health
dcgmi diag -r 1               # quick diagnostic (seconds)
dcgmi diag -r 2               # medium (~minutes)
dcgmi diag -r 3               # long (~tens of minutes), used for burn-in
dcgmi dmon -e 203,252,150,155,1002,1004   # live metrics by field ID
```
Field IDs used above: 203 GPU util, 252 FB used, 150 temperature, 155 power, 1002 SM active, 1004 tensor active. Run `dcgmi dmon -l` to list the IDs on your version.

## 🎯 Traps
- "GPU utilisation at 100% means the GPU is fully used": no. Check **SM activity** and **Tensor Core activity**.
- Single-bit ECC errors are **corrected** (watch the trend). Double-bit errors are **uncorrected** (act now).
- **Thermal** throttling points to cooling. **Power** throttling points to the power limit or capping.
- XID 79 is hardware or bus related. XID 13/31/43 are often application errors.

## Check yourself
1. A GPU shows 100% utilisation, but training is slow and SM activity is 15%. What's happening?
2. Which DCGM command runs a quick health diagnostic?
3. What does XID 79 indicate?
4. Clocks are low and the throttle reason is "HW thermal slowdown" on every GPU in one rack. Where do you look?
5. Single-bit vs double-bit ECC errors: which requires immediate action?

<details><summary>Answers</summary>

1. Kernels are running, but each uses few SMs (small kernels, small batch, or launch overhead), so the GPU is underused despite "100%". Increase the batch size, fuse kernels, or use a smaller or partitioned GPU.
2. `dcgmi diag -r 1`.
3. The **GPU has fallen off the bus**, a hardware, PCIe or power problem. Drain the node, investigate, possibly RMA.
4. Facility or rack cooling: inlet temperature, airflow and containment, CDU flow and temperature, a liquid cooling fault. Escalate to facilities.
5. **Double-bit (uncorrected)**. Single-bit errors are corrected, so track their trend.
</details>

## References
- DCGM: https://developer.nvidia.com/dcgm
- DCGM field identifiers: https://docs.nvidia.com/datacenter/dcgm/latest/dcgm-api/dcgm-api-field-ids.html
- XID errors: https://docs.nvidia.com/deploy/xid-errors/
- NVIDIA blog, *Maximizing GPU utilization with Run:ai*: https://developer.nvidia.com/blog/maximizing-gpu-utilization-with-nvidia-runai-and-nvidia-nim/
