#!/usr/bin/env python3
"""
Training micro-lab (Lab 03): ResNet-18 on CIFAR-10, FP32 vs mixed precision, and data-loader bottlenecks.

Run inside an NGC PyTorch container (has torch + torchvision):
  docker run --rm --gpus all --ipc=host -v ~/scripts:/s -v ~/data:/data $NGC_PYTORCH \
      python /s/train_cifar.py --precision fp32 --epochs 2

Experiments:
  --precision fp32|tf32|fp16|bf16   numeric precision (fp16/bf16 use torch.autocast = AMP)
  --workers 0                       starve the GPU: data loading on the main thread
  --synthetic                       random tensors on the GPU: no I/O at all (upper bound)
"""
import argparse
import time

import torch
import torch.nn as nn
import torchvision
import torchvision.transforms as T


def get_loaders(args):
    if args.synthetic:
        return None, None
    norm = T.Normalize((0.4914, 0.4822, 0.4465), (0.2470, 0.2435, 0.2616))
    train_tf = T.Compose([T.RandomCrop(32, padding=4), T.RandomHorizontalFlip(), T.ToTensor(), norm])
    test_tf = T.Compose([T.ToTensor(), norm])
    train = torchvision.datasets.CIFAR10(args.data, train=True, download=True, transform=train_tf)
    test = torchvision.datasets.CIFAR10(args.data, train=False, download=True, transform=test_tf)
    kw = dict(num_workers=args.workers, pin_memory=True, persistent_workers=args.workers > 0)
    return (torch.utils.data.DataLoader(train, batch_size=args.batch_size, shuffle=True, drop_last=True, **kw),
            torch.utils.data.DataLoader(test, batch_size=512, shuffle=False, **kw))


def synthetic_batches(n_batches, bs, dev):
    x = torch.randn(bs, 3, 32, 32, device=dev)
    y = torch.randint(0, 10, (bs,), device=dev)
    for _ in range(n_batches):
        yield x, y


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--precision", choices=["fp32", "tf32", "fp16", "bf16"], default="fp32")
    ap.add_argument("--epochs", type=int, default=2)
    ap.add_argument("--batch-size", type=int, default=256)
    ap.add_argument("--workers", type=int, default=4)
    ap.add_argument("--data", default="/data")
    ap.add_argument("--synthetic", action="store_true")
    ap.add_argument("--channels-last", action="store_true")
    args = ap.parse_args()

    dev = torch.device("cuda")
    torch.backends.cudnn.benchmark = True
    torch.backends.cuda.matmul.allow_tf32 = args.precision == "tf32"
    torch.backends.cudnn.allow_tf32 = args.precision == "tf32"
    amp_dtype = {"fp16": torch.float16, "bf16": torch.bfloat16}.get(args.precision)
    if amp_dtype is torch.bfloat16 and not torch.cuda.is_bf16_supported():
        raise SystemExit("This GPU has no BF16 support (e.g. T4). Use --precision fp16.")

    model = torchvision.models.resnet18(num_classes=10)
    # CIFAR images are 32x32: use a 3x3 stem and drop the max-pool (standard CIFAR ResNet tweak)
    model.conv1 = nn.Conv2d(3, 64, 3, 1, 1, bias=False)
    model.maxpool = nn.Identity()
    model = model.to(dev)
    if args.channels_last:
        model = model.to(memory_format=torch.channels_last)

    opt = torch.optim.SGD(model.parameters(), lr=0.1, momentum=0.9, weight_decay=5e-4, nesterov=True)
    scaler = torch.amp.GradScaler("cuda", enabled=amp_dtype is torch.float16)  # loss scaling only for FP16
    loss_fn = nn.CrossEntropyLoss()
    train_loader, test_loader = get_loaders(args)
    steps_per_epoch = len(train_loader) if train_loader else 50000 // args.batch_size

    print(f"GPU: {torch.cuda.get_device_name(0)} | precision={args.precision} | batch={args.batch_size} | "
          f"workers={args.workers} | synthetic={args.synthetic}")
    torch.cuda.reset_peak_memory_stats()
    for epoch in range(args.epochs):
        model.train()
        it = synthetic_batches(steps_per_epoch, args.batch_size, dev) if args.synthetic else train_loader
        torch.cuda.synchronize()
        t0 = time.perf_counter()
        seen = 0
        for x, y in it:
            x = x.to(dev, non_blocking=True)
            y = y.to(dev, non_blocking=True)
            if args.channels_last:
                x = x.to(memory_format=torch.channels_last)
            with torch.autocast("cuda", dtype=amp_dtype, enabled=amp_dtype is not None):
                loss = loss_fn(model(x), y)
            opt.zero_grad(set_to_none=True)
            scaler.scale(loss).backward()
            scaler.step(opt)
            scaler.update()
            seen += x.size(0)
        torch.cuda.synchronize()
        dt = time.perf_counter() - t0
        msg = f"epoch {epoch + 1}: {dt:6.1f}s  {seen / dt:8.0f} img/s  loss={loss.item():.3f}"
        if epoch == 0:
            msg += "  (epoch 1 includes cuDNN autotuning warm-up)"
        print(msg)

    if test_loader is not None:
        model.eval()
        correct = total = 0
        with torch.no_grad(), torch.autocast("cuda", dtype=amp_dtype, enabled=amp_dtype is not None):
            for x, y in test_loader:
                pred = model(x.to(dev, non_blocking=True)).argmax(1)
                correct += (pred == y.to(dev)).sum().item()
                total += y.size(0)
        print(f"test accuracy: {100 * correct / total:.1f}%  (only a few epochs: the point is speed, not SOTA)")
    print(f"peak GPU memory: {torch.cuda.max_memory_allocated() / 2**30:.2f} GiB")


if __name__ == "__main__":
    main()
