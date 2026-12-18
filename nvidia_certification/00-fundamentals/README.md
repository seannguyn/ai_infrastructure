# 00 · Fundamentals

This folder is the shared foundation. Every concept is explained here once, in depth. The cert folders link back here instead of repeating it.

## Reading order

| # | Note | What you'll be able to do | Time |
|---|---|---|---|
| 01 | [AI, ML & DL foundations](01-ai-ml-dl-foundations.md) | Explain how a model learns, training vs inference, the AI lifecycle, and why AI took off | 1.5 h |
| 02 | [Compute architecture: CPU vs GPU](02-compute-architecture-cpu-gpu.md) | Explain SMs, Tensor Cores, HBM, number formats, and why GPUs win at AI | 2 h |
| 03 | [NVIDIA hardware platforms](03-nvidia-hardware-platforms.md) | Place every GPU generation and system (DGX/HGX/MGX/NVL72/SuperPOD) | 2 h |
| 04 | [NVIDIA software stack](04-nvidia-software-stack.md) | Draw the stack from driver to NIM, and say which tool does what | 2 h |
| 05 | [Networking for AI](05-networking-for-ai.md) | Explain NVLink vs InfiniBand vs RoCE, the four networks, topologies, collectives | 2.5 h |
| 06 | [Storage for AI](06-storage-for-ai.md) | Explain storage tiers, parallel file systems, checkpoints, GPUDirect Storage | 1 h |
| 07 | [Electrical power fundamentals](07-electrical-power-fundamentals.md) | Trace the power path from utility to GPU, and explain redundancy, UPS and PDUs | 2 h |
| 08 | [Cooling & thermal fundamentals](08-cooling-thermal-fundamentals.md) | Trace the heat path from chip to atmosphere, and explain air vs liquid, CDUs and PUE | 2 h |
| 09 | [AI factory & facilities](09-ai-factory-and-facilities.md) | Explain what makes an AI data center different, plus tiers, roles and the BMS/DCIM | 1.5 h |
| 10 | [Linux, containers & orchestration](10-linux-containers-orchestration.md) | Use the Linux tools you need, explain containers, Kubernetes vs Slurm | 2 h |
| 11 | [Operations & monitoring](11-operations-and-monitoring.md) | Explain BMC/Redfish, OOB, telemetry, alarms, SOP/MOP/EOP, change control | 1.5 h |
| — | [Glossary](glossary.md) | Look up any acronym | — |

## Which cert uses which fundamental?

● = core, heavily tested · ◐ = partially tested · ○ = background only

| Fundamental | NCA-AIIO | NCA-APC | NCP-AII | NCP-AIO | NCP-AIN |
|---|:-:|:-:|:-:|:-:|:-:|
| 01 AI/ML/DL | ● | ○ | ◐ | ◐ | ○ |
| 02 CPU vs GPU | ● | ○ | ● | ◐ | ○ |
| 03 NVIDIA hardware | ● | ◐ | ● | ◐ | ◐ |
| 04 NVIDIA software | ● | ○ | ● | ● | ◐ |
| 05 Networking | ● | ○ | ● | ◐ | ● |
| 06 Storage | ◐ | ○ | ● | ◐ | ◐ |
| 07 Electrical power | ◐ | ● | ◐ | ○ | ○ |
| 08 Cooling & thermal | ◐ | ● | ◐ | ○ | ○ |
| 09 AI factory & facilities | ◐ | ● | ◐ | ○ | ○ |
| 10 Linux/containers/orchestration | ◐ | ○ | ● | ● | ◐ |
| 11 Operations & monitoring | ● | ● | ● | ● | ◐ |

The "pro" columns are based on public descriptions of the professional exams and are only a guide. Check their blueprints when you get there.

> [!NOTE]
> Fundamentals go a little beyond associate level on purpose. Sections marked 🚀 are for the professional exams, and you can skip them for now.
