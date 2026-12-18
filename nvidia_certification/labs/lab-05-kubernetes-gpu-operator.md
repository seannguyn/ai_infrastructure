# Lab 05: Kubernetes + NVIDIA GPU Operator + Time-Slicing

> **Exam link:** NCA-AIIO 3.2 (orchestration), 3.4 (virtualization and sharing) · **Notes:** [AIIO 3.2](../nca-aiio/03-ai-operations/02-orchestration-and-scheduling.md), [AIIO 3.4](../nca-aiio/03-ai-operations/04-virtualization.md), [Fundamentals 10](../00-fundamentals/10-linux-containers-orchestration.md)
> **Where:** AWS `g6.xlarge` with single-node **k3s** (or Nebius Managed Kubernetes, see the end) · **Time:** ~1.5 h · **Cost:** ~$2

## Goal
See how Kubernetes "learns" about GPUs:
- **GPU Operator → device plugin** advertises `nvidia.com/gpu`.
- **Pods request GPUs**, and the scheduler places them.
- **Time-slicing** oversubscribes one GPU.
- Compare that with what MIG would give you.

```mermaid
flowchart TB
  subgraph Node["GPU node"]
    DRV["Driver + Container Toolkit (host, pre-installed)"]
    subgraph GO["GPU Operator (pods)"]
      NFD["Node Feature Discovery: labels the node"]
      GFD["GPU Feature Discovery: GPU model labels"]
      DP["Device plugin: advertises nvidia.com/gpu"]
      EXP["DCGM exporter: metrics"]
      VAL["Validator"]
    end
  end
  API["kube-apiserver / scheduler"] <--> DP
  POD["Pod: limits nvidia.com/gpu: 1"] --> API
```

## 1. Launch and prepare
```bash
INSTANCE_TYPE=g6.xlarge MAX_HOURS=3 ./gpu-up.sh                  # labs/00-setup/aws
```
On the VM:
```bash
bash ~/scripts/vm-bootstrap.sh            # driver + nvidia-container-toolkit MUST exist before k3s starts
```

## 2. Install k3s + GPU Operator
```bash
bash ~/scripts/k8s/setup-k3s-gpu.sh
```
What the script does, so you can explain it:
1. Writes `/etc/rancher/k3s/config.yaml` with `default-runtime: nvidia`. k3s **auto-detects** the NVIDIA container runtime at start-up and creates a `RuntimeClass` called `nvidia`.
2. Installs k3s and checks that `nvidia` appears in k3s's containerd config.
3. Installs Helm, then the **GPU Operator** with `driver.enabled=false` and `toolkit.enabled=false`, because the host already has both. On bare metal the Operator can install the driver and toolkit itself, as containers.

Verify:
```bash
source ~/.bashrc                                     # picks up KUBECONFIG
kubectl get pods -n gpu-operator                     # all Running/Completed (takes 2–5 min)
kubectl get node -o json | jq '.items[0].status.allocatable'          # "nvidia.com/gpu": "1"
kubectl get node --show-labels | tr ',' '\n' | grep nvidia.com | head -20   # labels from GPU Feature Discovery
```

## 3. Schedule a GPU pod
```bash
kubectl apply -f ~/scripts/k8s/gpu-test-pod.yaml
kubectl get pod gpu-test -w                          # Ctrl-C once Completed
kubectl logs gpu-test
```

## 4. Contention: four pods, one GPU
```bash
kubectl apply -f ~/scripts/k8s/gpu-burst-deployment.yaml
kubectl get pods -l app=gpu-burst                    # 1 Running, 3 Pending
kubectl describe pod -l app=gpu-burst | grep -A3 Events | grep -i insufficient
```
You'll see `Insufficient nvidia.com/gpu`. By default, a GPU is an **integer, non-shareable** resource: one pod gets the whole GPU.

## 5. Turn on time-slicing
```bash
kubectl apply -f ~/scripts/k8s/time-slicing-config.yaml
kubectl patch clusterpolicies.nvidia.com/cluster-policy -n gpu-operator --type merge \
  -p '{"spec": {"devicePlugin": {"config": {"name": "time-slicing-config-all", "default": "any"}}}}'
sleep 60
kubectl get node -o json | jq '.items[0].status.allocatable["nvidia.com/gpu"]'   # now "4"
kubectl get node --show-labels | tr ',' '\n' | grep -E "nvidia.com/gpu.(replicas|product)"
kubectl rollout restart deployment gpu-burst && sleep 20
kubectl get pods -l app=gpu-burst                    # all 4 Running
kubectl exec deploy/gpu-burst -- nvidia-smi          # each pod sees the SAME whole GPU
```

> [!IMPORTANT]
> **What this teaches** (AIIO 3.4, a common exam topic):
>
> | | Time-slicing | MIG | vGPU | MPS |
> |---|---|---|---|---|
> | Isolation | **None**: shared memory, a fault in one pod can hit others | **Hardware**: dedicated SMs, memory, cache | VM-level (hypervisor) | Weak, cooperative processes |
> | Memory limit per tenant | No | Yes | Yes | Optional |
> | GPUs | Any | A100/H100/B200-class (and A30) | Licensed, supported GPUs | Volta+ |
> | Good for | Dev/test, notebooks, light inference | Multi-tenant production, predictable QoS | VDI and VMs | Many small cooperative processes |
>
> Time-slicing just **lies to the scheduler** ("this GPU = 4 GPUs"). The GPU switches between contexts, so each pod gets a fraction of the time.

## 6. Look at the Operator's other pieces
```bash
kubectl get ds -n gpu-operator
kubectl -n gpu-operator logs ds/nvidia-device-plugin-daemonset --tail=20
kubectl get clusterpolicy cluster-policy -o yaml | less       # one CR controls the whole GPU stack
```

## If it fails
| Symptom | Check |
|---|---|
| `allocatable` has no `nvidia.com/gpu` | `kubectl -n gpu-operator logs ds/nvidia-device-plugin-daemonset`. Usually the pod can't see the driver: check `sudo grep nvidia /var/lib/rancher/k3s/agent/etc/containerd/config.toml` and `kubectl get runtimeclass` |
| Toolkit missing when k3s started | Install the toolkit, then `sudo systemctl restart k3s` (k3s re-detects runtimes at start-up) |
| Operator validator pods crash | `kubectl describe pod -n gpu-operator <pod>`. As a fallback, remove the Operator (`helm uninstall gpu-operator -n gpu-operator`) and install just the device plugin: `helm repo add nvdp https://nvidia.github.io/k8s-device-plugin && helm install nvdp nvdp/nvidia-device-plugin -n nvidia-device-plugin --create-namespace --set runtimeClassName=nvidia` |
| Time-slicing count not updating | `kubectl rollout restart -n gpu-operator daemonset/nvidia-device-plugin-daemonset` (the Operator doesn't watch ConfigMap edits) |

## Option: Nebius Managed Kubernetes
Nebius mk8s GPU node groups come with the driver and toolkit preinstalled. You can install the GPU Operator (or Nebius's marketplace app) the same way, then repeat steps 3–5. See [00-setup/nebius/README.md](00-setup/nebius/README.md#5-managed-kubernetes-optional-for-lab-05). It costs more (H100-class nodes), so plan to finish in under an hour.

## Challenge questions
1. What does the device plugin do, and what would happen to GPU pods without it?
2. Why do Operator-managed nodes often run without the driver installed on the host?
3. Four pods share one GPU via time-slicing, and one pod allocates all the GPU memory. What happens to the others? How would MIG change that?
4. Which Kubernetes object did you change to enable time-slicing cluster-wide, and why did the device plugin need a restart?

<details><summary>Answers</summary>

1. It discovers GPUs on the node, advertises them to the kubelet as the extended resource `nvidia.com/gpu`, and on allocation tells the runtime which device(s) to give the container. Without it, the scheduler doesn't know GPUs exist, so GPU pods stay Pending.
2. The Operator can deploy the driver *as a container* (driver DaemonSet). That gives version-controlled upgrades, the same OS image everywhere, and no host package drift.
3. The others get out-of-memory errors (no memory isolation). With MIG, each instance has its own fixed memory slice, so one tenant can't take another's memory.
4. The `ClusterPolicy` (pointing `devicePlugin.config` at the ConfigMap). The plugin reads its config at start-up, so a restart picks up changes.
</details>

## Teardown
```bash
kubectl delete -f ~/scripts/k8s/gpu-burst-deployment.yaml --ignore-not-found
exit
cd labs/00-setup/aws && ./gpu-down.sh && ./gpu-status.sh      # terminating the VM removes k3s too
```

## Lab notes
*What `allocatable` showed before and after time-slicing, plus anything that needed troubleshooting.*
