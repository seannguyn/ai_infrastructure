# D1-03 · Training vs Inference: Architecture Requirements

> **Exam:** NCA-AIIO · Domain 1 · Objective **1.2**
> **Deep dive first:** [F01 §4–5](../../00-fundamentals/01-ai-ml-dl-foundations.md#4-training-vs-inference-the-most-tested-comparison) · [F06 Storage](../../00-fundamentals/06-storage-for-ai.md)
> **Lab:** 🧪 [Lab 03 – Training vs inference](../../labs/lab-03-training-vs-inference.md): watch power, utilisation, latency and throughput change

## What the exam wants
Compare the **compute, memory, network, storage, precision, scaling and deployment** needs of training and inference, and pick the right architecture for a scenario.

---

## The side-by-side (memorise the shape, not the numbers)

| Consideration | Training | Inference |
|---|---|---|
| **Objective** | Minimise time-to-train / maximise throughput | Meet **latency SLAs** at the lowest **cost per token or query** |
| **Compute** | Highest FLOPS. Sustained ~100% for days to months | Varies with demand. Compute-bound prefill + memory-bound decode |
| **GPU memory** | Weights + gradients + optimizer + activations (~16+ bytes per parameter) | Weights (≈2 bytes per parameter at FP16, less quantized) + **KV cache** |
| **Precision** | BF16/FP16 mixed precision, FP8 (Hopper+), FP4 emerging | FP8/INT8/INT4/**FP4**. Aggressive quantization is common |
| **Scale** | Many GPUs per job (8 to 100,000+), one tightly coupled job | One to a few GPUs per replica (more for huge models). Many independent replicas |
| **Interconnect** | **Critical**: NVLink + 400–800G InfiniBand/Spectrum-X per GPU, non-blocking, rail-optimised | NVLink for multi-GPU models. Front-end Ethernet for user traffic. Disaggregated serving needs a fast fabric for KV transfer |
| **Storage** | High read throughput for data + **burst write for checkpoints**, parallel FS | Fast model load; vector DB for RAG; modest capacity |
| **Software** | PyTorch/JAX, NeMo/Megatron, NCCL, Slurm or K8s batch | TensorRT/TensorRT-LLM, Triton/Dynamo, **NIM**, K8s autoscaling |
| **Scheduling** | Batch queue, gang scheduling (Slurm, Run:ai) | Long-running services, autoscaling (K8s HPA), load balancing |
| **Fault tolerance** | Checkpoint/restart. One failure stalls the job | Redundant replicas. Failures are absorbed |
| **Location** | Central data center or cloud | DC, cloud, **edge** (Jetson/IGX), device |
| **Power profile** | Flat at maximum, with synchronous swings | Daily cycle that follows user demand |
| **Typical hardware** | DGX/HGX B200/H100, GB200 NVL72 | H200/B200/GB200 for big LLMs; L40S/L4/RTX PRO for smaller models, video and vision; Jetson at the edge |
| **Key metrics** | Samples/s, tokens/s, MFU, time-to-train | **TTFT, ITL/TPOT, throughput (tokens/s), p99 latency, cost per million tokens** |

## Inference deep points (frequently tested)
- **Prefill vs decode:** prefill (prompt processing) is compute-bound and sets TTFT. Decode (one token at a time) is memory-bandwidth-bound and sets ITL.
- **Batching** trades latency for throughput. **Continuous (in-flight) batching** (TensorRT-LLM, vLLM, Triton) keeps GPUs full without long waits.
- **Optimisation levers:** quantization (FP8/INT4/FP4), TensorRT compilation, KV-cache management, speculative decoding, tensor parallelism across NVLink, **disaggregated serving** (NVIDIA Dynamo).
- **Why inference demand is booming:** reasoning models (test-time scaling) and agents generate many more tokens per user task.

## Training deep points
- **Data parallelism** needs an all-reduce every step, so network bandwidth decides scaling efficiency.
- **Model parallelism** (tensor or pipeline) is needed when the model doesn't fit on one GPU. Tensor parallelism stays inside NVLink.
- **Checkpointing** handles failures, which are routine at scale, and sizes storage write bandwidth.
- **Mixed precision** (BF16 + FP32 master weights, FP8 via Transformer Engine) gives 2–4× speed-ups.

## Fine-tuning sits in the middle
- **Full fine-tuning** has training-like requirements at a smaller scale.
- **PEFT/LoRA** trains small adapters. It fits on one node, or even one GPU, for 7–13B models.

## Exam scenarios
| Scenario | Answer |
|---|---|
| A company will train a 100B-parameter LLM from scratch | Multi-node HGX/DGX B200 or GB200 NVL72, InfiniBand/Spectrum-X 400–800G per GPU, parallel FS, Slurm |
| A chatbot must answer within 300 ms TTFT for 10,000 users | Inference fleet: H200/B200 (or L40S for small models), TensorRT-LLM/NIM, autoscaling on K8s, batching tuned for latency |
| A smart camera on a factory line | Edge inference: Jetson/IGX with a quantized model |
| Fine-tune Llama-8B on internal documents | One 8-GPU node, or one GPU with LoRA |
| Which phase usually uses the lowest numeric precision? | Inference (INT4/FP4/FP8 quantization) |

🎯 **Traps**
- "Inference needs the same interconnect bandwidth as training" is generally false. Training needs a far more demanding east-west fabric.
- "Training is a one-time cost, so inference compute is negligible" is false. Inference dominates lifetime compute for popular models.
- "Inference only needs CPUs" is false for modern LLMs and vision models at scale.

## Check yourself
1. Which inference phase is typically memory-bandwidth-bound?
   A) Prefill  B) Decode  C) Tokenisation  D) Model loading
2. Which network requirement is most critical for large-scale training?
   A) Low-cost front-end Ethernet  B) High-bandwidth, low-latency, lossless east-west fabric  C) Wi-Fi 7  D) VPN throughput
3. What does a checkpoint protect against?
4. Which metric matters most for an interactive chatbot's perceived responsiveness?
   A) Epoch time  B) MFU  C) Time to first token  D) Checkpoint size
5. Why is FP4 more common in inference than training today?

<details><summary>Answers</summary>

1. **B**.
2. **B**.
3. Losing progress when a node or GPU fails mid-training. The job restarts from the last saved state.
4. **C**.
5. Inference tolerates the reduced precision after calibration or quantization, and gains 2× throughput and ¼ the memory per parameter of BF16. Training needs more numeric stability, though Blackwell is pushing FP4 training too.
</details>
