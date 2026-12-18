# D3-04 · Virtualizing Accelerated Infrastructure

> **Exam:** NCA-AIIO · Domain 3 · Objective **3.4**
> **Labs:** 🧪 [Lab 08 – MIG](../../labs/lab-08-mig-and-virtualization.md) · 🧪 [Lab 05 – K8s time-slicing](../../labs/lab-05-kubernetes-gpu-operator.md)

## What the exam wants
Identify the **options for sharing or virtualising GPUs** (passthrough, vGPU, MIG, time-slicing, MPS, containers) and the **key considerations**: isolation, performance, utilisation, licensing, supported hardware and hypervisors, management, and multi-tenancy.

---

## Why virtualise or share GPUs?
- **Utilisation:** many workloads (inference, notebooks, small fine-tunes) can't fill an H100. Sharing raises utilisation and ROI.
- **Multi-tenancy:** different teams or customers on the same hardware, with isolation.
- **Operational flexibility:** VMs fit existing IT processes (VMware, KVM), with live migration, snapshots and standard images.
- **Security and compliance:** VM boundaries, confidential computing.

## The options

```mermaid
flowchart TB
  subgraph VMlevel["VM-level"]
    PT["GPU passthrough<br/>1 VM owns whole GPU(s)"]
    VG["NVIDIA vGPU<br/>time-sliced GPU shared by VMs"]
    VGM["vGPU on MIG<br/>MIG slice per VM"]
  end
  subgraph HWpart["Hardware partitioning"]
    MIG["MIG: up to 7 isolated GPU instances<br/>A100/H100/H200/B200..."]
  end
  subgraph SWshare["Software sharing (containers/processes)"]
    TS["Time-slicing<br/>(K8s device plugin)"]
    MPS["MPS: Multi-Process Service<br/>concurrent kernels"]
  end
```

| Method | How it works | Isolation | Performance | Typical use | Notes |
|---|---|---|---|---|---|
| **Bare metal / containers** | Containers use GPUs directly via the NVIDIA Container Toolkit | Process / namespace | **Native** | Most AI training and inference | No hypervisor overhead |
| **GPU passthrough (PCIe / VFIO)** | A hypervisor assigns whole GPUs to one VM | Strong (VM) | Near-native | Dedicated VMs for training or inference; clouds | No sharing. Needs IOMMU |
| **NVIDIA vGPU (time-sliced)** | The vGPU manager in the hypervisor shares one GPU among several VMs by time-slicing compute, with **dedicated framebuffer per VM** | VM-level; memory partitioned, compute time-shared | Proportional to share; contention possible | VDI, virtual workstations, light AI in enterprise virtualisation | **Licensed software** (vGPU editions or **NVIDIA AI Enterprise** for compute). Supports VMware vSphere, KVM-based hypervisors, Nutanix and others. Some live-migration support |
| **MIG (Multi-Instance GPU)** | **Hardware partitions** a GPU into up to **7 instances**, each with **dedicated SMs, L2 cache slice, memory and memory bandwidth** | **Strong (hardware)**: fault and QoS isolation | Predictable, guaranteed | Multi-tenant inference, notebooks, small training; K8s and VMs | Ampere+ data center GPUs (A100, A30, H100, H200, B200…). Fixed profile sizes |
| **vGPU + MIG** | Each VM gets a MIG instance | Strong | Predictable | Multi-tenant VMs needing guaranteed QoS | Combines VM management with hardware isolation |
| **Time-slicing (K8s / CUDA)** | Pods or processes take turns on the GPU (context switching) | **None for memory or faults** | Shares compute; switching overhead | Dev/test, bursty light workloads | Configured in the GPU Operator device plugin (`replicas: N`) |
| **MPS (Multi-Process Service)** | Several processes' kernels run **concurrently** on one GPU | Limited (shared address space protections on Volta+; a fault can affect others) | Good for many small kernels | HPC MPI ranks, small inference processes | Can set limits on active threads per client |

### MIG profiles (H100 80 GB example)
| Profile | Compute slices | Memory | Max instances |
|---|---|---|---|
| `1g.10gb` | 1/7 | 10 GB | 7 |
| `1g.20gb` | 1/7 | 20 GB | 4 |
| `2g.20gb` | 2/7 | 20 GB | 3 |
| `3g.40gb` | 3/7 | 40 GB | 2 |
| `4g.40gb` | 4/7 | 40 GB | 1 |
| `7g.80gb` | full | 80 GB | 1 |

The naming is `<compute slices>g.<memory>gb`. On an A100 40 GB the smallest profile is `1g.5gb`. Changing MIG mode needs the GPU idle, and possibly a reset. Kubernetes exposes MIG through the GPU Operator's **MIG Manager** using a *single* or *mixed* strategy, with resource names such as `nvidia.com/mig-1g.10gb`.

## Key considerations (the heart of 3.4)

| Consideration | Questions |
|---|---|
| **Isolation and security** | Must tenants be protected from each other's faults and memory? → MIG or VMs. Is it trusted, internal dev work? → time-slicing is fine |
| **Performance and QoS** | Do you need predictable latency? → MIG (dedicated resources) or passthrough. Time-slicing adds variability |
| **Overhead** | Hypervisors add small overhead. Passthrough is near-native. vGPU time-slicing shares compute |
| **Utilisation and right-sizing** | Match the slice to the workload (e.g. a 7B inference model on `3g.40gb`) |
| **Hardware support** | MIG needs Ampere+ data center GPUs. vGPU needs supported GPUs and hypervisors |
| **Licensing** | **vGPU requires NVIDIA licences** (vGPU editions or NVAIE for compute). MIG and time-slicing on bare metal don't need vGPU licences |
| **Driver model** | The hypervisor needs the **vGPU manager** (host driver), and guests need a **matching guest driver**. Keep versions compatible |
| **Management and tooling** | vCenter/KVM tooling, K8s GPU Operator, DCGM support for MIG metrics, monitoring per slice |
| **Mobility** | vGPU supports live migration on some platforms. Passthrough generally doesn't |
| **Multi-node training** | Virtualisation layers may complicate RDMA/GPUDirect. Large training usually runs on bare metal or passthrough with SR-IOV NICs |
| **Confidential computing** | H100+ supports a CC mode (encrypted, attested GPU memory in VMs) for sensitive data |

## Decision guide
| Scenario | Choice |
|---|---|
| Large distributed training at maximum performance | **Bare metal** (or passthrough), not shared |
| Cloud provider selling isolated fractional GPUs for inference | **MIG** (optionally vGPU on MIG) |
| Enterprise VMware estate wants GPU-accelerated VMs for data scientists | **NVIDIA vGPU / NVAIE on vSphere** |
| Dev team on K8s wants 4 notebooks to share 1 GPU cheaply, isolation not required | **Time-slicing** |
| Many small MPI processes underusing a GPU | **MPS** |
| Multi-tenant inference with guaranteed latency per tenant | **MIG** |

## 🎯 Traps
- **Time-slicing provides no memory isolation.** One pod can use up memory and crash the others. MIG partitions memory in hardware.
- **MIG max is 7 instances** per GPU (A100/H100 class). It isn't supported on consumer, L4 or L40S GPUs.
- **vGPU needs a licence and a hypervisor.** MIG is a GPU hardware feature that works on bare metal, in containers and in VMs.
- Passthrough gives one VM one or more whole GPUs. It doesn't share a GPU.

## Check yourself
1. Which technology partitions a single GPU into isolated instances with dedicated memory and compute?
   A) Time-slicing  B) MPS  C) MIG  D) PCIe passthrough
2. What is the maximum number of MIG instances on an H100?
3. Which GPU-sharing approach requires NVIDIA software licensing in a hypervisor environment?
4. Why is time-slicing unsuitable for untrusted multi-tenant workloads?
5. What does the MIG profile `3g.40gb` mean?

<details><summary>Answers</summary>

1. **C**.
2. **7**.
3. **NVIDIA vGPU** (vGPU editions or NVIDIA AI Enterprise for compute workloads).
4. It provides no memory or fault isolation. Tenants share the GPU's memory space, and one can affect or starve the others.
5. Three of the seven compute slices with 40 GB of dedicated GPU memory.
</details>

## References
- MIG user guide: https://docs.nvidia.com/datacenter/tesla/mig-user-guide/
- MIG overview: https://www.nvidia.com/en-us/technologies/multi-instance-gpu/
- vGPU documentation: https://docs.nvidia.com/vgpu/
- GPU Operator, time-slicing: https://docs.nvidia.com/datacenter/cloud-native/gpu-operator/latest/gpu-sharing.html
- MPS: https://docs.nvidia.com/deploy/mps/
