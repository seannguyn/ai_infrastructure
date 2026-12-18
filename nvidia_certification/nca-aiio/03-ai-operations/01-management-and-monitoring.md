# D3-01 · AI Data Center Management & Monitoring Essentials

> **Exam:** NCA-AIIO · Domain 3 (22%) · Objective **3.1**
> **Deep dive first:** [F11 Operations & monitoring](../../00-fundamentals/11-operations-and-monitoring.md) · [F04 §7 infrastructure software](../../00-fundamentals/04-nvidia-software-stack.md#7-infrastructure-and-operations-software-aiio-domain-3)
> **Lab:** 🧪 [Lab 04 – DCGM + Prometheus + Grafana](../../labs/lab-04-gpu-monitoring-dcgm.md)

## What the exam wants
Describe how an AI data center is **managed** (provisioning, OOB, configuration, firmware, lifecycle) and **monitored** (what is collected, with which tools, and how alerts work). You should also know the collaboration model: an associate "contributes to the operations of an AI data center **in collaboration with a professional administrator**."

---

## 1. The management layers

```mermaid
flowchart TB
  subgraph L4["Workload management"]
    SCH[Slurm / Kubernetes / Run:ai]
  end
  subgraph L3["Cluster management"]
    BCM[Base Command Manager<br/>provisioning, images, users, monitoring]
    MC[Mission Control<br/>AI factory ops, autonomous recovery]
  end
  subgraph L2["Node management"]
    OS[OS + drivers + DCGM + agents<br/>in-band via SSH/Ansible]
  end
  subgraph L1["Hardware management (out-of-band)"]
    BMC[BMC via IPMI / Redfish<br/>power, sensors, console, firmware]
  end
  subgraph L0["Facility"]
    BMS[BMS / EPMS / DCIM<br/>power, cooling, leak]
  end
  L4 --> L3 --> L2 --> L1
  L0 -. integrates .-> L3
```

| Layer | Tasks | Tools |
|---|---|---|
| Hardware (OOB) | Power control, sensors, event logs, remote console, BIOS/BMC firmware | **BMC**, **IPMI**, **Redfish**, OOB network |
| Node | OS install, drivers, CUDA, container runtime, configuration | PXE + images, **BCM**, Ansible, DGX OS |
| Cluster | Provisioning at scale, node groups, user accounts, health | **Base Command Manager**, **Mission Control** |
| Workload | Job queues, quotas, scheduling | Slurm, Kubernetes + GPU Operator, Run:ai |
| Facility | Power and cooling status, alarms | BMS, EPMS, DCIM (integrated with Mission Control) |

### Out-of-band management
- The **BMC** is an independent controller on every server, reachable over the **OOB network** even when the OS is down.
- Use it to **power-cycle hung nodes**, read **sensors** (temperatures, fans, PSUs), check the **System Event Log**, use the **remote console (KVM / serial-over-LAN)**, and update **firmware**.
- Protocols: **IPMI** (legacy) and **Redfish** (modern REST/JSON).
- Best practice: isolate the OOB network, change default credentials, restrict access.

### Lifecycle tasks
- **Provisioning:** bare metal to a running node, image-based and repeatable.
- **Configuration consistency:** identical drivers, firmware and libraries across nodes. Drift causes hard-to-debug failures.
- **Firmware and driver updates:** staged rollouts, with jobs drained first.
- **Health checks and burn-in:** `dcgmi diag`, NCCL tests before production and after repairs.
- **Node lifecycle:** cordon or drain → repair or RMA → validate → return to service.
- **Capacity and utilisation reporting**, chargeback, and planning.

---

## 2. What to monitor

| Domain | Key signals |
|---|---|
| **GPU** | Utilisation, SM activity, memory used, temperature, power, clocks and throttle reasons, ECC errors, XID errors, NVLink/PCIe errors (→ [D3-03](03-gpu-monitoring.md)) |
| **Node** | CPU, RAM, disk, file system fill, OS logs, service health (Fabric Manager, DCGM), PSU and fan status from the BMC |
| **Network** | Link up/down, link flaps, errors (symbol/CRC), congestion, bandwidth, optics temperature and power |
| **Storage** | Throughput, IOPS, latency, capacity, metadata operations |
| **Jobs and scheduler** | Queue depth, wait time, job failures, GPU hours per user or project, utilisation per job |
| **Inference services** | Latency (TTFT, p99), throughput, error rate, request queue |
| **Facility** | Power per rack/PDU, inlet temperatures, CDU flow, temperature and pressure, leak alarms, UPS state |

## 3. Monitoring tools (who does what)

| Tool | Role |
|---|---|
| **nvidia-smi** | Instant per-node GPU status and control |
| **DCGM** | Fleet GPU **health, diagnostics, policies, telemetry, job statistics** |
| **dcgm-exporter** | Exposes DCGM metrics in **Prometheus** format (and ships with the GPU Operator) |
| **Prometheus** | Time-series database that scrapes metrics. **Alertmanager** routes alerts |
| **Grafana** | Dashboards (the official NVIDIA DCGM dashboard is available) |
| **ELK / Loki** | Log aggregation (`dmesg` XIDs, Slurm logs) |
| **BCM monitoring** | Cluster-wide health checks and metrics |
| **Mission Control** | AI-factory-wide observability: IT and facility telemetry, automated job recovery |
| **UFM / NetQ** | InfiniBand fabric management / Ethernet fabric (Cumulus) visibility |
| **DCIM / BMS** | Facility-level monitoring |

```mermaid
flowchart LR
  G[GPUs] --> D[DCGM host engine] --> E[dcgm-exporter :9400] --> P[(Prometheus)] --> GF[Grafana dashboards]
  P --> AM[Alertmanager] --> OC[On-call: pager, Slack, ticket]
  N[node-exporter] --> P
  B[BMC / Redfish] --> P
  F[BMS / PDUs / CDUs via SNMP, Modbus, BACnet] --> DCIM[DCIM / Mission Control]
```

## 4. Alerting essentials
- Alert on **symptoms that need action**: GPU XID 79 (fell off the bus), double-bit ECC, sustained thermal throttling, node down, job failure spikes, leak alarm.
- Set **thresholds** from vendor limits and **baselines** from normal behaviour, and watch **trends** (e.g. rising correctable ECC count → schedule a replacement).
- **Avoid alert fatigue:** deduplicate, set severity levels, and attach a runbook to every alert.
- **Automate responses** where safe: drain a node on GPU health failure (DCGM health + scheduler), requeue jobs, page a human for facility alarms.

## 5. The associate's role
You are expected to **contribute alongside a professional administrator**: read dashboards, recognise abnormal conditions, run basic diagnostics (nvidia-smi, `dcgmi diag -r 1`), gather information, and escalate. The administrator handles architectural decisions, deep troubleshooting and changes.

## 🎯 Traps
- OOB management uses **its own network**, not the compute fabric.
- **DCGM** is the NVIDIA tool for **data center GPU health and telemetry at scale**. nvidia-smi is per node.
- **Base Command Manager** provisions and manages the cluster. It isn't a job scheduler itself, but it deploys and integrates Slurm and K8s.
- IPMI and Redfish are management **protocols**, not monitoring dashboards.

## Check yourself
1. A GPU server is unresponsive over SSH. What lets you power-cycle it remotely?
   A) InfiniBand  B) The BMC over the out-of-band network  C) NCCL  D) Kubernetes
2. Which NVIDIA tool provides fleet-wide GPU diagnostics and health monitoring?
3. Which component exposes GPU metrics to Prometheus?
4. Name two NVIDIA cluster management products and what each does.
5. Why is configuration drift dangerous in GPU clusters?

<details><summary>Answers</summary>

1. **B**.
2. **DCGM** (Data Center GPU Manager).
3. **dcgm-exporter**.
4. **Base Command Manager**: cluster provisioning and management. **Mission Control**: full-stack AI factory operations (BCM + Run:ai + telemetry + autonomous recovery + facility integration). Also acceptable: Run:ai (K8s GPU scheduling) or Fleet Command (edge).
5. Mismatched drivers, firmware or libraries cause intermittent job failures, NCCL hangs and performance differences that are very hard to diagnose across thousands of nodes.
</details>
