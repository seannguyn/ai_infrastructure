# Lab 06: Slurm: GPU Scheduling the HPC Way

> **Exam link:** NCA-AIIO 3.2 (orchestration and scheduling) · **Notes:** [AIIO 3.2](../nca-aiio/03-ai-operations/02-orchestration-and-scheduling.md), [Fundamentals 10](../00-fundamentals/10-linux-containers-orchestration.md)
> **Where:** AWS `g6.xlarge` (one node acts as controller + compute) · **Time:** ~1 h · **Cost:** ~$1

## Goal
Most large training clusters (including NVIDIA's own DGX SuperPOD reference designs) run **Slurm**. In this lab you:
1. Build a one-node Slurm cluster with GPU **GRES**.
2. Submit interactive and batch jobs.
3. Watch **queueing** when GPUs run out.
4. Understand how this differs from Kubernetes.

```mermaid
flowchart LR
  U["User: srun / sbatch"] --> C["slurmctld (controller): queue, priorities, backfill"]
  C --> D1["slurmd on node 1: GRES gpu:8"]
  C --> D2["slurmd on node N"]
  C -.-> DB["slurmdbd + DB: accounting, fair-share (pro level)"]
  M["munge: shared-key auth"] --- C & D1 & D2
```

## 1. Launch and install
```bash
INSTANCE_TYPE=g6.xlarge MAX_HOURS=2 ./gpu-up.sh                  # labs/00-setup/aws
```
On the VM:
```bash
sudo bash ~/scripts/slurm/setup-slurm-single-node.sh
cat /etc/slurm/slurm.conf; cat /etc/slurm/gres.conf     # read what was generated
```
Key lines to understand:

| Line | Meaning |
|---|---|
| `SelectType=select/cons_tres` | Allocate individual **cores, memory and GPUs** ("trackable resources"), so several jobs can share a node |
| `SchedulerType=sched/backfill` | Small jobs can start early if they won't delay the highest-priority job's reserved start time |
| `GresTypes=gpu` + `Gres=gpu:1` on the node line | The node has 1 GPU generic resource |
| `gres.conf: Name=gpu File=/dev/nvidia0` | Which device file is that GPU. Slurm sets `CUDA_VISIBLE_DEVICES` from it |
| `PartitionName=gpu ... MaxTime=02:00:00` | A partition = a queue with limits |

## 2. Look at the cluster
```bash
sinfo                                # partitions and node states (idle / mix / alloc / drain / down)
scontrol show node $(hostname -s) | grep -E "Gres|CfgTRES|AllocTRES|State"
scontrol show partition gpu
```

## 3. Interactive jobs
```bash
srun --gres=gpu:1 nvidia-smi -L
srun --gres=gpu:1 bash -c 'echo CUDA_VISIBLE_DEVICES=$CUDA_VISIBLE_DEVICES'
srun nvidia-smi -L                   # no --gres: Slurm still runs it, but Slurm hasn't *allocated* the GPU.
                                     # In production, cgroup device constraints (ConstrainDevices=yes) hide it.
srun --gres=gpu:2 hostname           # asks for more GPUs than exist: rejected immediately
```

## 4. Batch jobs and queueing
```bash
cd ~ && cp ~/scripts/slurm/gpu-job.sbatch .
sbatch gpu-job.sbatch
sbatch gpu-job.sbatch                # a second job wants the only GPU
squeue                               # job 1 R (running), job 2 PD (pending), reason: (Resources)
scontrol show job <jobid_2> | grep -E "JobState|Reason|StartTime"
sleep 65; squeue; ls *.out; cat gpu-demo-*.out
```

Try priorities and cancellation:
```bash
for i in 1 2 3; do HOLD_SECONDS=30 sbatch gpu-job.sbatch; done
squeue
scancel <one_pending_jobid>
scontrol hold <jobid>; scontrol release <jobid>
squeue -o "%.8i %.10P %.12j %.2t %.10M %.6D %R %b"    # %b = GRES requested
```

## 5. A real GPU job in a container
Slurm and containers combine through tools like **Pyxis + Enroot** (NVIDIA's Slurm plugin) or Apptainer. On this single node, simply wrap Docker:
```bash
srun --gres=gpu:1 bash -c 'docker run --rm --gpus "\"device=$CUDA_VISIBLE_DEVICES\"" -v ~/scripts:/s $NGC_PYTORCH python /s/matmul_bench.py --duration 20'
```
> [!NOTE]
> On a real cluster you'd write `srun --container-image=nvcr.io#nvidia/pytorch:25.01-py3 ...` (Pyxis). Users never touch Docker directly, because Docker's root daemon doesn't fit multi-user HPC security.

## 6. Break it and fix it (operator skills)
```bash
sudo scontrol update nodename=$(hostname -s) state=drain reason="maintenance: lab"
sinfo -R                                       # why nodes are drained
sbatch gpu-job.sbatch; squeue                  # pending: no node available
sudo scontrol update nodename=$(hostname -s) state=resume
squeue                                         # starts
```
> [!NOTE]
> **What this teaches:** **draining** a node lets running jobs finish but accepts no new ones. It's the standard first step before maintenance or swapping a failed GPU. Health-check scripts (e.g. running `dcgmi diag -r 1` via Slurm's `HealthCheckProgram`) drain bad nodes automatically.

## Slurm vs Kubernetes (exam lens)
| | Slurm | Kubernetes |
|---|---|---|
| Built for | Batch HPC/training jobs that start, run and finish | Long-running services (inference, APIs), plus batch via add-ons |
| Unit | Job / step on nodes | Pod (container) |
| GPU request | `--gres=gpu:N` / `--gpus=N` | `resources.limits: nvidia.com/gpu: N` |
| Multi-node gang scheduling | Native (all nodes start together) | Needs add-ons (Kueue, Volcano, Run:ai) |
| Topology-aware placement | Native (`topology.conf`, block/tree plugins) | Emerging (DRA, topology-aware schedulers) |
| NVIDIA tooling | Base Command Manager, Pyxis/Enroot, Soperator (Slurm on K8s) | GPU Operator, Network Operator, Run:ai, NIM Operator |

## Challenge questions
1. What does `select/cons_tres` allow that `select/linear` doesn't?
2. Job 2 shows `PD (Resources)`. What does that mean, and how is it different from `PD (Priority)`?
3. Why would you **drain** a node instead of setting it **down**?
4. A team wants to train a 64-GPU model across 8 nodes and also serve inference APIs. Which scheduler fits each, and why?
5. What is backfill scheduling, in one sentence?

<details><summary>Answers</summary>

1. Sharing a node between jobs by allocating individual cores, memory and GPUs. `linear` allocates whole nodes.
2. `Resources`: the job is next, but its resources aren't free yet. `Priority`: higher-priority jobs are ahead of it in the queue.
3. Drain lets running jobs finish gracefully and blocks new ones. Down kills/requeues running work immediately.
4. Slurm for the multi-node training job (native gang scheduling, topology awareness, MPI/NCCL launch). Kubernetes for inference services (autoscaling, rolling updates, service discovery). Many sites run both.
5. Lower-priority jobs that fit into idle gaps start early, as long as they don't delay the expected start time of higher-priority jobs.
</details>

## Teardown
```bash
exit
cd labs/00-setup/aws && ./gpu-down.sh && ./gpu-status.sh
```

## Lab notes
*Your `squeue` output showing a pending job and its reason, plus anything in `/var/log/slurm/*.log` that you had to fix.*
