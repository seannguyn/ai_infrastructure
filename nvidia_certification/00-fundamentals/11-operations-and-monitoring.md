# 11 · Operations & Monitoring Fundamentals

> **Used by:** NCA-AIIO 3.1, 3.3 · NCA-APC Domains 5 & 6 · NCP-AIO (heavily)
> **Labs:** 🧪 [Lab 04 – DCGM monitoring](../labs/lab-04-gpu-monitoring-dcgm.md) · 🧪 [Lab 10 – Facility tabletop](../labs/lab-10-facility-tabletop-exercises.md)

## Learning objectives
- Explain out-of-band management: BMC, IPMI, Redfish and the OOB network.
- Describe the monitoring pipeline: metrics, logs, traces, dashboards and alerts.
- Explain thresholds vs baselines vs trends, and alarm priorities.
- Explain SOP, MOP, EOP and change management, and why every change needs a rollback plan.
- Describe what goes into an incident report and a shift handoff.

---

## 1. Out-of-band (OOB) management

| Term | Meaning |
|---|---|
| **BMC** (Baseboard Management Controller) | A small, always-on computer on the server motherboard. It works **even when the OS is crashed or the server is powered off** (as long as standby power exists) |
| **IPMI** | Older, widely supported OOB protocol (`ipmitool`). Power control, sensors, event log (SEL), serial-over-LAN |
| **Redfish** | Modern **RESTful (HTTPS/JSON)** OOB API standard from the DMTF. It is replacing IPMI |
| **OOB network** | A separate low-speed (1 GbE) management network for BMCs, switch management ports, PDUs, CDUs and UPS units. **Physically or logically isolated** for security |
| **KVM / remote console / SOL** | See the server's screen or serial console remotely |

**What you can do through the BMC:** power on, off or cycle a hung node; read temperatures, fan speeds, PSU status and voltages; read the **System Event Log (SEL)**; update firmware (BIOS, BMC); mount virtual media; open a remote console.

```bash
ipmitool -I lanplus -H <bmc-ip> -U <user> -P <pass> chassis power status
ipmitool -I lanplus -H <bmc-ip> -U <user> -P <pass> sdr list        # sensors
curl -k -u <user>:<pass> https://<bmc-ip>/redfish/v1/Systems         # Redfish
```

> [!WARNING]
> BMCs are powerful and historically insecure. Keep them on an isolated network, change default credentials, and patch their firmware.

**In-band management** (through the host OS and the front-end network) covers SSH, configuration management (Ansible), agents, and the scheduler.

---

## 2. Provisioning and configuration
- **Bare-metal provisioning:** PXE boot + OS images, done by **Base Command Manager**, MAAS, Foreman and similar tools.
- **Configuration management:** Ansible, Salt, Puppet. The aim is consistent driver, firmware and OS versions across nodes. **Version drift causes flaky jobs.**
- **Firmware management:** GPU (VBIOS), NIC, BMC, BIOS, switch OS. Roll out in stages and validate.
- **Burn-in and acceptance:** run stress and diagnostic tests (e.g. `dcgmi diag -r 3`, NCCL tests, HPL) before handing nodes to users.

---

## 3. The monitoring pipeline (observability)

```mermaid
flowchart LR
  S["Sources<br/>GPUs (DCGM), nodes, NICs, switches,<br/>PDUs, CDUs, BMS, schedulers"] --> C["Collectors / exporters<br/>dcgm-exporter, node-exporter,<br/>SNMP, Redfish, BACnet/Modbus"]
  C --> TSDB[("Time-series DB<br/>Prometheus")]
  C --> LOGS[("Logs<br/>Loki / Elastic")]
  TSDB --> DASH["Dashboards<br/>Grafana, DCIM, BMS UI"]
  TSDB --> AL["Alert rules → Alertmanager<br/>→ pager, ticket, chat"]
  LOGS --> AL
```

| Signal | What it is | AI example |
|---|---|---|
| **Metrics** | Numbers over time | GPU temperature, power, utilisation, CDU flow |
| **Logs** | Timestamped events and text | `dmesg` XID errors, Slurm logs, BMS alarm log |
| **Traces** | The path of one request through services | An inference request through gateway → NIM → vector DB |
| **Events / alarms** | State changes needing attention | "UPS on battery", "Leak detected", "GPU fell off bus" |

**Facility protocols you'll hear about:**
- **BACnet** and **Modbus**: BMS and equipment communication.
- **SNMP**: network gear, PDUs, UPS units.
- **Redfish**: servers and, increasingly, facility gear.

---

## 4. Reading readings: limits, baselines, trends

| Comparison | Question | Example |
|---|---|---|
| **Against a limit or range** | Is the value inside the supplied operating limits? | CDU supply 32 °C against a stated maximum of 30 °C → out of range |
| **Against a baseline** | Is this normal for *this* equipment? | A pump normally draws 12 A, now 18 A, though still under the limit → abnormal |
| **Trend / rate of change** | Is it moving in a bad direction? | Filter ΔP up 5% per day → schedule maintenance before the alarm |
| **Correlation** | Do several signals agree? | GPU temperatures up across one row, plus CRAH alarm in the same row → cooling, not GPUs |

**Alarm priorities** (typical):
- **Critical:** immediate action. Safety risk or loss of load imminent (leak, UPS on battery, fire).
- **Major / high:** action required soon (redundancy lost, e.g. one pump failed).
- **Minor / warning:** investigate and plan (trend approaching a limit).
- **Informational.**

**Alarm hygiene:** avoid **nuisance alarms** and **alarm floods**, because people learn to ignore them. Every alarm should have an owner and an **alarm response procedure (ARP)**.

---

## 5. Procedures: SOP, MOP, EOP

| Document | Purpose | Example |
|---|---|---|
| **SOP** (Standard Operating Procedure) | **Routine, recurring** tasks done the same way every time | Daily rounds, checking CDU filters, adding a user |
| **MOP** (Method of Procedure) | **Step-by-step plan for a specific change or maintenance event**: scope, risk, prerequisites, approvals, steps, verification, **rollback** | Replacing a UPS module, swapping a CDU pump, upgrading GPU drivers |
| **EOP** (Emergency Operating Procedure) | **What to do when something fails** | Utility outage, leak, CRAH failure |
| **ARP** (Alarm Response Procedure) | Specific response for each alarm type | "CDU low flow: verify, check redundant pump, escalate to …" |

### Change management
Every change to production (facility or IT) should go through this flow:

```mermaid
flowchart LR
  R[Request] --> RA[Risk assessment<br/>& impact analysis] --> AP[Approval<br/>CAB / change board] --> SCH[Schedule + notify<br/>stakeholders] --> EX[Execute per MOP] --> V[Verify] --> CL[Close + document]
  EX -->|problem| RB[Rollback]
```

- **Why plan maintenance, isolation, shutdown, restart and configuration changes?** In an AI factory, power, cooling, network and compute are **interdependent**. Isolating one CDU can overheat a rack, and draining a PDU can drop one side of A/B power. Planning, authorisation, communication with affected stakeholders (including IT, who may need to drain jobs) and **rollback preparedness** prevent self-inflicted outages.
- **Preventive maintenance (PM):** scheduled inspections and servicing (filter changes, battery tests, IR thermography of electrical joints, generator test runs). It catches degradation **before** failure.
- **Predictive maintenance:** trend-based (vibration, thermal, oil analysis).
- **Corrective maintenance:** fixing after failure.

---

## 6. Incidents, records and handoffs

**What a good incident report or escalation contains:**

| Field | Example |
|---|---|
| **System / equipment affected** | CDU-03, Row C |
| **Location** | Data Hall 2, Row C, between racks C05–C06 |
| **Condition observed** | Leak alarm active; drops visible under the manifold QD at rack C05 |
| **Time** | 14:32 local, first observed |
| **Current status** | Alarm still active; area cordoned; no electrical contact |
| **Immediate concern / impact** | Risk to the rack C05 electronics; GPUs on C05 may need draining |
| **Actions taken** | Notified the mechanical on-call (name) at 14:34; no adjustments made |
| **Who has been notified / next steps** | Facilities lead, IT ops; awaiting mechanical response |

**A shift handoff** should cover: open alarms and incidents, work in progress (permits active, LOTO in place), abnormal conditions and temporary configurations, upcoming planned work, and anything the next shift must watch.

**Records** include work orders (CMMS), logs, test records, readings, photos, as-built drawings and change records. **If it isn't documented, it didn't happen.**

---

## 7. Interdependencies (cross-system symptoms)

```mermaid
flowchart LR
  PWR[Power] --> CLG[Cooling<br/>pumps, fans, chillers need power]
  CLG --> CMP[Compute<br/>GPUs throttle without cooling]
  CTL[Controls / BMS] --> CLG
  PWR --> CTL
  NET[Network] --> CMP
  CMP -->|load changes| PWR
  CMP -->|heat| CLG
```

| Symptom you see | Possible root cause elsewhere |
|---|---|
| GPUs throttling across a whole row | Cooling: CDU flow, high supply temperature, CRAH failure |
| Jobs failing on a set of nodes at the same time | A PDU or busway section lost; a leaf switch down |
| CDU pumps cycling | Controls fault, sensor failure, unstable load |
| Sudden power drop on one PDU | Jobs crashed or drained, or a breaker trip upstream |
| Rising rack inlet temperatures | Containment door open, blanking panels missing, cooling capacity issue |

## Check yourself
1. A node is hung and SSH doesn't respond. How do you power-cycle it?
2. What is the difference between an SOP and a MOP?
3. A pump's current is under its alarm limit but 40% above its usual value. What do you do?
4. List five fields of a good escalation message.

<details><summary>Answers</summary>

1. Through the **BMC** over the **OOB network** (IPMI or Redfish, or the BMC web UI), following the site procedure.
2. An SOP covers **routine, recurring** tasks. A MOP is a **specific, step-by-step plan for one change or maintenance event**, with approvals and rollback.
3. It's abnormal against its **baseline**, so report it and escalate per the procedure even though no alarm has fired.
4. Any five: system, location, condition, time, status, immediate concern or impact, actions taken, who was notified.
</details>

## References
- NVIDIA BMC documentation (IGX example): https://docs.nvidia.com/igx-orin/bmc/latest/introduction.html
- Dell, *Out-of-band management networks*: https://infohub.delltechnologies.com/en-us/l/management-networks-for-dell-emc-networking-configuration-guide/out-of-band-management-networks/
- DMTF Redfish: https://www.dmtf.org/standards/redfish
- NVIDIA Mission Control, observability: https://docs.nvidia.com/mission-control/docs/systems-administration-guide/2.2.0/observability.html
- ASHRAE AI Data Center Framework, operations and maintenance: https://www.ashrae.org/technical-resources/ai-data-center-framework/operations-and-maintenance
