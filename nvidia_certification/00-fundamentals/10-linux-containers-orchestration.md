# 10 · Linux, Containers & Orchestration

> **Used by:** NCA-AIIO 1.7, 3.2, 3.4 · NCP-AIO and NCP-AII (heavily)
> **Labs:** 🧪 [Lab 02 – Containers](../labs/lab-02-software-stack-containers.md) · 🧪 [Lab 05 – Kubernetes + GPU Operator](../labs/lab-05-kubernetes-gpu-operator.md) · 🧪 [Lab 06 – Slurm](../labs/lab-06-slurm-scheduling.md)

## Learning objectives
- Use the Linux commands a GPU operator relies on every day.
- Explain containers vs virtual machines, and why AI runs in containers.
- Explain Kubernetes core objects and how a pod gets a GPU.
- Explain Slurm's architecture and core commands.
- Choose between Kubernetes, Slurm, Run:ai and Slurm-on-Kubernetes for a workload.

---

## 1. Linux essentials for GPU operations

| Task | Command(s) |
|---|---|
| GPU status | `nvidia-smi`, `nvidia-smi -q`, `nvidia-smi topo -m`, `nvidia-smi dmon` |
| Is the driver loaded? | `lsmod \| grep nvidia`, `cat /proc/driver/nvidia/version` |
| PCI devices | `lspci \| grep -i nvidia`, `lspci -vvv -s <bus_id>` (link speed and width) |
| Kernel messages (XID errors!) | `sudo dmesg -T \| grep -i -E "nvrm\|xid"`, `journalctl -k` |
| CPU / memory / NUMA | `lscpu`, `free -h`, `numactl -H` |
| Disk / filesystem | `df -h`, `lsblk`, `mount`, `iostat -x 1` |
| Network | `ip a`, `ip route`, `ethtool <if>`, `ibstat`, `ibv_devinfo`, `rdma link` |
| Processes | `top`, `htop`, `ps aux`, `nvidia-smi --query-compute-apps=pid,used_memory --format=csv` |
| Services | `systemctl status nvidia-fabricmanager`, `systemctl status nvidia-dcgm` |
| Packages | `apt list --installed \| grep nvidia`, `dpkg -l \| grep -i cuda` |

**NUMA and affinity:** in a 2-socket server, each GPU and NIC is attached to one CPU socket. Pinning a process to the **nearest CPU and memory** (`numactl`, or Slurm's `--gpu-bind` / `--cpu-bind`) avoids slow cross-socket traffic. `nvidia-smi topo -m` shows each GPU's CPU affinity.

---

## 2. Containers vs virtual machines

```mermaid
flowchart TB
  subgraph VM["Virtual machines"]
    HW1[Hardware] --> HV[Hypervisor]
    HV --> G1[Guest OS + libs + App A]
    HV --> G2[Guest OS + libs + App B]
  end
  subgraph CT["Containers"]
    HW2[Hardware] --> OS[Host OS kernel + NVIDIA driver]
    OS --> RT[Container runtime + NVIDIA Container Toolkit]
    RT --> C1[libs + App A]
    RT --> C2[libs + App B]
  end
```

| | Virtual machine | Container |
|---|---|---|
| Isolation | Strong: a separate kernel per VM | Process-level: shared kernel (namespaces + cgroups) |
| Size and startup | GBs, minutes | MBs to GBs, seconds |
| GPU access | Passthrough, vGPU or MIG-backed vGPU (→ [AIIO virtualization](../nca-aiio/03-ai-operations/04-virtualization.md)) | NVIDIA Container Toolkit exposes devices |
| Best for | Multi-tenant isolation, different operating systems, legacy apps | **Reproducible AI environments**, microservices, CI/CD |

**Why AI runs in containers:** they package a known-good set of CUDA, cuDNN, NCCL, framework and Python versions (e.g. NGC images). The result is portable and reproducible from laptop to cluster, and avoids "dependency hell". You can also run containers *inside* VMs, combining both.

Container basics:
- An **image** is a template made of read-only layers. A **container** is a running instance of an image.
- A **registry** stores images (`nvcr.io`, Docker Hub, ECR).
- A **Dockerfile** is the recipe for building an image.
- Runtimes include Docker, **containerd** and CRI-O. HPC sites often use **Apptainer/Singularity** or **Enroot + Pyxis** (rootless, Slurm-friendly).

---

## 3. Kubernetes (K8s) in one page

```mermaid
flowchart TB
  subgraph CP["Control plane"]
    API[kube-apiserver] --- ETCD[(etcd)]
    API --- SCH[kube-scheduler]
    API --- CM[controller-manager]
  end
  subgraph N1["GPU worker node"]
    KL[kubelet] --- CRT[containerd + NVIDIA runtime]
    DP[NVIDIA device plugin<br/>advertises nvidia.com/gpu] --- KL
    P1[Pod: training container<br/>limits: nvidia.com/gpu: 1]
  end
  API --> KL
```

| Object | Purpose |
|---|---|
| **Pod** | The smallest deployable unit: one or more containers |
| **Deployment / ReplicaSet** | Keeps N identical pods running, e.g. inference replicas |
| **Job / CronJob** | Runs to completion, e.g. batch training or preprocessing |
| **Service / Ingress** | Stable networking and load balancing to pods |
| **Namespace** | Logical isolation for teams or projects |
| **ResourceQuota / LimitRange** | Caps CPU, memory and GPU per namespace |
| **Node selector / affinity, taints & tolerations** | Steer pods to or away from specific nodes (e.g. only GPU pods on GPU nodes) |
| **DaemonSet** | Runs one pod per node, e.g. the device plugin or DCGM exporter |
| **Operator / CRD** | Custom controllers that automate complex software, e.g. the **GPU Operator** |
| **HPA** (Horizontal Pod Autoscaler) | Scales replicas on metrics, e.g. inference queue depth |

**How a pod gets a GPU:**
1. The **NVIDIA device plugin** (deployed by the GPU Operator) advertises `nvidia.com/gpu: 8` on each node.
2. The pod requests `resources.limits: nvidia.com/gpu: 1`.
3. The scheduler places it on a node with a free GPU. The kubelet and the NVIDIA container runtime mount that GPU into the container.
4. GPUs are **not overcommitted by default**: one GPU equals one pod. Sharing needs **time-slicing**, **MIG** or **MPS**.

**GPU Operator components:** NVIDIA driver (containerised, optional), Container Toolkit, device plugin, **GPU Feature Discovery** (labels nodes with GPU model, memory and MIG capability), **DCGM exporter**, **MIG Manager**, Node Feature Discovery, validator.

**Kubernetes gaps for AI training (and their fixes):**
- **Gang scheduling.** All pods of a distributed job must start together or none should. The default scheduler doesn't do this. Fixes: **Kueue**, **Volcano**, **KAI Scheduler / Run:ai**.
- Fair-share queues and quotas across teams: the same tools.
- **Topology awareness.** Place a job's pods on nodes close together in the network.

---

## 4. Slurm in one page

```mermaid
flowchart LR
  U[User on login node] -->|sbatch / srun| CTL[slurmctld<br/>controller: queue + scheduler]
  CTL --> D1[slurmd on node 1]
  CTL --> D2[slurmd on node 2]
  CTL --- DBD[slurmdbd<br/>accounting DB]
```

| Component / concept | Meaning |
|---|---|
| **slurmctld** | Central controller: queue, scheduling, node state |
| **slurmd** | Agent on every compute node |
| **slurmdbd** | Accounting database daemon: usage, fair-share history |
| **Partition** | A queue made of a set of nodes (e.g. `gpu`, `debug`) |
| **GRES** | Generic resources, e.g. `--gres=gpu:8` |
| **Job / job step / task** | An allocation; an `srun` inside it; a process |
| **Fair-share, priority, QoS** | Who runs first |
| **Backfill** | Small jobs run in gaps while big jobs wait, as long as they don't delay them |
| **Preemption** | Higher-priority jobs can suspend or requeue lower ones |

| Command | Purpose |
|---|---|
| `sinfo` | Partitions and node states (idle, alloc, mix, drain, down) |
| `squeue` | The job queue. `squeue -u $USER` shows your jobs |
| `sbatch job.sh` | Submit a batch script |
| `srun --gres=gpu:1 nvidia-smi` | Run interactively or as a job step |
| `salloc` | Get an interactive allocation |
| `scancel <jobid>` | Cancel a job |
| `scontrol show job/node <id>` | Details. Also used to drain or resume nodes |
| `sacct` | Accounting for finished jobs |

```bash
#!/bin/bash
#SBATCH --job-name=train
#SBATCH --partition=gpu
#SBATCH --nodes=4
#SBATCH --ntasks-per-node=8
#SBATCH --gres=gpu:8
#SBATCH --time=24:00:00
srun python train.py      # 32 processes, one per GPU
```

Slurm natively provides **gang scheduling, topology awareness, fair-share and backfill**, which is why it dominates large-scale **training** and HPC.

---

## 5. Choosing an orchestrator

| Need | Best fit | Why |
|---|---|---|
| Large multi-node **training**, HPC-style batch work | **Slurm** | Gang scheduling, topology awareness, mature fair-share, the researcher-friendly `sbatch` workflow |
| **Inference services**, microservices, autoscaling, MLOps pipelines | **Kubernetes** | Declarative services, rollouts, autoscaling, cloud-native ecosystem |
| Shared GPU pool for many AI teams on K8s, with quotas, fractional GPUs and priorities | **Run:ai** (NVIDIA) / **KAI Scheduler**, Kueue | Adds AI-aware scheduling to K8s |
| Slurm experience with K8s operations | **Slurm on K8s**: Nebius **Soperator**, SchedMD **Slinky** | The best of both |
| Whole-cluster provisioning and management | **Base Command Manager** / **Mission Control** | Bare-metal provisioning, then deploys Slurm and/or K8s |

**MLOps tools on top:** Kubeflow (pipelines on K8s), MLflow (experiment tracking and model registry), Airflow (workflows), plus NVIDIA NeMo microservices and NIM for serving.

## Check yourself
1. Why does the default Kubernetes scheduler struggle with distributed training?
2. How does a container get access to the host GPU driver?
3. Which Slurm daemon runs on every compute node?
4. Your team runs inference APIs that must autoscale with traffic. Slurm or Kubernetes?

<details><summary>Answers</summary>

1. It schedules pods one at a time. Without **gang scheduling**, some pods start and hold GPUs while the rest wait, which can deadlock or waste resources. It also lacks AI fair-share queues and topology awareness.
2. The **NVIDIA Container Toolkit** (via the runtime hook) mounts the host's driver libraries and `/dev/nvidia*` into the container.
3. **slurmd**.
4. **Kubernetes**: Deployments + Services + autoscalers.
</details>

## References
- Kubernetes documentation: https://kubernetes.io/docs/home/
- Slurm overview: https://slurm.schedmd.com/overview.html
- Docker, *What is a container?*: https://www.docker.com/resources/what-container/
- GPU Operator: https://docs.nvidia.com/datacenter/cloud-native/gpu-operator/latest/
- KAI Scheduler: https://github.com/NVIDIA/KAI-Scheduler
