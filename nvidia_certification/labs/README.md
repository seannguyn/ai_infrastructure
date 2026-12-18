# Labs

These labs turn the notes into muscle memory. Each one is short, costed, and ends with a **teardown** step.

> [!WARNING]
> **Cost safety rules: read before every lab**
> 1. **Always run the teardown** at the end, and check that nothing is left running (`gpu-status.sh`).
> 2. The AWS launcher sets an **auto-terminate timer** (default 3 h). The instance *terminates*, which deletes its disk, so copy out anything you want to keep.
> 3. Nebius has no in-guest auto-stop (shutting down from inside the VM is treated as a failure), so **set a phone timer** and run `nebius/gpu-down.sh`.
> 4. Set an **AWS Budget alert** (e.g. $50/month) before the first lab. See [00-setup/aws/README.md](00-setup/aws/README.md).
> 5. Prefer **Spot/preemptible** for labs that don't mind interruption.

> [!NOTE]
> These labs were written from the official AWS, Nebius and NVIDIA docs, **but they have not been run end to end yet**. Cloud images, driver versions and container tags change. Every lab has a "Verify" step and a "If it fails" section. When something differs, note it in the lab file, because that is part of the learning.

## Lab index

| Lab | Topic | Exam objectives | Where | Instance | Est. time | Est. cost* |
|---|---|---|---|---|---|---|
| [00](00-setup/) | Account setup, quotas, launch and teardown scripts | — | AWS + Nebius | — | 45 min | $0 |
| [01](lab-01-gpu-first-contact.md) | GPU first contact: nvidia-smi, topology, CPU vs GPU, precision, memory bandwidth | AIIO 1.8, 2.1 | AWS | g6.xlarge (or g4dn.xlarge†) | 1 h | ~$1 |
| [02](lab-02-software-stack-containers.md) | Driver vs CUDA, Container Toolkit, NGC containers | AIIO 1.1, 1.7 | AWS | g6.xlarge (or g4dn.xlarge†) | 1 h | ~$1 |
| [03](lab-03-training-vs-inference.md) | Train (FP32 vs AMP) → serve an LLM → latency vs throughput | AIIO 1.2, 1.7 | AWS | g6.xlarge (L4) or g5.xlarge | 1.5 h | ~$2 |
| [04](lab-04-gpu-monitoring-dcgm.md) | DCGM diag/health, dcgm-exporter + Prometheus + Grafana, the "100% util illusion" | AIIO 3.1, 3.3 | AWS | g6.xlarge (or g4dn.xlarge†) | 1.5 h | ~$2 |
| [05](lab-05-kubernetes-gpu-operator.md) | k3s + GPU Operator, GPU pods, time-slicing | AIIO 3.2, 3.4 | AWS (or Nebius mk8s) | g6.xlarge (or g4dn.xlarge†) | 1.5 h | ~$2 |
| [06](lab-06-slurm-scheduling.md) | Single-node Slurm with GPU GRES, queueing, backfill concepts | AIIO 3.2 | AWS | g6.xlarge (or g4dn.xlarge†) | 1 h | ~$1 |
| [07](lab-07-multi-gpu-nccl.md) | `topo -m`, NCCL all-reduce, NVLink vs PCIe, NCCL transports | AIIO 2.2, 2.7–2.9 | AWS (PCIe) + Nebius (NVLink) | g4dn.12xlarge; Nebius 8× H100 | 1–1.5 h | ~$5 + ~$25 |
| [08](lab-08-mig-and-virtualization.md) | MIG partitioning, isolation vs time-slicing | AIIO 3.4 | Nebius 1× H100 (or AWS p4d/p5) | gpu-h100-sxm 1gpu | 1 h | ~$5 |
| [09](lab-09-power-thermal-telemetry.md) | GPU power/thermal telemetry, power capping, perf-per-watt, GPU → facility scaling | AIIO 2.3 · APC D1–D3, D5 | AWS (+ optional Nebius) | g6.xlarge or Nebius H100 | 1 h | ~$1–5 |
| [10](lab-10-facility-tabletop-exercises.md) | One-line reading, heat path, alarm triage, commissioning go/no-go, incident report, MOP writing | **APC all domains**, AIIO 2.3/2.6 | Paper / markdown | none | 2–3 h | $0 |

†T4 (Turing) is cheaper, but NVIDIA's 26.xx NGC framework containers no longer list Turing as supported. On g4dn, use an NGC **25.xx** container tag.

\*Approximate on-demand prices checked Dec 2026 (AWS us-east-1; Nebius list prices: H100 ~$4.50 per GPU-hour on demand). Prices change, so check the pricing pages. Spot/preemptible is often 50–80% cheaper.

## Choosing a cloud for each lab
| Need | Use | Why |
|---|---|---|
| **Default** single GPU | **AWS g6.xlarge** (L4 24 GB, ~$0.8/h) | Ada Lovelace: BF16 + FP8, supported by current NGC containers |
| Cheapest single GPU | **AWS g4dn.xlarge** (T4 16 GB, ~$0.5/h) | Turing: no BF16/FP8/MIG; needs NGC 25.xx-or-older containers |
| Bigger single GPU | **AWS g6e.xlarge** (L40S 48 GB) | Larger inference models |
| Multi-GPU **without** NVLink (PCIe topology) | **AWS g4dn.12xlarge** (4× T4) or g5.12xlarge (4× A10G) | Shows what PCIe-only looks like |
| Multi-GPU **with** NVLink/NVSwitch | **Nebius 8× H100/H200** (`8gpu-128vcpu-1600gb`) | Real HGX topology (NV18). Run it short and planned |
| MIG | **Nebius 1× H100** (try), or AWS p4d/p5 | MIG needs A100/H100-class GPUs |
| InfiniBand multi-node (pro level) | Nebius GPU cluster (2× 8-GPU nodes) | Expensive. Save it for the NCP track |

## How each lab is structured
1. **Goal and exam link:** why you're doing this.
2. **Launch:** one command.
3. **Steps:** each with expected output and a *"What this teaches"* box.
4. **Challenge questions:** answer them in your own words.
5. **Teardown:** one command.
6. **Lab notes:** a space for you to record what surprised you.

## Shared scripts
| Script | Used in |
|---|---|
| [`00-setup/aws/gpu-up.sh`](00-setup/aws/gpu-up.sh), [`gpu-down.sh`](00-setup/aws/gpu-down.sh), [`gpu-status.sh`](00-setup/aws/gpu-status.sh) | All AWS labs |
| [`00-setup/nebius/gpu-up.sh`](00-setup/nebius/gpu-up.sh), [`gpu-down.sh`](00-setup/nebius/gpu-down.sh) | Labs 07, 08, 09 |
| [`scripts/vm-bootstrap.sh`](scripts/vm-bootstrap.sh) | Run on any new VM: checks driver, Docker and NVIDIA Container Toolkit, and installs what's missing |
| [`scripts/matmul_bench.py`](scripts/matmul_bench.py) | Labs 01, 08, 09 |
| [`scripts/util_illusion.py`](scripts/util_illusion.py) | Lab 04 |
| [`scripts/train_cifar.py`](scripts/train_cifar.py) | Lab 03 |
| [`scripts/llm_load_test.py`](scripts/llm_load_test.py) | Lab 03 |
| [`scripts/power_sweep.sh`](scripts/power_sweep.sh) | Lab 09 |
| [`scripts/facility_calc.py`](scripts/facility_calc.py) | Lab 09 (runs on your Mac, no GPU) |
| [`scripts/monitoring/`](scripts/monitoring/) | Lab 04 |
| [`scripts/slurm/`](scripts/slurm/) | Lab 06 |
| [`scripts/k8s/`](scripts/k8s/) | Lab 05 |
