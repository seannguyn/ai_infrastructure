# APC D4 · Installation, Integration & Commissioning Awareness (21%, the largest domain)

> **Lab:** 🧪 [Lab 10 Ex 4 – Go/no-go readiness review](../labs/lab-10-facility-tabletop-exercises.md)
> **Official reading:** ASHRAE AI Data Center Framework *Commissioning & Performance Validation* · DGX SuperPOD *White Space Infrastructure* · Mission Control *BMS integration*

## Objectives (paraphrased)
1. Identify cross-trade coordination points: routes, supports, clearances, access, containment, drainage, labelling, cleanliness, sensors, sequence of work.
2. Recognise readiness prerequisites before equipment is **energised, filled, started, tested or handed over**.
3. Explain the beginner-level purpose of **visual inspection, prefunctional checks, functional tests and integrated testing**.
4. Identify **objective evidence** that work is complete or incomplete.
5. Recognise the purpose of **point naming, sensors, alarms, controls visibility and communication paths** before handover.
6. Choose the right response when a prerequisite, document, test result, label, owner or approval is **missing**.

---

## 1 · Cross-trade coordination points

In an AI hall, electrical, mechanical (liquid), controls, network and IT work all converge on the same racks. Most installation problems are **interface problems between trades**.

| Coordination point | What can go wrong | Good practice |
|---|---|---|
| **Routes** | Busway, coolant pipes, cable trays and fibre all want the same overhead space; clashes are found on site | Coordinated drawings / 3D model (BIM) clash detection; agreed layers (e.g. power above, fibre below, liquid lowest with drip protection) |
| **Supports** | Unsupported pipes or busway; hangers overloaded; one trade fixes to another's support | Engineered supports per trade; spacing per spec; seismic bracing where required |
| **Clearances** | Panels blocked; no room to open CDU doors or pull trays; hot-aisle doors obstructed | Keep **working clearances** in front of electrical equipment and service access for CDUs and racks |
| **Access** | Delivery path too small for 1.4 t racks; no lift capacity; blocked maintenance routes | Survey the route: doors, ramps, floor loading, lifts, staging |
| **Containment** | Containment panels clash with sprinklers, pipes or cable trays; gaps let hot air recirculate | Coordinate containment with fire protection and overhead services; blanking panels |
| **Drainage** | No drain or drip tray where liquid could leak; drains blocked by construction debris | Drip trays under manifolds and CDUs; drains tested; leak sensors placed at low points |
| **Labelling** | Unlabelled circuits, pipes, valves or cables → errors during commissioning and operations | Labelling standard: circuit IDs, A/B side, pipe fluid + flow direction, valve tags, rack and port IDs |
| **Cleanliness** | Dust in IT gear; debris in pipes; dirty fibre connectors | Clean-room protocols for white space, pipe flushing and filtration, fibre inspect-and-clean |
| **Sensors** | Sensors missing, in the wrong place or mis-wired; leak rope not under the manifold | Sensor locations on drawings; point-to-point checkout |
| **Sequence of work** | Racks installed before overhead work finishes (dust, damage risk); IT connected before the loop is flushed; power energised before inspection | An agreed **sequence**: structure → overhead services → pressure test → flush → fill → electrical inspection/test → energise → controls → IT install → integrated testing |

## 2 · Readiness prerequisites (before each milestone)

| Before you… | Prerequisites (examples) |
|---|---|
| **Energise** (electrical) | Installation inspected; insulation resistance (megger) and continuity tests passed; **torque checks recorded** (torque marks); labels and arc-flash labels in place; covers fitted; **all LOTO removed by their owners**; **permits closed or issued**; area clear of people and tools; approvals obtained; communication to affected parties |
| **Fill** (liquid loop) | **Pressure test passed and recorded**; loop **flushed** and cleanliness verified; correct coolant with **water-quality test** results; **leak detection active and tested**; drip trays and drains in place; valve positions verified against the procedure; vents ready for air removal; spill kit on hand |
| **Start** (pumps, CDUs, chillers) | Fill complete and air purged; electrical supply verified; controls wired and configured; **OEM start-up procedure** available and OEM present if required; alarms and safeties functional; rotation direction checked |
| **Test** | Approved test script; instruments **calibrated**; test prerequisites met (previous level passed); load banks if needed; witnesses (CxA, owner) present; safety plan |
| **Hand over** | Functional and integrated tests passed; **punch list** closed or formally accepted; as-built drawings; O&M manuals; training delivered; spare parts; warranties; final BMS/EPMS points live; sign-offs |

## 3 · The commissioning journey

Commissioning (Cx) is the quality-oriented process of **verifying that systems are installed, function and perform as designed and as the owner requires**. An independent **commissioning agent (CxA)** usually leads it.

```mermaid
flowchart LR
  L1["L1 · Factory testing<br/>FAT / FWT at the manufacturer"] --> L2["L2 · Delivery & visual inspection<br/>receipt, damage, correct model"]
  L2 --> L3["L3 · Installation verification /<br/>prefunctional checks & start-up"]
  L3 --> L4["L4 · Functional performance tests<br/>each system in all modes"]
  L4 --> L5["L5 · Integrated systems testing (IST)<br/>everything together, failure scenarios"]
  L5 --> HO[Handover to operations]
```

| Stage | Beginner-level purpose | Examples |
|---|---|---|
| **Visual inspection** | Confirm it's the right equipment, installed correctly, undamaged, labelled, clean | Check nameplates against the submittals; damage; supports; labels; clearances |
| **Prefunctional checks** (installation verification, "L3") | Confirm everything is **ready to operate** before running it | Terminations torqued, pipes pressure-tested, sensors installed and wired, rotation, **point-to-point controls checks** |
| **Functional tests** ("L4") | Prove **each system** works in all its modes and sequences | CDU pump changeover on failure, UPS transfer to battery and bypass, alarm thresholds trigger correctly |
| **Integrated systems testing** ("L5", IST) | Prove **all systems work together**, including failure scenarios, often under **load banks** that simulate IT heat and power | Simulated utility failure: UPS ride-through → generator start → ATS transfer → cooling stays stable → alarms reach the BMS and Mission Control |

**Key documents:**
- **OPR** (Owner's Project Requirements): what the owner needs.
- **BOD** (Basis of Design): how the design meets the OPR.
- **Cx plan:** who does what and when.
- **Test scripts.**
- **Issues/deficiency log.**
- **Cx report.**

## 4 · Objective evidence of completion

**If it isn't documented, it isn't done.** Evidence must be **specific, dated, attributable and verifiable**.

| Evidence type | Shows completion when… | Shows **incompletion** when… |
|---|---|---|
| **Checklists** | Every item ticked, **signed and dated** by the responsible person | Blank items, no signature, "TBC" |
| **Readings** | Recorded values are within stated limits, with units, instrument and time | No units, out-of-range values, no instrument ID |
| **Labels** | Present, correct and matching the drawings | Missing, handwritten temporary labels, mismatched IDs |
| **Photos** | Show the work (e.g. torque marks, supports) **before it's concealed** | No photos of concealed work |
| **Test records** | Pressure-test charts, megger results, FPT sheets signed by witnesses | Failed or partial results, missing witness |
| **Deficiency (punch) log** | Items closed with evidence and verifier | Open items without an owner or due date |
| **Approvals** | Sign-off by the authorised party (CxA, owner, AHJ) | Verbal "it's fine" only |
| **Calibration certificates** | Test instruments in calibration | Expired calibration → results invalid |
| **As-built drawings** | Updated with field changes (red-lines incorporated) | Design drawings that don't match the field |

🎯 "The contractor said it's done" is **not** objective evidence.

## 5 · Controls visibility before handover

| Element | Why it matters |
|---|---|
| **Point naming** | A consistent naming convention (e.g. `DH2.CDU-C2.TCS.SUP.TEMP`) lets operators know exactly **what and where** a point is. Bad names cause wrong responses |
| **Sensors** | Must be installed in the right place, calibrated and reading plausibly (a "0 °C" hot-aisle sensor is wrong) |
| **Alarms** | Thresholds set per design. **Tested end to end**: trigger at the device → seen at the BMS → notification delivered to the right people |
| **Controls visibility** | Every important device appears on BMS/EPMS/DCIM graphics with live status and trends |
| **Communication paths** | Networks (BACnet, Modbus, SNMP, Redfish) between devices, controllers, BMS, DCIM and **IT systems (e.g. Mission Control leak integration)** work and are documented. Escalation paths (who gets paged) are defined |

**Point-to-point checkout:** for each point, physically stimulate or verify the device (e.g. wet a leak sensor, simulate a temperature) and confirm the BMS shows the right value and alarm under the right name.

## 6 · When something is missing: the right response

| Missing item | Wrong response | ✅ Right response |
|---|---|---|
| Prerequisite (e.g. pressure test not recorded) | "Fill it anyway, we're behind schedule" | **Stop that step.** Record it as a deficiency; notify the responsible trade and the CxA/PM; proceed only after the prerequisite is met and documented |
| Document (wrong revision, no procedure) | Work from memory or an old printout | Obtain the **current approved revision**; don't proceed without it |
| Test result (failed or absent) | Sign off "conditionally" | Log the deficiency; retest after correction; no sign-off |
| Label | Hand-write a guess | Report; get the correct label from the owner per the drawings |
| Owner (no one assigned) | Do it yourself | Escalate to the PM/supervisor to **assign an owner** |
| Approval | "They'll approve it later" | **Wait for written approval** before energising, filling, starting or handing over |

```mermaid
flowchart TD
  A[Something required is missing or wrong] --> B[Stop the dependent step]
  B --> C[Make the area/equipment safe<br/>within your authority]
  C --> D[Document: what, where, when, evidence]
  D --> E[Notify owner + CxA/PM via agreed channel]
  E --> F[Log in deficiency / issues log]
  F --> G[Proceed only when resolved, verified, approved]
```

## 🎯 Traps
- Energising or filling "to save time" before prerequisites are met: **never**.
- Accepting verbal confirmation as evidence.
- Confusing **functional tests** (one system, all modes) with **integrated tests** (all systems together, including failures).
- Thinking commissioning starts at the end. It starts in design (OPR/BOD) and runs through to handover.
- Leak detection must be **active before fill**, not after.

## Check yourself
1. Name five cross-trade coordination points.
2. List four prerequisites before filling a liquid-cooling loop.
3. What's the difference between a functional test and an integrated systems test?
4. A checklist item is ticked but unsigned. Is the work complete?
5. During IST prep you notice the leak-detection alarm doesn't reach the BMS. What do you do?

<details><summary>Answers</summary>

1. Any five: routes, supports, clearances, access, containment, drainage, labelling, cleanliness, sensors, sequence of work.
2. Any four: pressure test passed and recorded; flushed and clean; correct coolant with water-quality results; leak detection active and tested; drip trays and drains in place; valve positions verified; approvals obtained.
3. A functional test verifies one system in all its operating modes. An IST verifies that all systems work together, including failure scenarios (e.g. utility loss), often under load banks.
4. **No.** Objective evidence must be attributable: signed and dated by the responsible person.
5. Treat it as a **deficiency**: document it, notify the controls owner and the CxA, log it, and don't proceed with the dependent testing or handover until it's fixed and re-verified.
</details>
