# D3-02 · Cluster Orchestration & Job Scheduling Essentials

> **Exam:** NCA-AIIO · Domain 3 · Objective **3.2**
> **Deep dive first:** [F10 Linux, containers & orchestration](../../00-fundamentals/10-linux-containers-orchestration.md)
> **Labs:** 🧪 [Lab 05 – Kubernetes + GPU Operator](../../labs/lab-05-kubernetes-gpu-operator.md) · 🧪 [Lab 06 – Slurm](../../labs/lab-06-slurm-scheduling.md)

## What the exam wants
Describe **orchestration** (deploying and managing containerised workloads across nodes) and **job scheduling** (deciding which job gets which GPUs, when). Compare Kubernetes, Slurm and Run:ai, and know the scheduling concepts: queues, priorities, fair-share, preemption, gang scheduling, backfill, quotas.

---

## Why scheduling matters for AI
GPUs are expensive. Idle GPUs waste money, and a poorly scheduled cluster also makes users wait. A scheduler must:
- **Allocate** scarce GPUs fairly across teams and projects.
- **Pack** jobs efficiently: avoid fragmentation, use backfill.
- **Start distributed jobs atomically** (gang scheduling).
- **Respect topology**: keep a job's GPUs close in NVLink or the network.
- **Prioritise** urgent work (preemption) while keeping long jobs safe (checkpoints).
- **Recover** from failures: requeue and drain bad nodes.

## Core concepts

| Concept | Meaning |
|---|---|
| **Job / workload** | A unit of work: a training run, a batch inference, a notebook, or an inference service |
| **Queue / partition** | A set of resources with policies |
| **Priority** | The order in which pending jobs are considered |
| **Fair-share** | Priority adjusts according to each team's recent usage compared with its entitlement |
| **Quota / guaranteed share** | The resources a team is entitled to (e.g. 64 GPUs) |
| **Over-quota / borrowing** | Using idle GPUs beyond your quota, which can be reclaimed |
| **Preemption** | Stopping or requeueing a lower-priority job to start a higher-priority one |
| **Gang scheduling** | All parts of a distributed job start together or not at all |
| **Backfill** | Running small, short jobs in gaps without delaying the reserved start of bigger jobs |
| **Bin packing vs spreading** | Consolidate onto few nodes (less fragmentation) or spread out (resilience) |
| **Topology-aware placement** | Choose GPUs and nodes with the best interconnect between them |
| **Fractional GPU** | Several small jobs share one GPU (MIG, time-slicing, Run:ai fractions) |

## Kubernetes vs Slurm vs Run:ai

| | **Kubernetes** | **Slurm** | **Run:ai (NVIDIA)** |
|---|---|---|---|
| Origin | Cloud-native container orchestration | HPC workload manager | AI-specific scheduler and platform on top of K8s |
| Best at | **Services** (inference APIs), microservices, autoscaling, MLOps pipelines | **Batch training**, multi-node MPI/NCCL jobs, HPC | **Sharing GPU pools among AI teams**: quotas, fair-share, fractional GPUs, priorities |
| Unit | Pod (container) | Job / step (process; containers via Pyxis/Enroot or Apptainer) | Workload (training, inference, interactive) |
| GPU access | Device plugin (`nvidia.com/gpu`) via **GPU Operator** | **GRES** (`--gres=gpu:8`) | K8s + GPU Operator, with its own scheduler (**KAI**) |
| Gang scheduling | Not by default (needs Kueue, Volcano, KAI) | ✅ Native | ✅ |
| Fair-share / quotas | Basic ResourceQuotas | ✅ Mature | ✅ AI-focused, with over-quota borrowing |
| Autoscaling | ✅ HPA, cluster autoscaler | Limited | ✅ |
| User experience | YAML, kubectl, Helm | `sbatch`, `srun`, familiar to researchers | GUI, CLI, notebooks |

**Hybrid options:**
- **Slurm on Kubernetes** (Nebius **Soperator**, SchedMD **Slinky**): researchers keep the Slurm interface while ops get K8s.
- **BCM** can deploy both Slurm and Kubernetes on the same cluster.

### Containers in scheduling
- On K8s, everything runs as containers. Pull NGC images from `nvcr.io`.
- On Slurm, use **Enroot + Pyxis** (`srun --container-image=nvcr.io/nvidia/pytorch:...`) or Apptainer. These are rootless and HPC-friendly.

## MLOps and orchestration
- **Pipelines:** Kubeflow Pipelines and Airflow chain data prep → train → evaluate → deploy.
- **Experiment tracking and registry:** MLflow, Weights & Biases.
- **Serving on K8s:** NIM Operator, KServe, Triton/Dynamo with autoscaling.
- **Course Unit 14** groups *orchestration, MLOps and job scheduling* together. Expect questions that link them.

## Scenario drill
| Scenario | Best fit |
|---|---|
| Researchers submit 256-GPU training jobs and need fair queues | **Slurm** (or Run:ai on K8s) |
| Deploy an inference API that scales with traffic | **Kubernetes** (Deployment + HPA), NIM |
| Many data scientists share 32 GPUs; most notebooks need a fraction of a GPU | **Run:ai** fractional GPUs, or MIG/time-slicing on K8s |
| A distributed job hangs because half its pods are pending | Missing **gang scheduling**: use Kueue, Volcano or KAI/Run:ai |
| Short debug jobs should run while a large job waits for nodes | **Backfill** |
| An urgent production job needs GPUs now | **Preemption** of lower-priority, checkpointed jobs |

## 🎯 Traps
- Kubernetes doesn't natively share one GPU among pods. You need **MIG, time-slicing or MPS**, configured through the GPU Operator.
- The **GPU Operator** installs the GPU software stack on nodes. It isn't a scheduler.
- Slurm is not "obsolete". It still dominates large-scale training.
- **Run:ai** is NVIDIA's AI workload orchestration (acquired 2024). Its scheduler is open-sourced as KAI Scheduler.

## Check yourself
1. Which scheduling feature ensures that all workers of a distributed training job start at the same time?
   A) Backfill  B) Gang scheduling  C) Autoscaling  D) Bin packing
2. Which Slurm option requests GPUs?
3. A company runs inference microservices needing rolling updates and autoscaling. Which orchestrator?
4. What does fair-share scheduling do?
5. What K8s resource name does a pod request to get a GPU?

<details><summary>Answers</summary>

1. **B**.
2. `--gres=gpu:<n>` (or `--gpus=<n>` in newer Slurm).
3. **Kubernetes**.
4. It adjusts job priority based on each user's or group's recent usage relative to their allocated share, so heavy users yield to light users over time.
5. `nvidia.com/gpu` (in `resources.limits`).
</details>
