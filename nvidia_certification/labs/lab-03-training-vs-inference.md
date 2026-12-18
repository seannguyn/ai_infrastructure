# Lab 03: Training vs Inference: Feel the Difference

> **Exam link:** NCA-AIIO 1.2 (training vs inference), 1.7 (AI software) · **Fundamentals:** [01 AI/ML/DL](../00-fundamentals/01-ai-ml-dl-foundations.md), [04 Software stack](../00-fundamentals/04-nvidia-software-stack.md)
> **Where:** AWS `g6.xlarge` (L4 24 GB) · **Time:** ~1.5 h · **Cost:** ~$2

## Goal
Run both halves of the AI lifecycle on one GPU:
- **Training:** throughput-bound and memory-hungry. Mixed precision is a huge speedup, and the data pipeline can starve the GPU.
- **Inference:** latency vs throughput trade-off. Batching (concurrency) raises total tokens/s but makes each user wait longer.

## 1. Launch
```bash
INSTANCE_TYPE=g6.xlarge MAX_HOURS=3 DISK_GB=200 ./gpu-up.sh     # in labs/00-setup/aws
```
On the VM: run `bash ~/scripts/vm-bootstrap.sh` and set `NGC_PYTORCH` (see Lab 01). Then `mkdir -p ~/data`.

---

## Part A: Training

### A1. FP32 baseline
```bash
docker run --rm --gpus all --ipc=host -v ~/scripts:/s -v ~/data:/data $NGC_PYTORCH \
  python /s/train_cifar.py --precision fp32 --epochs 3
```
In a second window: `nvidia-smi dmon -s pucm`. Watch power, SM clock and memory.

### A2. Precision sweep
Run the same command with each `--precision` value. Use epoch 2 or 3 for the img/s figure, because epoch 1 includes warm-up.

| Precision | img/s | Peak memory | Test accuracy | Notes |
|---|---|---|---|---|
| fp32 | | | | baseline: CUDA cores |
| tf32 | | | | Tensor Cores, FP32 range, no code change |
| fp16 (AMP + loss scaling) | | | | Tensor Cores, half the bytes |
| bf16 (AMP) | | | | Tensor Cores, FP32 range: no loss scaling needed |

Add `--channels-last` to the best one. Convolutions on Tensor Cores prefer the NHWC memory layout.

### A3. Starve the GPU (data pipeline bottleneck)
```bash
docker run --rm --gpus all --ipc=host -v ~/scripts:/s -v ~/data:/data $NGC_PYTORCH \
  python /s/train_cifar.py --precision bf16 --epochs 2 --workers 0
docker run --rm --gpus all --ipc=host -v ~/scripts:/s $NGC_PYTORCH \
  python /s/train_cifar.py --precision bf16 --epochs 2 --synthetic
```
Compare img/s and the `GPU-Util`/power in `dmon` across: `--workers 0`, `--workers 4` (default), and `--synthetic` (no I/O at all = the upper bound).

> [!NOTE]
> **What this teaches** (AIIO 1.2, 2.1, 3.3):
> - Training does a **forward + backward pass + optimizer step** and keeps activations for the backward pass. That's why it needs far more memory and compute than inference for the same model.
> - **Mixed precision** (AMP) gives a big speedup for little or no accuracy loss. It's the default in modern training, and it's why GPUs advertise FP16/BF16/FP8 TFLOPS.
> - A GPU waiting on the CPU/storage pipeline shows **low power and dips in utilization**. On a real cluster that's wasted money: it's a storage/CPU/data-loader problem, not a GPU problem. Fixes include more workers, faster storage, DALI (GPU decode), and GPUDirect Storage.

---

## Part B: Inference with an LLM server

### B1. Start vLLM (OpenAI-compatible API)
```bash
docker run -d --name vllm --gpus all --ipc=host -p 127.0.0.1:8000:8000 \
  -v ~/.cache/huggingface:/root/.cache/huggingface \
  vllm/vllm-openai:latest \
  --model Qwen/Qwen2.5-1.5B-Instruct --max-model-len 4096 --gpu-memory-utilization 0.85
docker logs -f vllm          # wait for "Application startup complete" (first start downloads ~3 GB)
```
Then check it works:
```bash
curl -s localhost:8000/v1/models | python3 -m json.tool
curl -s localhost:8000/v1/chat/completions -H 'Content-Type: application/json' \
  -d '{"model":"Qwen/Qwen2.5-1.5B-Instruct","messages":[{"role":"user","content":"What is a GPU, in one sentence?"}],"max_tokens":60}' | python3 -m json.tool
nvidia-smi    # vLLM pre-allocates ~85% of VRAM for weights + KV cache, even when idle
```

### B2. Load test: latency vs throughput
```bash
python3 ~/scripts/llm_load_test.py --model Qwen/Qwen2.5-1.5B-Instruct --concurrency 1,4,16,32,64
```

| Concurrency | TTFT p50 | TPOT p50 | Total tok/s | Observation |
|---|---|---|---|---|
| 1 | | | | best latency, GPU mostly idle |
| 4 | | | | |
| 16 | | | | |
| 32 | | | | |
| 64 | | | | where does latency blow up? |

Watch `nvidia-smi dmon -s pu` during the high-concurrency runs. Then look at the server's own metrics:
```bash
curl -s localhost:8000/metrics | grep -E "^vllm:(num_requests_running|num_requests_waiting|gpu_cache_usage_perc|kv_cache_usage_perc)" | head
```

> [!NOTE]
> **What this teaches** (AIIO 1.2):
> - **Prefill** (processing the prompt, compute-bound) → **TTFT**. **Decode** (one token at a time, memory-bandwidth-bound) → **TPOT**.
> - **Continuous batching** lets one GPU serve many users at once. Total throughput climbs with concurrency until the KV cache or compute saturates. Past that point requests queue and latency explodes.
> - Inference capacity planning = "the highest concurrency that still meets the latency SLO", in tokens/s per GPU. This is why inference cost is measured in **tokens per second per dollar (or per watt)**.
> - Memory: model weights + **KV cache** (which grows with context length × concurrent sequences) must fit in VRAM. That's why long-context serving needs big-HBM GPUs (H200/B200).

### B3. (Optional) The same model as an NVIDIA NIM
NIM packages a model + optimised engine (TensorRT-LLM or vLLM) + an OpenAI-compatible API, and needs an NGC API key. Create your own key at [ngc.nvidia.com](https://ngc.nvidia.com/) → Setup → API Key, then follow the model's "Deploy" tab in the [NVIDIA API catalog](https://build.nvidia.com/). Pick a small model that fits 24 GB, and run `llm_load_test.py` against it on port 8000 (stop vLLM first). Compare the numbers.

> [!WARNING]
> Keep your NGC key out of shell history and out of this repo: `read -s NGC_API_KEY && export NGC_API_KEY`.

## Challenge questions
1. Why is training memory usage several times higher than inference for the same model?
2. Why does BF16 not need loss scaling but FP16 does?
3. In B2, total tok/s went up with concurrency while each user's TPOT got worse. Explain it in two sentences to a product manager.
4. Decode is "memory-bandwidth-bound". Which GPU spec matters most for decode speed: TFLOPS or HBM bandwidth?
5. Your training job shows 40% GPU utilization and low power. Name three likely causes outside the GPU.

<details><summary>Answers</summary>

1. Training stores activations for backprop, plus gradients and optimizer state (Adam keeps 2 extra values per parameter, often in FP32). Inference only needs weights and (for LLMs) the KV cache.
2. BF16 has the same 8-bit exponent (dynamic range) as FP32, so small gradients don't underflow. FP16 has only a 5-bit exponent, so gradients are scaled up to stay representable.
3. The GPU processes many users' tokens in one batch, so it does more total work per second. But each user now shares the GPU with others, so their individual responses come a little slower.
4. HBM bandwidth (and capacity), because each decode step reads all the weights + KV cache to produce one token per sequence.
5. Data loading (too few workers, slow CPU decode), slow storage or network filesystem, small batch size, host↔device copies not overlapped, or a straggler in a multi-GPU job (network/NCCL).
</details>

## Teardown
```bash
docker rm -f vllm
cd labs/00-setup/aws && ./gpu-down.sh && ./gpu-status.sh
```

## Lab notes
*Your precision table, your latency/throughput table, and where latency fell off a cliff.*
