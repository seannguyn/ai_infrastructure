# Lab 10: Facility Tabletop Exercises (no cloud needed)

> **Exam link:** **NCA-APC all domains** (especially D4 Installation and Commissioning, D5 O&M, D6 Safety and Communication) · NCA-AIIO 2.3, 2.6
> **Notes:** [APC notes](../nca-apc/README.md) · [Fundamentals 07 Power](../00-fundamentals/07-electrical-power-fundamentals.md), [08 Cooling](../00-fundamentals/08-cooling-thermal-fundamentals.md), [09 AI factory](../00-fundamentals/09-ai-factory-and-facilities.md)
> **Where:** pen and paper or this file · **Time:** 2–3 h · **Cost:** $0

## Why tabletop?
You can't rent a 130 kW liquid-cooled rack to practise on. Facility teams train the same way you will: **scenario walk-throughs**. Each exercise below mirrors the kind of situation NCA-APC asks about. Answer in writing first, *then* open the model answer.

> [!IMPORTANT]
> NCA-APC tests **awareness and correct behaviour**, not engineering design: knowing who does what, in what order, and when to **stop and escalate**. Many "best answer" questions are decided by **safety first → follow the procedure → communicate**.

---

## Exercise 1: Read a simplified one-line diagram

```mermaid
flowchart TB
  U["Utility feed (medium voltage)"] --> TX["Transformer MV→LV"]
  G["Standby generator"] --> ATS["Automatic Transfer Switch"]
  TX --> ATS
  ATS --> SWG["LV switchgear"]
  SWG --> UPSA["UPS A"]
  SWG --> UPSB["UPS B"]
  UPSA --> PDUA["Floor PDU / busway A"]
  UPSB --> PDUB["Floor PDU / busway B"]
  PDUA --> RA["Rack PSUs: A-side"]
  PDUB --> RB["Rack PSUs: B-side"]
  SWG --> MECH["Mechanical loads: CDUs, pumps, chillers, CRAHs"]
```

**Questions**
1. The utility fails. Describe, in order, what happens in the next ~60 seconds.
2. UPS A is taken out for maintenance. What protects the racks, and what risk has increased?
3. Why might the CDU pumps also need UPS-backed (or generator-backed) power in a liquid-cooled hall?
4. Where would you expect lockout/tagout points if a technician must work on busway A?

<details><summary>Model answer</summary>

1. The UPSs carry the IT load on battery (or flywheel/other storage) instantly with no interruption. The generator starts (typically within about 10–15 s), and the ATS transfers to the generator once voltage and frequency are stable. The UPSs then recharge from generator power. Mechanical loads may restart in sequence.
2. The B-side (UPS B → busway B → B-side PSUs) carries the full load, so redundancy is reduced (2N → N). Risk: a B-side fault now drops racks. Mitigations: a scheduled window, MOP-approved steps, stakeholders notified, no other risky work in parallel, and confirming B-side capacity can take the whole load.
3. Liquid-cooled GPUs heat up within **seconds to tens of seconds** without coolant flow. If the IT stays up on UPS but the pumps stop, GPUs throttle and shut down, and a hard thermal trip risks hardware. So cooling continuity (pumps/CDUs on UPS, plus thermal ride-through) is part of power design.
4. At the upstream breaker or switch feeding busway A (in the switchgear or the PDU), and at any tap-off boxes. Lock and tag per the site LOTO procedure, then verify absence of voltage (test before touch), done by qualified personnel only.
</details>

---

## Exercise 2: Trace the heat path and read a CDU panel

A liquid-cooled row has this CDU display:

| Reading | Value | Normal range |
|---|---|---|
| Secondary (TCS) supply temp | 38 °C | 30–35 °C |
| Secondary return temp | 52 °C | 40–48 °C |
| Secondary flow | 70% of design | 95–105% |
| Differential pressure | High | Normal |
| Primary (FWS) supply temp | 28 °C | 25–30 °C |
| Filter ΔP alarm | **ACTIVE** | Off |

**Questions**
1. Trace the heat path from a GPU die to the outdoors, naming each loop.
2. What is the most likely cause of these readings?
3. What do the GPUs in this row probably show right now?
4. What should the operator do, and what should they **not** do?

<details><summary>Model answer</summary>

1. GPU die → cold plate → **technology cooling system (TCS)**, the secondary loop → CDU heat exchanger → **facility water system (FWS)**, the primary loop → chillers and/or dry coolers/cooling towers → atmosphere. (Air-cooled parts of the servers also reject heat to room air → CRAH/CRAC → facility water.)
2. A **clogged filter/strainer** on the secondary side. High ΔP plus reduced flow means the return is hot and supply drifts up. The primary side looks normal, so the problem is in the secondary loop.
3. Rising GPU temperatures and possibly **thermal throttling** (clock event reason HW Thermal Slowdown). If it persists: XIDs or shutdowns.
4. Follow the site **alarm response procedure**. Notify facilities/the mechanical lead and the IT/cluster operations team (so they can drain or reduce load if needed). If the CDU has a redundant filter or bypass, the **qualified** technician switches to it per the MOP. **Do not** open the hydraulic loop, change setpoints, or swap a filter on a pressurised loop without the procedure, PPE and authorisation. Log the event and follow up with a root cause (why did the filter clog: commissioning flush quality, water chemistry?).
</details>

---

## Exercise 3: Alarm triage: who owns it?

Classify each alert as **Facility (power/mechanical)**, **IT/cluster ops**, or **Both**, and give the first action.

| # | Alert |
|---|---|
| a | Rack PDU B-feed: 0 A (A-feed carrying everything) |
| b | DCGM: XID 79 (GPU fallen off the bus) on one node |
| c | 12 nodes in one row report HW Thermal Slowdown at the same time |
| d | Leak detection rope triggered under rack R14 |
| e | Generator weekly test failed to start |
| f | NCCL all-reduce bandwidth halved across a pod after maintenance |

<details><summary>Model answer</summary>

| # | Owner | First action |
|---|---|---|
| a | **Both** | Facilities: check the B-feed upstream (breaker trip? busway tap-off?). IT: confirm the nodes are healthy on single feed; the redundancy loss is a risk, so raise a ticket urgently |
| b | **IT** | Drain the node (scheduler), collect logs (`nvidia-bug-report.sh`), run diagnostics, and RMA if it repeats. A single node points to a hardware/driver issue, not the facility |
| c | **Both, facility-led** | Many nodes in the same row at once suggests the cooling path (CDU, supply temperature, containment), not the GPUs. Facilities checks the cooling; IT reduces load/drains if temperatures keep rising |
| d | **Both, urgent** | Follow the leak response procedure: confirm (visual, from a safe position) and notify. The site procedure may isolate the affected rack's liquid supply and power it down in a controlled way. **Electrical safety:** don't touch wet equipment |
| e | **Facility** | Generator vendor/technician investigates; risk assessment: utility failure now relies on UPS runtime only. Inform stakeholders, and consider deferring risky work |
| f | **IT (network), maybe Both** | Check the cabling/optics touched during maintenance, switch port errors, and fabric manager/UFM logs. Run NCCL tests to localise. A facility link exists only if the maintenance was physical (e.g. cables disturbed in a rack move) |
</details>

---

## Exercise 4: Commissioning go/no-go

A new liquid-cooled GPU hall (NVL72-class racks) is in **Level 5 integrated systems testing (IST)**. Today's results:

1. Full-load heat load banks + IT burn-in: all racks reached design load. ✅
2. Utility failure simulation (pull the utility): UPS held, generator started in 9 s, ATS transferred. ✅
3. **CDU failover test:** primary CDU tripped, standby CDU took over, but secondary supply temperature overshot the design limit for 90 s and 6 racks throttled. ⚠️
4. Leak detection test: 3 of 40 sensors didn't alarm at the BMS. ❌
5. Documentation: as-built drawings for electrical are complete; mechanical as-builts are "to follow". ⚠️

**Question:** Go or no-go for handing the hall to operations? Justify, and list what must happen next.

<details><summary>Model answer</summary>

**No-go** (or at most a *conditional* handover with formally accepted risks, which is a decision for the owner and stakeholders, not the technician).
- **Item 4 is a blocker:** life-safety and asset-protection systems must be 100% functional. Fix, retest and document.
- **Item 3:** the redundancy design works, but the transient is outside spec. Root-cause it (controls tuning, valve response, standby CDU pre-start), then **retest** under load.
- **Item 5:** operations can't safely maintain systems without accurate as-builts, so make them a handover requirement.
- Process: log the findings as **issues** in the commissioning issues log, assign owners, retest, update the commissioning report, then sign off with the commissioning agent, owner and operations.

Commissioning levels (common industry model): **L1** factory acceptance (FAT) → **L2** site delivery/inspection → **L3** installation and pre-functional checks / start-up → **L4** functional performance tests per system → **L5** integrated systems test (everything together, failure scenarios).
</details>

---

## Exercise 5: Shift handover and incident report

At 02:10, a technician replacing a failed rack fan wall accidentally knocked a busway tap-off. Rack R22's B-side lost power. The A-side carried the load and there was no outage. They reset the tap-off breaker at 02:25 without telling anyone. Day shift found unexplained alarms in the BMS log.

**Questions**
1. What went wrong, beyond the knocked tap-off?
2. Write a 6-line incident summary using the structure below.
3. What preventive actions would you propose?

<details><summary>Model answer</summary>

1. The real failures are **communication and procedure**: no immediate notification, an unauthorised reset of electrical equipment (and possibly outside the technician's qualified scope), no logging, and no handover. The redundancy loss went unnoticed for 15 minutes. If the A-side had failed then, R22 would have dropped.
2. Incident summary:
   - **What:** loss of B-side power to rack R22 (redundancy loss, no IT outage)
   - **When:** 02:10–02:25, detected by day shift at 07:30 from the BMS logs
   - **Where:** hall 2, row C, rack R22, busway B tap-off
   - **Impact:** 15 min single-corded operation, no customer impact
   - **Cause:** physical contact with the tap-off during fan-wall replacement, then an unreported reset
   - **Actions:** inspect the tap-off (qualified electrician), confirm breaker condition, review the work procedure, and brief the team
3. Physical guards or clearances around tap-offs. The MOP should include "identify nearby live equipment". A **stop-and-notify** rule for any unexpected event. Escalation contacts on every work order. Handover checklist sign-off. Make sure only qualified persons operate electrical devices.
</details>

---

## Exercise 6: Write a mini MOP

Write a **Method of Procedure** for: *"Replace a secondary-loop filter cartridge on CDU-3 (N+1 CDU configuration) during production."*

Use the template below, then compare it with the model answer.

```text
MOP title / ID / revision:
Scope and systems affected:
Risk assessment (what could go wrong, impact, mitigation):
Prerequisites (approvals, notifications, spares, tools, PPE, qualified staff):
Pre-checks (redundancy status, alarms, readings recorded):
Step-by-step procedure (with hold points / verification):
Back-out (rollback) plan:
Post-checks and return to normal:
Communication plan (who is told, when):
Sign-offs:
```

<details><summary>Model answer (outline)</summary>

- **Scope:** CDU-3 secondary filter only; racks fed by row D. **Risk:** loss of flow → GPU throttling; leaks; spillage of coolant (chemical exposure). **Mitigation:** confirm the redundant CDU(s) carry the load, IT ops on standby to reduce load, spill kit, drip trays.
- **Prerequisites:** approved change ticket; work window agreed with IT/cluster ops; vendor procedure; correct filter part; PPE (gloves, eye protection); two-person rule if the site requires it; LOTO for any powered components (pump motor) per the site procedure.
- **Pre-checks:** record supply/return temperatures, flow and ΔP; confirm no active alarms; confirm the standby CDU is healthy; notify the BMS/NOC to expect alarms.
- **Steps:** place CDU-3 in maintenance mode per the vendor procedure → verify load transferred (flow and temperatures stable on the other CDUs: **hold point**) → isolate the filter housing valves → depressurise and drain into a container → replace the cartridge and inspect the seals → refill/bleed air → open the valves slowly → check for leaks (**hold point**) → return CDU-3 to service → verify flow and ΔP are normal.
- **Back-out:** if the load doesn't transfer cleanly, or temperatures climb past the agreed threshold, **stop**, restore CDU-3 to service with the old filter, and escalate.
- **Post-checks:** 30 min observation; readings recorded; alarms cleared; waste coolant disposed of per its SDS.
- **Communication:** before (change notice), during (start/hold points/finish to the NOC), after (closure note). **Sign-offs:** technician, supervisor, operations.
</details>

---

## Self-check: am I APC-ready?
- [ ] I can explain the power path from utility to GPU and say where redundancy lives.
- [ ] I can explain the heat path from die to atmosphere and name the TCS/FWS loops.
- [ ] I know the commissioning levels L1–L5 and why IST matters.
- [ ] I know when to **stop work**, who to notify, and why unqualified people never operate electrical gear.
- [ ] I can tell a facility-caused alarm pattern (many nodes, one row) from an IT one (single node).
- [ ] I can outline a MOP, a handover and an incident report.

## Lab notes
*Your own answers before you looked at the model answers. Where did you differ, and why?*
