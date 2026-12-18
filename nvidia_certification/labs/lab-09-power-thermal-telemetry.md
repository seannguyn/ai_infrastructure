# Lab 09: Power and Thermal: From One GPU to a Facility

> **Exam link:** NCA-AIIO 2.3 (power and cooling) · NCA-APC D1 (AI factory), D2 (power), D3 (cooling), D5 (operations) · **Fundamentals:** [07 Power](../00-fundamentals/07-electrical-power-fundamentals.md), [08 Cooling](../00-fundamentals/08-cooling-thermal-fundamentals.md), [09 AI factory](../00-fundamentals/09-ai-factory-and-facilities.md)
> **Where:** Part A on AWS `g6.xlarge` (optionally Nebius H100) · Part B on your Mac · **Time:** ~1 h · **Cost:** ~$1–5

## Goal
Connect what a GPU does to what the building must supply:
- **Part A:** see live power and thermal behaviour, throttling, and the performance-per-watt trade-off of power capping.
- **Part B:** scale one GPU's watts to a rack and a facility: PUE, heat rejection, and liquid flow.

---

## Part A: GPU power and thermal telemetry

### A1. Launch and baseline
```bash
INSTANCE_TYPE=g6.xlarge MAX_HOURS=2 ./gpu-up.sh                   # labs/00-setup/aws
```
On the VM:
```bash
bash ~/scripts/vm-bootstrap.sh && export NGC_PYTORCH=nvcr.io/nvidia/pytorch:25.01-py3
nvidia-smi -q -d POWER                 # current draw, limits: default / enforced / min / max
nvidia-smi -q -d TEMPERATURE           # current, slowdown and shutdown thresholds
nvidia-smi -q -d PERFORMANCE           # clock event reasons (idle, power cap, thermal, ...)
```
Fill in the GPU's power and temperature limits:

| Item | Value |
|---|---|
| Default power limit | |
| Min / max settable power limit | |
| GPU slowdown temperature | |
| GPU shutdown temperature | |

### A2. Load: watch power, clocks and temperature
Window 2:
```bash
nvidia-smi --query-gpu=timestamp,power.draw,temperature.gpu,clocks.sm,clocks.mem,clocks_event_reasons.active --format=csv -l 1
```
Window 1:
```bash
docker run --rm --gpus all -v ~/scripts:/s $NGC_PYTORCH python /s/matmul_bench.py --duration 120
```
Watch:
1. Power jumps from idle (~15–20 W on L4) to the cap (72 W).
2. Temperature rises over a minute or two.
3. SM clocks *drop slightly* once the power cap is reached. That's `SW Power Cap` in the clock event reasons.

> [!NOTE]
> **What this teaches:** a GPU at full load runs **at its power limit**, not at max clocks. Its clocks float to stay inside the power and thermal envelope. That's why **power delivery and cooling directly determine AI performance**: a hot or power-starved GPU throttles. In a facility, many GPUs moving from idle to full load together create the **large, fast load swings** that AI factories must design power for (UPS, generators, and grid interaction: APC D2).

### A3. Power-cap sweep: performance per watt
```bash
sudo -E bash ~/scripts/power_sweep.sh 0
```
The script tries 100% / 85% / 70% / 55% of the default limit. **Many cloud VMs block power-limit changes.** If yours does, the script runs one pass at the default limit and says so. Nebius H100 or bare metal are more likely to allow it.

| Limit (W) | Avg power (W) | TFLOPS | TFLOPS/W |
|---|---|---|---|
| 100% | | | |
| 85% | | | |
| 70% | | | |
| 55% | | | |

> [!NOTE]
> **What this teaches:** performance falls **slower** than power, so moderate capping often *improves* perf/W. Operators use power capping (and features like NVIDIA's workload power profiles, and Mission Control / DSX power management at facility scale) to fit more GPUs into a fixed power budget. The trade-off: each job runs a bit slower.

### A4. Teardown Part A
```bash
exit; cd labs/00-setup/aws && ./gpu-down.sh && ./gpu-status.sh
```

---

## Part B: Scale it to a facility (on your Mac)
```bash
cd labs/scripts
python3 facility_calc.py --preset hgx-h100 --racks 32
python3 facility_calc.py --preset gb200-nvl72 --racks 8
python3 facility_calc.py --preset gb200-nvl72 --racks 8 --pue 1.5
python3 facility_calc.py --preset hgx-h100 --racks 32 --servers-per-rack 8      # what if we pack denser on air?
python3 facility_calc.py --preset gb200-nvl72 --racks 8 --water-dt 5
```

Answer from the outputs:
1. How many kW is one NVL72 rack, compared with a traditional enterprise rack (~5–10 kW)?
2. What happens to facility power (and annual energy cost) when PUE goes from 1.15 to 1.5 for the same IT load?
3. Why does halving the liquid ΔT (10 K → 5 K) **double** the required flow? What does that mean for pumps and pipe sizes?
4. Why does the calculator warn when air-cooled racks go above ~40 kW?

<details><summary>Answers</summary>

1. ~120–132 kW: roughly 10–25× a traditional rack. That's the core reason AI factories need direct-to-chip liquid cooling, higher-voltage/higher-capacity power distribution, and reinforced floors.
2. Facility power scales with PUE: 1.5 / 1.15 ≈ 30% more total power for the same compute. All that extra power goes to cooling and losses, not GPUs. At MW scale, that's millions per year, and it's grid capacity you can't use for GPUs.
3. Heat carried = flow × specific heat × ΔT. For a fixed heat load, flow ∝ 1/ΔT. Lower ΔT means more flow: bigger pumps, pipes and CDUs, and more pump energy. Higher ΔT (warmer return water) also helps heat reuse and free cooling.
4. Air has ~3,500× lower volumetric heat capacity than water. Above roughly 30–40 kW per rack, the airflow needed becomes impractical (fan power, noise, hot spots, containment limits). Rear-door heat exchangers bridge the gap; DLC solves it.
</details>

> [!TIP]
> The NCA-APC exam has **no calculations**. But understanding *why* the numbers look like this makes the awareness questions easy: "why liquid", "why PUE matters", "why ramp rates matter", "why commissioning tests at full load".

## Challenge questions
1. A GPU shows `SW Power Cap` as a clock event reason. Is that a fault?
2. Name three facility-side causes of `HW Thermal Slowdown` across a whole row of racks.
3. Why do AI facilities care about load ramp rate (how fast power changes), not just peak power?

<details><summary>Answers</summary>

1. No. It's normal at full load: the GPU is holding its power limit. Investigate only if the limit is set lower than intended or performance is unexpectedly low.
2. A CDU/pump fault or low flow, supply water temperature too high (chiller or dry-cooler issue), a blocked filter or strainer, an air-side containment failure, a CRAH failure, or a wrong setpoint after maintenance.
3. Synchronous training makes thousands of GPUs ramp together (step start/stop, checkpoint pauses). Fast large swings stress UPS, generators and grid agreements, and can cause voltage/frequency issues. Hence energy storage buffering, power smoothing and coordinated power management.
</details>

## Lab notes
*Your telemetry observations, the sweep table (or the "blocked" message), and the facility numbers that surprised you most.*
