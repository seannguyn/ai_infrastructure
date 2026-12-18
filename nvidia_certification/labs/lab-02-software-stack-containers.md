# Lab 02: The Software Stack: Driver, CUDA, Container Toolkit, NGC

> **Exam link:** NCA-AIIO 1.1 (NVIDIA software stack), 1.7 (AI software and tools) · **Fundamentals:** [04 Software stack](../00-fundamentals/04-nvidia-software-stack.md), [10 Linux and containers](../00-fundamentals/10-linux-containers-orchestration.md)
> **Where:** AWS `g6.xlarge` · **Time:** ~1 h · **Cost:** ~$1

## Goal
Take the stack apart layer by layer: **driver → CUDA → libraries → container toolkit → NGC container → framework**. Then break it on purpose so you recognise the failures in real life.

```mermaid
flowchart TB
  A["Framework: PyTorch / TensorRT / Triton / NIM"] --> B["CUDA-X libraries: cuBLAS, cuDNN, NCCL, TensorRT"]
  B --> C["CUDA runtime (inside the container)"]
  C --> D["NVIDIA Container Toolkit (injects driver libs + /dev/nvidia*)"]
  D --> E["NVIDIA kernel driver (on the host)"]
  E --> F["GPU hardware"]
```

## 1. Launch
Same as [Lab 01](lab-01-gpu-first-contact.md#1-launch): `INSTANCE_TYPE=g6.xlarge ./gpu-up.sh`, copy `scripts/`, run `vm-bootstrap.sh`.

## 2. The host layer: the driver
```bash
cat /proc/driver/nvidia/version            # kernel module version
lsmod | grep nvidia                        # nvidia, nvidia_uvm, nvidia_modeset (nvidia_drm)...
ls -l /dev/nvidia*                         # device files that containers will need
systemctl status nvidia-persistenced --no-pager || true
nvidia-smi | head -4                       # "CUDA Version" = the max CUDA this driver supports
ls -d /usr/local/cuda* 2>/dev/null; which nvcc || echo "no CUDA toolkit on host (normal with containers)"
```
> [!NOTE]
> **What this teaches:** the **driver is the only thing that must live on the host.** The CUDA *toolkit* (nvcc, libraries) can live inside each container. That's how one server runs jobs built against different CUDA versions.

## 3. The container layer: NVIDIA Container Toolkit
```bash
cat /etc/docker/daemon.json                # 'nvidia' runtime registered by nvidia-ctk
docker run --rm ubuntu:22.04 nvidia-smi    # FAILS: no GPU without --gpus
docker run --rm --gpus all ubuntu:22.04 nvidia-smi     # works: the toolkit injected the driver + devices
docker run --rm --gpus all ubuntu:22.04 bash -c "ls /dev/nvidia*; mount | grep -i nvidia | head"
docker run --rm --gpus '"device=0"' ubuntu:22.04 nvidia-smi -L    # pick specific GPUs by index or UUID
```
The plain `ubuntu` image has no NVIDIA software inside. `nvidia-smi` appeared because the toolkit **mounted the host driver's user-space libraries and binaries into the container** at start time.

> [!TIP]
> **CDI (Container Device Interface)** is the newer, runtime-neutral way to describe GPUs to containers. It's what Kubernetes and Podman increasingly use:
> ```bash
> sudo nvidia-ctk cdi generate --output=/etc/cdi/nvidia.yaml
> nvidia-ctk cdi list
> docker run --rm --device nvidia.com/gpu=all ubuntu:22.04 nvidia-smi -L   # needs Docker with CDI enabled (25+)
> ```

## 4. Driver vs CUDA compatibility: break it on purpose
```bash
nvidia-smi | grep "CUDA Version"            # note it, e.g. 12.8 or 13.0
# A CUDA base image OLDER than the driver's CUDA: works (backward compatibility)
docker run --rm --gpus all nvidia/cuda:12.4.1-base-ubuntu22.04 nvidia-smi -L
# A CUDA base image NEWER than the driver's CUDA: pick a tag above your driver's version
# from https://hub.docker.com/r/nvidia/cuda/tags (e.g. 13.x if your driver shows 12.x)
docker run --rm --gpus all nvidia/cuda:<newer-than-driver>-base-ubuntu24.04 nvidia-smi -L
```
Expected for the second run: `nvidia-container-cli: requirement error: unsatisfied condition: cuda>=13.x, please update your driver`.

> [!NOTE]
> **What this teaches:**
> - **Backward compatibility:** a newer driver runs older CUDA apps, always.
> - **Minor-version compatibility:** within one CUDA major version (e.g. 12.x), apps usually run on any 12.x driver, with some feature limits.
> - **Forward compatibility:** data-center GPUs can run a *newer* CUDA on an older driver with the `cuda-compat` package. Typical use: an LTS driver on a cluster that you can't upgrade quickly.
> - The container image declares a requirement (`NVIDIA_REQUIRE_CUDA`), and the toolkit checks it before the container starts. That is where the error came from.

## 5. NGC: what's inside an enterprise container
```bash
docker run --rm --gpus all --ipc=host $NGC_PYTORCH bash -c '
  cat /etc/os-release | head -2
  echo "CUDA toolkit:"; nvcc --version | tail -2
  python -c "import torch;print(\"torch\",torch.__version__,\"| cuda\",torch.version.cuda,\"| cudnn\",torch.backends.cudnn.version(),\"| nccl\",torch.cuda.nccl.version())"
  pip list 2>/dev/null | grep -i -E "^(torch|tensorrt|transformer-engine|apex|nvidia-dali)" '
docker image ls | grep nvcr.io
docker image inspect $NGC_PYTORCH --format '{{range .Config.Env}}{{println .}}{{end}}' | grep -E "CUDA|NVIDIA|PYTORCH"
```
Browse the [NGC Catalog](https://catalog.ngc.nvidia.com/): containers, pre-trained models, Helm charts and resources. Look at the PyTorch container's release notes and find the release's **driver requirement** and **supported GPUs**.

> [!NOTE]
> **What this teaches** (AIIO 1.7): NGC containers are **monthly, tested bundles** (YY.MM tags) of CUDA + cuDNN + NCCL + framework, tuned for NVIDIA GPUs. That saves weeks of "dependency hell", and it's why NVIDIA AI Enterprise builds on them, adding support, security patching and production branches. Public NGC images pull without login. NIM and some enterprise images need an NGC API key.

## 6. (Optional) One-line tour of the rest of the stack
| Layer | Try | Exam point |
|---|---|---|
| cuBLAS / Tensor Cores | Lab 01 matmul | Libraries hide the hardware |
| NCCL | Lab 07 | Multi-GPU collectives |
| TensorRT | `trtexec --help` in an `nvcr.io/nvidia/tensorrt` container | Inference optimiser (fusion, precision, kernel autotune) |
| Triton / NIM / vLLM | Lab 03 | Serving |
| DCGM | Lab 04 | Monitoring and health |
| GPU Operator | Lab 05 | Automating the stack on Kubernetes |

## Challenge questions
1. Which single component must match the kernel on every GPU node, and which components can differ per job?
2. A user's container fails with `unsatisfied condition: cuda>=12.9`. Give two fixes, and say which one an ops team prefers in production.
3. Why does `docker run ubuntu nvidia-smi` work with `--gpus all` even though the image contains no NVIDIA software?
4. What does NVIDIA AI Enterprise add on top of free NGC containers?

<details><summary>Answers</summary>

1. The kernel driver (host). The CUDA toolkit, libraries and frameworks live in containers and can differ per job.
2. (a) Upgrade the host driver to a branch that supports that CUDA, or (b) install the forward-compatibility package (data-center GPUs only), or (c) use an older container. In production, prefer a planned driver upgrade on a validated branch (or forward compat when upgrades are slow). Never use `NVIDIA_DISABLE_REQUIRE=1` in production.
3. The Container Toolkit mounts the host driver's user-space libraries, `nvidia-smi` and the `/dev/nvidia*` device nodes into the container at start time.
4. Enterprise support and SLAs, security patching (CVE scans), long-term production branches, certified systems, and enterprise tools: NIM, Base Command Manager features, and vGPU drivers in some editions.
</details>

## Teardown
```bash
cd labs/00-setup/aws && ./gpu-down.sh && ./gpu-status.sh
```

## Lab notes
*Driver version, CUDA version and the exact error message you saw in step 4.*
