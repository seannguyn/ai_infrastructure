#!/usr/bin/env python3
"""
The "100% GPU utilization" illusion (Lab 04).

  --mode tiny  : launches a kernel that runs on ONE thread block (=> one SM) for a long time.
                 nvidia-smi 'utilization.gpu' shows ~100% because *a* kernel is always running,
                 but DCGM SM_ACTIVE (field 1002) shows ~1/num_SMs.
  --mode full  : large matmuls that occupy every SM. Both metrics are high.

Run inside an NGC PyTorch container (has Triton):
  docker run --rm --gpus all -v ~/scripts:/s $NGC_PYTORCH python /s/util_illusion.py --mode tiny --seconds 60
"""
import argparse
import time

import torch


def run_full(seconds):
    n = 8192
    a = torch.randn(n, n, device="cuda", dtype=torch.float16)
    b = torch.randn(n, n, device="cuda", dtype=torch.float16)
    t0 = time.time()
    while time.time() - t0 < seconds:
        a @ b
    torch.cuda.synchronize()


def run_tiny(seconds):
    try:
        import triton
        import triton.language as tl
    except ImportError:
        triton = None

    if triton is not None:
        @triton.jit
        def spin(x_ptr, n_iter):
            acc = tl.load(x_ptr)
            for _ in range(n_iter):
                acc = acc * 1.0000001 + 0.0000001
            tl.store(x_ptr, acc)

        x = torch.ones(1, device="cuda", dtype=torch.float32)
        t0 = time.time()
        while time.time() - t0 < seconds:
            spin[(1,)](x, 2_000_000)   # grid=(1,) => a single program/block => a single SM
            torch.cuda.synchronize()
    else:
        # Fallback: many tiny kernels (shows a weaker effect)
        print("Triton not available; using tiny PyTorch kernels (effect is weaker).")
        x = torch.ones(32, device="cuda")
        t0 = time.time()
        while time.time() - t0 < seconds:
            for _ in range(1000):
                x = x * 1.0000001
            torch.cuda.synchronize()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--mode", choices=["tiny", "full"], required=True)
    ap.add_argument("--seconds", type=float, default=60)
    a = ap.parse_args()
    sms = torch.cuda.get_device_properties(0).multi_processor_count
    print(f"GPU has {sms} SMs. Mode={a.mode} for {a.seconds:.0f}s. Watch nvidia-smi and dcgmi dmon now.")
    if a.mode == "tiny":
        print(f"Expect utilization.gpu ~100% but SM_ACTIVE ~{100 / sms:.1f}%")
        run_tiny(a.seconds)
    else:
        run_full(a.seconds)
    print("done")


if __name__ == "__main__":
    main()
