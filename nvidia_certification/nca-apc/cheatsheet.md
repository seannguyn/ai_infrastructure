# NCA-APC Cheatsheet: One-Page Review

> 50 questions · 1 h · pass/fail · **awareness level, no calculations or design selection**
>
> | Domain | Weight |
> |---|---|
> | D1 AI Factory Fundamentals | 14% |
> | D2 Power | 18% |
> | D3 Cooling | 17% |
> | **D4 Install / Integrate / Commission** | **21%** |
> | D5 O&M | 15% |
> | D6 Safety and Communication | 15% |

## The golden rule for "best answer" questions
**Safety → follow the approved procedure → stay inside your role → communicate and escalate → document.**
If an option has someone fixing something they aren't authorised for, skipping a procedure, or not telling anyone, it's wrong. That holds even if it would "work".

## D1: AI Factory Fundamentals
- **AI factory** = a facility purpose-built to turn power and data into intelligence (tokens) at scale. Compute, network, power and cooling are designed as **one system**.
- Dense AI racks (40–130+ kW vs 5–10 kW) mean:
  - less thermal and electrical **margin**
  - faster failure propagation (seconds, not minutes)
  - more **cross-trade coordination**
- GPU loads are **high, sustained and synchronised**, with fast ramps that the power and cooling systems must ride through.
- **Facility systems:**
  - power
  - cooling and mechanical
  - heat rejection
  - controls (BMS/EPMS)
  - monitoring
  - fire and life safety
  - physical security
- **Four levels:**

| Level | Meaning | Example |
|---|---|---|
| Awareness | Knows it exists, recognises abnormal | Spots a leak alarm |
| Competence | Trained and able | Qualified CDU technician |
| Authorisation | *Permitted* to act here and now | Permit / work order |
| Design authority | May change the design or limits | Engineer of record |

→ [01-ai-factory-fundamentals.md](01-ai-factory-fundamentals.md) · [F09](../00-fundamentals/09-ai-factory-and-facilities.md)

## D2: Power
**The path:**
1. Utility (MV)
2. Transformer
3. Switchgear (+ generator via **ATS**)
4. **UPS** (and/or **BESS**)
5. PDU / **busway**
6. Rack PDU
7. Server PSUs (A + B)

| Term | Meaning |
|---|---|
| **UPS** | Instant ride-through and power conditioning until the generator takes over (~10–15 s start) |
| **ATS** | Switches the load between utility and generator automatically |
| **BESS** | Battery energy storage: ride-through, peak shaving, smoothing AI load swings |
| **N+1** | One spare component (e.g. 4 needed, 5 installed) |
| **2N** | Two complete independent paths, each able to carry 100% |
| **A/B feeds** | Dual-corded servers. In 2N, keep each side ≤ 50% so it can take the full load on failover |
| **One-line diagram** | Simplified single-line map of the power path and its sources |
| **Arc-flash label** | Incident energy, PPE category and approach boundaries. Qualified persons only |

**Abnormal signs:**
- a feed at 0 A
- a breaker tripped
- UPS on battery
- a generator failing to start
- a PDU near its rated limit
- burning smell, heat or buzzing

**Response:** don't touch, notify, follow the procedure.

→ [02-power-infrastructure.md](02-power-infrastructure.md) · [F07](../00-fundamentals/07-electrical-power-fundamentals.md) · 🧪 [Lab 10 Ex 1](../labs/lab-10-facility-tabletop-exercises.md)

## D3: Cooling and Mechanical
**Heat path:**
1. Chip
2. Cold plate
3. **TCS** (secondary / technology loop)
4. **CDU** heat exchanger
5. **FWS** (primary / facility water)
6. Chiller and/or dry cooler / cooling tower
7. Atmosphere

Air-side path: server fans → room → **CRAH/CRAC** (or **RDHx** at the rack).

| Component | Purpose |
|---|---|
| **CDU** | Separates TCS from FWS. Controls secondary temperature, flow and pressure. Filtration. Often N+1 |
| **Manifold** | Distributes coolant to the servers in a rack (quick disconnects) |
| **RDHx** | Rear-door heat exchanger: a bridge for higher-density air-cooled racks |
| **Cooling tower** | Evaporative: efficient, but **uses water** (WUE) |
| **Dry cooler** | No water use, less efficient in hot weather |
| **Containment** | Separates hot and cold aisles to stop air mixing |

**Why each reading matters:**

| Reading | Why it matters |
|---|---|
| **Temperature** | Supply too hot → GPU throttling |
| **Flow** | Low flow → hot return, throttling |
| **Pressure / ΔP** | High filter ΔP = clogging |
| **Coolant quality** | Corrosion, biofilm, blocked micro-channels |
| **Dew point** | Supply must stay above it to avoid **condensation** |
| **Leak detection** | Ropes and spot sensors |
| **Drainage** | Safe removal of spills |

**Pattern recognition:**
- Hot return + low flow + high filter ΔP → **clogged strainer or filter**.
- Many racks throttling in one row → a facility cooling cause.

→ [03-cooling-mechanical.md](03-cooling-mechanical.md) · [F08](../00-fundamentals/08-cooling-thermal-fundamentals.md) · 🧪 [Lab 10 Ex 2](../labs/lab-10-facility-tabletop-exercises.md)

## D4: Installation, Integration and Commissioning (the biggest domain)
**Testing sequence:**
1. Visual inspection
2. Pre-functional checks
3. Functional performance tests
4. **Integrated systems test (IST)**

Industry levels: **L1** factory acceptance → **L2** delivery inspection → **L3** installation / pre-functional / start-up → **L4** functional → **L5** IST.

**Readiness before you energise, fill, start or test:**
- installation complete and inspected
- pressure test and flush done (liquid)
- terminations verified
- labels in place
- sensors installed and **point-to-point checked** in the BMS
- LOTO released by its owner
- approvals in hand

**Objective evidence:**
- signed checklists
- recorded readings
- test reports
- photos
- labels
- deficiency (punch) log
- approvals

A verbal "it's done" is **not** evidence.

**Cross-trade coordination:**
- routes and supports
- clearances and access
- containment
- drainage (no liquid over electrical gear without protection)
- labelling and cleanliness (debris → clogged cold plates)
- installation sequence
- floor load: an NVL72 rack weighs well over a tonne

**Something missing** (test result, label, owner, approval, as-builts)? **Don't proceed.** Record it as a deficiency, notify the owner, and wait for resolution.

→ [04-installation-commissioning.md](04-installation-commissioning.md) · 🧪 [Lab 10 Ex 4](../labs/lab-10-facility-tabletop-exercises.md)

## D5: Operations and Maintenance
**Tools:**
- dashboards
- alarms (with priorities)
- **trends** against a **baseline**
- logs
- rounds
- status indicators

| Reading vs limit | Action |
|---|---|
| Within normal | Log it |
| Drifting toward the limit | Investigate and notify |
| Beyond the limit or alarming | Escalate per the procedure |

**Procedures:**

| Type | Use |
|---|---|
| **SOP** | Routine tasks |
| **MOP** | Step-by-step for a specific change or maintenance, with risk, hold points and **back-out** |
| **EOP** | Emergencies |

**Planning:** any maintenance, isolation, shutdown, restart or change needs **planning, authorisation, communication and rollback**.

**Interdependencies:** a pump fault leads to rising temperatures, then GPU throttling, then slow jobs, which shows up as IT alarms. Facilities and IT must talk.

**Records:**

| Record | Contents |
|---|---|
| **Incident report** | What / when / where / impact / cause / actions |
| **Shift handoff** | Open issues, changes in progress, abnormal conditions, pending actions |

**Efficiency:**
- **PUE** = total facility ÷ IT.
- **WUE** = water use per IT energy.
- Warmer water setpoints (within limits) and free cooling help.

**Preventive maintenance** prevents failures and keeps warranties. **Predictive** maintenance uses trends.

→ [05-operations-maintenance.md](05-operations-maintenance.md) · [F11](../00-fundamentals/11-operations-and-monitoring.md) · 🧪 [Lab 10 Ex 3, 5, 6](../labs/lab-10-facility-tabletop-exercises.md)

## D6: Safety, Work Boundaries and Communication
**Safety controls:**
- **LOTO** (OSHA 1910.147; AS/NZS 4836 in Australia): isolate, lock, tag, **verify zero energy**. Each worker uses their own lock.
- **Electrical work** (OSHA 1910.335, NFPA 70E; AS/NZS 3000/4836): **qualified persons only**, correct PPE, approach boundaries.
- **Permit-to-work** controls who may do what, where and when.

**Stop-work conditions:**
- unsafe condition
- something unexpected (the "not what the MOP said" moment)
- missing permit, isolation or PPE
- wrong or old document revision
- task outside your competence or authority

**How to communicate:** **System · Location · Condition · Time · Status · Immediate concern.** Use clear and specific language, confirm it was received, and escalate through the defined path.

**Documents:**
- use the **current revision** only
- change control for any modification
- keep records up to date
- labels must match the drawings

**Information security:** site photos, drawings and access details are **confidential**. Follow the site rules (and controls such as NIST 800-53).

→ [06-safety-boundaries-communication.md](06-safety-boundaries-communication.md)

## 🎯 Top traps
1. "Fix it quickly yourself" when you're not authorised ❌. Report and escalate.
2. Resetting a tripped breaker without investigating or notifying ❌.
3. Treating a verbal confirmation as commissioning evidence ❌.
4. Proceeding with a missing test result "to save schedule" ❌.
5. Loading A and B feeds above 50% each in a 2N design ❌.
6. Supply water below the dew point ❌ (condensation).
7. Many racks throttling in one row, blamed on the GPUs ❌. Look at shared cooling first.
8. Working from an old drawing revision ❌.
9. Someone else's lock "protecting" you ❌. Apply your own lock.
10. A design change (e.g. cooling setpoint beyond spec) made by an operator ❌. That's for the design authority.
