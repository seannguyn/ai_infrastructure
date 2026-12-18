# 06 · Storage for AI

> **Used by:** NCA-AIIO 1.2, 2.1, 2.5 · NCP-AII
> **Reading (official):** *Tips on Scaling Storage for AI Training and Inferencing*: https://developer.nvidia.com/blog/tips-on-scaling-storage-for-ai-training-and-inferencing/

## Learning objectives
- Describe the storage tiers in an AI cluster and what each is for.
- Explain why training needs **high-throughput parallel storage** and what **checkpointing** does to it.
- Explain GPUDirect Storage.
- Contrast the storage needs of training and inference.

---

## 1. Storage tiers

```mermaid
flowchart TB
  HBM["GPU HBM: hot working set, ~80–288 GB per GPU"] --> RAM["Host DRAM / page cache: TBs per node"]
  RAM --> NVME["Local NVMe: cache, scratch, ~30 TB per DGX"]
  NVME --> PFS["Shared high-performance storage<br/>parallel FS: Lustre, IBM Storage Scale (GPFS), WEKA, VAST, DDN<br/>datasets, checkpoints"]
  PFS --> NFS["NFS / home directories: code, configs, small files"]
  PFS --> OBJ["Object storage (S3-compatible): data lake, archives,<br/>model registry, cheapest per TB"]
```

| Tier | Strength | Weakness | Used for |
|---|---|---|---|
| Local NVMe | Very fast, no network | Not shared; lost if the node dies | Dataset cache, scratch space, container images |
| **Parallel file system** | Aggregate throughput of **hundreds of GB/s to TB/s**; shared POSIX namespace | Cost and complexity | Training datasets and **checkpoints** |
| NFS | Simple and universal | One server can bottleneck | Home directories, code |
| **Object storage** | Massive scale, cheap, HTTP API | Higher latency, not POSIX | Raw data lakes, archives, model artefacts |

**Parallel file systems** stripe each file across many storage servers. Thousands of clients then read and write in parallel, because metadata and data are spread over many servers.

---

## 2. What AI workloads do to storage

| Phase | I/O pattern | What matters |
|---|---|---|
| Data preparation | Large sequential reads and writes, ETL | Throughput, capacity |
| **Training reads** | Many GPUs read random samples or shards repeatedly, every epoch | **Aggregate read throughput**, metadata performance with many small files |
| **Checkpointing** | **All GPUs write model and optimizer state at once**, periodically | **Burst write throughput**. While a checkpoint writes, GPUs may sit idle |
| Inference: model loading | Read large weight files at startup and on scale-out | Fast reads, so replicas start quickly |
| Inference: RAG | Vector database lookups | Low latency, IOPS |
| Inference: KV-cache offload | Spill KV cache to CPU RAM or NVMe and reload it | Low latency, high bandwidth (Dynamo KV manager) |

### Checkpoint math (why it matters)
For a 70B model with Adam, the full training state is about 16 bytes per parameter, so roughly **1.1 TB** per checkpoint.
- At 10 GB/s that takes about **110 s**. At 100 GB/s it takes about **11 s**.
- If you checkpoint every 30 minutes at 10 GB/s, about 6% of cluster time is spent waiting. That is why AI storage is sized for **write bursts**, and why **asynchronous checkpointing** (write to local NVMe or RAM first, then drain to shared storage) is common.
- **Why checkpoint at all?** At scale, failures are routine (GPUs, NICs, cables, nodes). A 16,000-GPU job may hit a failure every few hours, and the checkpoint interval sets how much work you lose each time.

---

## 3. GPUDirect Storage (GDS)

```mermaid
flowchart LR
  subgraph Without GDS
    S1[(Storage)] --> C1[CPU bounce buffer<br/>in system RAM] --> G1[GPU memory]
  end
  subgraph With GDS
    S2[(NVMe / NVMe-oF / parallel FS)] -->|DMA| G2[GPU memory]
  end
```
- GDS creates a **direct DMA path between storage and GPU memory**, removing the CPU bounce buffer.
- That gives higher bandwidth, lower latency and less CPU load. It is part of **Magnum IO** and uses the `cuFile` API.
- It needs a GDS-capable file system or driver (e.g. NVMe, Lustre, WEKA, VAST, IBM Storage Scale, NFS over RDMA).

---

## 4. Training vs inference storage (exam lens)

| | Training | Inference |
|---|---|---|
| Capacity | Large: datasets of TBs to PBs, plus checkpoints | Smaller: model weights + logs (+ vector database) |
| Throughput | **Very high read**, **bursty write** | Moderate. Bursty reads at model load and scale-out |
| Latency | Less critical than throughput | Critical for RAG/vector lookups |
| Shared? | Yes: all nodes see the same data | Often per-replica copies or a cache |

## 5. Sizing pointers
- NVIDIA SuperPOD reference architectures define storage performance tiers (e.g. "standard" and "enhanced") in **GB/s of read and write per scalable unit**. Use the certified storage partner's sizing guide.
- Data loaders need enough **CPU and network** to keep GPUs fed. Watch for low GPU utilisation alongside high I/O wait.
- Store datasets in **fewer, larger files** (WebDataset, TFRecord, Parquet) to avoid metadata storms from millions of small files.

## Check yourself
1. Why can a slow storage system lower GPU utilisation during training?
2. What problem does GPUDirect Storage remove?
3. Why is object storage usually not used directly as the training scratch tier?

<details><summary>Answers</summary>

1. GPUs wait on data reads (input pipeline stalls) and stop during checkpoint writes.
2. The CPU bounce buffer. Data moves directly between storage and GPU memory by DMA.
3. It has higher latency, isn't POSIX, and per-request overhead is high. Teams usually stage data into a parallel file system or local NVMe, or use a caching layer.
</details>

## References
- GPUDirect Storage: https://docs.nvidia.com/gpudirect-storage/
- DGX SuperPOD storage architecture (see the reference architecture's storage section): https://docs.nvidia.com/dgx-superpod/
