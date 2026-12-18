#!/usr/bin/env python3
"""
GPU vs CPU micro-benchmarks for the NVIDIA cert labs (Labs 01, 08, 09).

Run inside an NGC PyTorch container, e.g.:
  docker run --rm --gpus all -v ~/scripts:/s $NGC_PYTORCH python /s/matmul_bench.py --all

Modes:
  --all            CPU vs GPU matmul, precision sweep, HBM bandwidth, PCIe host->device bandwidth
  --duration S     run FP16/BF16 matmul continuously for S seconds and print 'RESULT tflops=<x>'
                   (used by power_sweep.sh and for MIG comparisons)
"""
import argparse
import time

import torch


def sync(dev):
    if dev.type == "cuda":
        torch.cuda.synchronize()


def timeit(fn, dev, iters, warmup=3):
    for _ in range(warmup):
        fn()
    sync(dev)
    t0 = time.perf_counter()
    for _ in range(iters):
        fn()
    sync(dev)
    return (time.perf_counter() - t0) / iters


def matmul_tflops(n, dev, dtype, iters):
    a = torch.randn(n, n, device=dev, dtype=dtype)
    b = torch.randn(n, n, device=dev, dtype=dtype)
    sec = timeit(lambda: a @ b, dev, iters)
    return 2 * n ** 3 / sec / 1e12, sec


def gpu_info(dev):
    p = torch.cuda.get_device_properties(dev)
    return (f"{p.name} | SMs: {p.multi_processor_count} | memory: {p.total_memory / 2**30:.1f} GiB | "
            f"compute capability: {p.major}.{p.minor}")


def cpu_vs_gpu(n_cpu=4096, n_gpu=8192):
    print("\n## 1. CPU vs GPU: FP32 matrix multiply")
    cpu = torch.device("cpu")
    tf_cpu, s_cpu = matmul_tflops(n_cpu, cpu, torch.float32, iters=3)
    print(f"CPU  ({torch.get_num_threads()} threads) n={n_cpu}: {tf_cpu*1000:8.1f} GFLOPS  ({s_cpu*1000:.0f} ms/iter)")
    gpu = torch.device("cuda")
    torch.backends.cuda.matmul.allow_tf32 = False
    tf_gpu, s_gpu = matmul_tflops(n_gpu, gpu, torch.float32, iters=10)
    print(f"GPU  FP32 (no TF32)   n={n_gpu}: {tf_gpu*1000:8.1f} GFLOPS  ({s_gpu*1000:.1f} ms/iter)")
    print(f"=> GPU/CPU throughput ratio (FP32): ~{tf_gpu / tf_cpu:.0f}x")


def precision_sweep(n=8192):
    print("\n## 2. Precision sweep on GPU (dense matmul, n=%d)" % n)
    gpu = torch.device("cuda")
    rows = []
    torch.backends.cuda.matmul.allow_tf32 = False
    rows.append(("FP32 (CUDA cores)", matmul_tflops(n, gpu, torch.float32, 10)[0]))
    torch.backends.cuda.matmul.allow_tf32 = True
    rows.append(("TF32 (Tensor Cores, Ampere+)", matmul_tflops(n, gpu, torch.float32, 10)[0]))
    torch.backends.cuda.matmul.allow_tf32 = False
    rows.append(("FP16 (Tensor Cores)", matmul_tflops(n, gpu, torch.float16, 20)[0]))
    if torch.cuda.is_bf16_supported():
        rows.append(("BF16 (Tensor Cores, Ampere+)", matmul_tflops(n, gpu, torch.bfloat16, 20)[0]))
    else:
        rows.append(("BF16", float("nan")))
    base = rows[0][1]
    for name, tf in rows:
        print(f"{name:32s} {tf:8.1f} TFLOPS   ({tf / base:4.1f}x FP32)")
    print("Compare with the datasheet's DENSE numbers (sparsity figures are 2x). "
          "On Turing (T4) TF32/BF16 give no speedup.")


def hbm_bandwidth(gib=1.0):
    print("\n## 3. GPU memory (HBM/GDDR) bandwidth: device-to-device copy")
    gpu = torch.device("cuda")
    n = int(gib * 2**30 / 4)
    x = torch.empty(n, dtype=torch.float32, device=gpu)
    y = torch.empty_like(x)
    sec = timeit(lambda: y.copy_(x), gpu, iters=20)
    gbps = 2 * n * 4 / sec / 1e9  # read + write
    print(f"{gbps:8.1f} GB/s  (copy moves read+write bytes)")
    return gbps


def pcie_bandwidth(gib=1.0):
    print("\n## 4. Host -> device bandwidth (PCIe), pinned memory")
    gpu = torch.device("cuda")
    n = int(gib * 2**30 / 4)
    h = torch.empty(n, dtype=torch.float32).pin_memory()
    d = torch.empty(n, dtype=torch.float32, device=gpu)
    sec = timeit(lambda: d.copy_(h, non_blocking=True), gpu, iters=10)
    gbps = n * 4 / sec / 1e9
    print(f"{gbps:8.1f} GB/s  (PCIe Gen4 x16 ~25, Gen5 x16 ~50 achievable)")
    return gbps


def duration_mode(seconds, n=8192):
    gpu = torch.device("cuda")
    dtype = torch.bfloat16 if torch.cuda.is_bf16_supported() else torch.float16
    a = torch.randn(n, n, device=gpu, dtype=dtype)
    b = torch.randn(n, n, device=gpu, dtype=dtype)
    for _ in range(5):
        a @ b
    torch.cuda.synchronize()
    iters, t0 = 0, time.perf_counter()
    while time.perf_counter() - t0 < seconds:
        for _ in range(10):
            a @ b
        torch.cuda.synchronize()
        iters += 10
    elapsed = time.perf_counter() - t0
    tflops = 2 * n ** 3 * iters / elapsed / 1e12
    print(f"RESULT tflops={tflops:.2f} dtype={str(dtype).split('.')[-1]} seconds={elapsed:.1f}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--all", action="store_true")
    ap.add_argument("--duration", type=float, default=0)
    args = ap.parse_args()
    if not torch.cuda.is_available():
        raise SystemExit("CUDA not available. Did you pass --gpus to docker?")
    print(f"PyTorch {torch.__version__} | CUDA {torch.version.cuda} | {gpu_info(0)}")
    if args.duration:
        duration_mode(args.duration)
        return
    cpu_vs_gpu()
    precision_sweep()
    hbm = hbm_bandwidth()
    pcie = pcie_bandwidth()
    print(f"\n=> On-GPU memory is ~{hbm / pcie:.0f}x faster than the host link: keep data on the GPU.")


if __name__ == "__main__":
    main()
