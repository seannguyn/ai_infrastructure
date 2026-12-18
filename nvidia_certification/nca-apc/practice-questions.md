# NCA-APC Practice Questions (50)

> **Original scenario questions** written from the official exam blueprint. They are **not** real exam items.
> Weighting follows the blueprint: D1 = 7, D2 = 9, D3 = 9, D4 = 10, D5 = 8, D6 = 7.
> **How to use:** answer all 50 in one sitting (60 min), then check. Target **≥ 85% twice**. For "best answer" questions, apply the golden rule: **safety → procedure → role → communicate → document.**

**Score tracker:** Attempt 1: ___ /50 · Attempt 2: ___ /50 · Weakest domain: ______

---

## Domain 1: AI Factory Fundamentals (Q1–Q7)

**Q1 (D1).** What best distinguishes an AI factory from a traditional enterprise data centre?
- A) It uses only CPUs
- B) It is always located in the cloud
- C) It is purpose-built to produce AI output at scale, with very dense GPU systems whose compute, network, power and cooling are designed as one system
- D) It needs no cooling

<details><summary>Answer</summary>

**C.** AI factories are designed end to end around dense accelerated computing. Power and cooling are first-order design constraints, not afterthoughts. → [01](01-ai-factory-fundamentals.md)
</details>

**Q2 (D1).** Why do high-density AI racks raise the stakes for facility operations?
- A) Higher power and heat per rack leave less margin, so cooling or power problems affect equipment within seconds
- B) They never need maintenance
- C) They use less power, so problems are rare
- D) They are always air-cooled

<details><summary>Answer</summary>

**A.** At 100+ kW per rack, a loss of flow or power quickly causes throttling or shutdown. Coordination and monitoring matter more.
</details>

**Q3 (D1).** Which of these is NOT a facility infrastructure system?
- A) Power distribution
- B) The training framework running on the GPUs
- C) Heat rejection
- D) Building management/controls

<details><summary>Answer</summary>

**B.** The training framework is IT software. Facility systems include power, cooling/mechanical, heat rejection, controls, monitoring and life safety.
</details>

**Q4 (D1).** A technician on a walk-round sees an alarm on a CDU panel. They've completed awareness training but are not qualified on CDUs. What should they do?
- A) Ignore it, because someone else will notice
- B) Clear the alarm to stop the noise
- C) Adjust the setpoint to what seems reasonable
- D) Report it immediately to the responsible owner through the defined escalation path, with clear details

<details><summary>Answer</summary>

**D.** Awareness means recognising and reporting. Acting needs competence *and* authorisation. → [06](06-safety-boundaries-communication.md)
</details>

**Q5 (D1).** Who should approve raising the liquid-cooling supply temperature above the documented design limit?
- A) Any operator on shift
- B) The IT user whose job is running
- C) The design authority (engineer of record), through change control
- D) The security guard

<details><summary>Answer</summary>

**C.** Changing design limits is a design-authority decision. Operators work *within* documented limits.
</details>

**Q6 (D1).** Why do AI training workloads matter to the power and cooling teams?
- A) Training never changes power draw
- B) Training jobs only run at night
- C) GPU loads are light and random
- D) Thousands of GPUs can ramp power up and down together, creating large, fast, sustained load swings

<details><summary>Answer</summary>

**D.** Synchronised GPU workloads create high sustained loads and rapid ramps that power (UPS/BESS/generator) and cooling must ride through. → 🧪 [Lab 09](../labs/lab-09-power-thermal-telemetry.md)
</details>

**Q7 (D1).** A coolant drip appears at a rack manifold. The site's responsibility matrix says facilities owns everything up to and including the rack manifold, and IT owns the servers. Who owns the response?
- A) The server vendor only
- B) IT, because the rack contains servers
- C) Nobody, until it gets worse
- D) Facilities, according to the documented demarcation, with IT informed

<details><summary>Answer</summary>

**D.** Work boundaries and demarcation points define ownership. Communicate across teams because the impact crosses them.
</details>

---

## Domain 2: Power Infrastructure (Q8–Q16)

**Q8 (D2).** Which sequence best describes a typical power path to a GPU server?
- A) Rack PDU → transformer → utility
- B) Server PSU → UPS → utility
- C) Utility → transformer/switchgear → UPS → PDU/busway → rack PDU → server PSU
- D) Generator → server directly, with no switchgear

<details><summary>Answer</summary>

**C.** A generator connects through the ATS at the switchgear level. BESS may complement or replace parts of the UPS role. → [02](02-power-infrastructure.md)
</details>

**Q9 (D2).** What is the main purpose of a UPS in a data centre?
- A) To give instant, uninterrupted power (and conditioning) while the generator starts and takes over
- B) To permanently replace the utility
- C) To measure PUE
- D) To cool the servers

<details><summary>Answer</summary>

**A.** The UPS bridges the gap between a utility failure and the generator coming online, usually a matter of seconds.
</details>

**Q10 (D2).** What does a "2N" power architecture mean?
- A) Twice the number of servers
- B) Two generators sharing one switchboard
- C) Two spare UPS modules on one path
- D) Two complete, independent power paths, each able to carry the full load

<details><summary>Answer</summary>

**D.** 2N = full duplication. N+1 = one extra component on top of what's needed.
</details>

**Q11 (D2).** In a 2N design with dual-corded servers, why should each feed (A and B) normally stay at or below about 50% of its capacity?
- A) Because PSUs can't draw more than 50%
- B) To reduce cable cost
- C) So that if one feed fails, the other can carry the entire load without overloading
- D) It's only a labelling convention

<details><summary>Answer</summary>

**C.** If both feeds run above 50%, losing one would overload the other, defeating the redundancy.
</details>

**Q12 (D2).** What does an Automatic Transfer Switch (ATS) do?
- A) Turns GPUs on and off
- B) Automatically moves the electrical load from the utility to the generator (and back) when the source fails or returns
- C) Balances coolant flow
- D) Switches network traffic between ports

<details><summary>Answer</summary>

**B.** It transfers to the generator once the generator's voltage and frequency are stable.
</details>

**Q13 (D2).** Which role can a Battery Energy Storage System (BESS) play in an AI facility?
- A) Ride-through, peak shaving and smoothing the rapid power swings of large GPU workloads
- B) Storing training data
- C) Replacing all cabling
- D) Supplying coolant

<details><summary>Answer</summary>

**A.** Energy storage buffers fast load changes and supports resilience and grid interaction.
</details>

**Q14 (D2).** A rack PDU display shows current close to its rated limit. A colleague wants to plug in one more server. What is the best response?
- A) Plug it in, because breakers have margin
- B) Don't add load. Report the reading and follow the capacity management process
- C) Reset the PDU
- D) Unplug a random server to make room

<details><summary>Answer</summary>

**B.** Adding load beyond the rating risks tripping (and losing redundancy). Capacity changes go through the defined process.
</details>

**Q15 (D2).** What does an arc-flash warning label on switchgear tell you?
- A) That the equipment is de-energised
- B) The equipment's colour code
- C) The installation date
- D) The hazard level (e.g. incident energy and PPE category) and approach boundaries, so only qualified, properly protected persons work within them

<details><summary>Answer</summary>

**D.** Arc-flash labels support safe work planning. Non-qualified persons stay outside the boundaries.
</details>

**Q16 (D2).** During rounds you notice a burning smell and buzzing near a busway tap-off box. What should you do first?
- A) Spray water on it
- B) Open the box to look inside
- C) Keep a safe distance, alert others nearby, and report it immediately through the emergency or escalation path, following the site procedure
- D) Wait until the end of your shift to mention it

<details><summary>Answer</summary>

**C.** These are signs of a potential electrical fault. Never investigate live electrical equipment unless qualified and authorised.
</details>

---

## Domain 3: Cooling and Mechanical (Q17–Q25)

**Q17 (D3).** Which sequence best describes the heat path in a direct-liquid-cooled GPU system?
- A) Chip → server PSU → UPS → atmosphere
- B) Chip → network cable → switch → atmosphere
- C) Atmosphere → chiller → chip
- D) Chip → cold plate → secondary loop (TCS) → CDU heat exchanger → facility water (FWS) → chiller/dry cooler/tower → atmosphere

<details><summary>Answer</summary>

**D.** The CDU separates the technology cooling loop from the facility water loop. → [03](03-cooling-mechanical.md)
</details>

**Q18 (D3).** What is a key function of a Coolant Distribution Unit (CDU)?
- A) Separating the secondary (TCS) loop from the facility loop while controlling secondary temperature, flow and pressure, often with filtration
- B) Converting AC to DC
- C) Supplying electrical power to racks
- D) Hosting the BMS database

<details><summary>Answer</summary>

**A.** CDUs exchange heat between the loops and keep the coolant delivered to IT within specification.
</details>

**Q19 (D3).** Why must the liquid supply temperature to IT equipment be kept above the room's dew point?
- A) To save on paint
- B) It doesn't matter
- C) To keep the coolant blue
- D) To prevent condensation forming on cold surfaces, which could drip onto electronics

<details><summary>Answer</summary>

**D.** Condensation is a moisture hazard to electronics. Dew-point monitoring is part of liquid-cooling operations.
</details>

**Q20 (D3).** Why is coolant quality (chemistry, filtration, cleanliness) important in direct liquid cooling?
- A) It is only important for air cooling
- B) Poor quality causes corrosion, biological growth and particles that can block cold-plate micro-channels and reduce heat transfer
- C) It only affects colour
- D) It changes the GPU's clock speed directly

<details><summary>Answer</summary>

**B.** Cold plates have very fine channels, so water treatment, filtration and commissioning flushes matter.
</details>

**Q21 (D3).** A leak-detection rope under a rack triggers an alarm. What is the best first response?
- A) Silence the alarm and carry on
- B) Follow the site leak-response procedure: confirm from a safe position, notify the responsible teams, and let qualified staff isolate as directed
- C) Mop up and say nothing
- D) Touch the wet equipment to find the source

<details><summary>Answer</summary>

**B.** Leak alarms involve both electrical and equipment risk. Procedures define isolation and power-down decisions.
</details>

**Q22 (D3).** What is a rear-door heat exchanger (RDHx)?
- A) A liquid-cooled coil on the back of a rack that removes heat from the server exhaust air. It's often a bridge to higher densities on air-cooled equipment
- B) A network patch panel
- C) A type of generator
- D) A UPS component

<details><summary>Answer</summary>

**A.** RDHx lets air-cooled racks run denser than room cooling alone allows.
</details>

**Q23 (D3).** Why do data halls use hot-aisle/cold-aisle containment?
- A) To stop hot exhaust air mixing with cold supply air, which improves cooling efficiency and predictability
- B) To reduce power cabling
- C) To store spare parts
- D) To keep people out

<details><summary>Answer</summary>

**A.** Mixing wastes cooling capacity and creates hot spots.
</details>

**Q24 (D3).** Compared with a dry cooler, what is a key trade-off of an evaporative cooling tower?
- A) It uses no water
- B) It needs no maintenance
- C) It can be more energy-efficient, but it consumes water, which affects water usage effectiveness (WUE)
- D) It can't reject heat

<details><summary>Answer</summary>

**C.** Evaporation is efficient but uses water. Dry coolers save water but lose efficiency in hot weather.
</details>

**Q25 (D3).** A CDU shows high secondary return temperature, flow at 70% of design, and an active filter ΔP alarm. The primary side is normal. What is the most likely cause?
- A) A network outage
- B) A clogged filter/strainer restricting flow in the secondary loop
- C) Too much coolant flow
- D) A utility power failure

<details><summary>Answer</summary>

**B.** High ΔP plus low flow points to a restriction. Follow the procedure. A qualified technician may switch to a redundant filter. → 🧪 [Lab 10 Ex 2](../labs/lab-10-facility-tabletop-exercises.md)
</details>

---

## Domain 4: Installation, Integration and Commissioning (Q26–Q35)

**Q26 (D4).** Which order best describes commissioning activities?
- A) Visual inspection → pre-functional checks → functional performance tests → integrated systems test
- B) Handover → installation → testing
- C) Integrated systems test → visual inspection → functional tests
- D) Functional tests → design → installation

<details><summary>Answer</summary>

**A.** Industry levels: L1 factory → L2 delivery → L3 install/pre-functional → L4 functional → L5 IST. → [04](04-installation-commissioning.md)
</details>

**Q27 (D4).** Which must be confirmed before filling a new liquid-cooling loop?
- A) Installation is complete and inspected, pressure testing and flushing are done, sensors are installed, and approval to fill is given
- B) The servers are already running workloads
- C) Only that the coolant has been delivered
- D) Nothing, because filling is routine

<details><summary>Answer</summary>

**A.** Readiness prerequisites prevent leaks, contamination and damage.
</details>

**Q28 (D4).** Before energising newly installed electrical distribution, which is most important?
- A) A verbal OK from a colleague
- B) The lights are on in the hall
- C) The servers are racked
- D) Documented inspections and tests are complete, labelling is correct, isolations are removed by their owners, and formal authorisation is given

<details><summary>Answer</summary>

**D.** Energisation is a controlled, authorised step backed by objective evidence.
</details>

**Q29 (D4).** Which is objective evidence that a commissioning test was completed?
- A) A signed test record with recorded readings, date, procedure reference and witness
- B) An empty checklist
- C) An email saying "should be fine"
- D) A contractor saying "it passed"

<details><summary>Answer</summary>

**A.** Evidence must be verifiable: checklists, readings, photos, reports, approvals.
</details>

**Q30 (D4).** What is the main purpose of an integrated systems test (IST)?
- A) To clean the floor
- B) To test one breaker in isolation
- C) To verify that power, cooling, controls and IT systems work together, including failure scenarios such as utility loss or CDU failover, under realistic load
- D) To install software

<details><summary>Answer</summary>

**C.** IST shows that the whole facility behaves correctly as a system before handover.
</details>

**Q31 (D4).** At handover, the leak-detection test results for one row are missing. The project manager wants to hand over anyway to meet the schedule. What is the appropriate response?
- A) Record it as a deficiency, notify the responsible owner, and don't accept handover for that scope until the test is completed and documented (unless the owner formally accepts the risk)
- B) Remove the row from the drawings
- C) Fill in the results from memory
- D) Hand over and test later

<details><summary>Answer</summary>

**A.** Missing evidence for safety-critical systems blocks readiness. Risk acceptance is a formal owner decision.
</details>

**Q32 (D4).** Why is it important to coordinate pipe routes with electrical trades during installation?
- A) Pipes and cables are always installed by the same person
- B) To avoid liquid piping over electrical equipment where possible (or add protection such as drip trays), and to keep clearances, access and supports correct
- C) It only matters for aesthetics
- D) Electrical work always happens after handover

<details><summary>Answer</summary>

**B.** Cross-trade coordination covers routes, supports, clearances, access, drainage and sequence.
</details>

**Q33 (D4).** What is the purpose of point-to-point verification of BMS sensors before handover?
- A) To delete unused points
- B) To change setpoints
- C) To confirm each sensor reading and alarm maps to the correct physical point and label, so operators can trust what they see
- D) To make dashboards colourful

<details><summary>Answer</summary>

**C.** A mislabelled sensor can send responders to the wrong place or hide a real problem.
</details>

**Q34 (D4).** During installation, debris is found inside an open cooling pipe section. Why does this matter?
- A) It only matters for air systems
- B) Contamination can block filters and cold-plate micro-channels, so cleanliness and flushing procedures exist
- C) It improves heat transfer
- D) It doesn't matter in liquid systems

<details><summary>Answer</summary>

**B.** Cleanliness during installation protects the liquid loop. Record it and follow the flushing procedure.
</details>

**Q35 (D4).** A delivered AI rack is much heavier than typical racks. What should be checked before moving it into position?
- A) Nothing; racks are all the same weight
- B) The delivery route, floor loading, lifting equipment and access clearances, per the installation plan
- C) Only the colour of the rack
- D) The Wi-Fi password

<details><summary>Answer</summary>

**B.** Dense liquid-cooled racks can weigh well over a tonne. Routes and floors must be rated for them.
</details>

---

## Domain 5: Operations and Maintenance (Q36–Q43)

**Q36 (D5).** Which statement correctly distinguishes procedure types?
- A) A MOP and an EOP are the same
- B) Procedures are optional for experienced staff
- C) An SOP is only for emergencies
- D) An SOP covers routine operations, a MOP gives step-by-step instructions for a specific change or maintenance task (with risks and back-out), and an EOP covers emergencies

<details><summary>Answer</summary>

**D.** → [05](05-operations-maintenance.md) · 🧪 [Lab 10 Ex 6](../labs/lab-10-facility-tabletop-exercises.md)
</details>

**Q37 (D5).** A trend shows the secondary supply temperature creeping up over three weeks. It is still within limits. What is the best action?
- A) Shut down the hall immediately
- B) Lower the alarm threshold so it stops being noticed
- C) Note the deviation from baseline, investigate early, and inform the responsible team
- D) Ignore it until it alarms

<details><summary>Answer</summary>

**C.** Trend analysis catches developing problems (fouling, filter loading, valve issues) before they become incidents.
</details>

**Q38 (D5).** What is the primary purpose of preventive maintenance?
- A) To test the fire alarm only
- B) To create paperwork
- C) To reduce the likelihood of failures by servicing equipment on a planned schedule, which also maintains warranties and reliability
- D) To replace all equipment yearly

<details><summary>Answer</summary>

**C.** Planned maintenance keeps systems reliable and reduces unplanned outages.
</details>

**Q39 (D5).** A planned shutdown of one CDU is required. Which elements must be in place?
- A) Just a technician's availability
- B) A verbal heads-up to the IT team after the work is done
- C) An approved plan or MOP, authorisation, communication with affected teams (including IT), confirmed redundancy, and a rollback plan
- D) Nothing, if the CDU is N+1

<details><summary>Answer</summary>

**C.** Even redundant equipment needs planned, authorised, communicated work with a back-out plan.
</details>

**Q40 (D5).** IT reports that GPU jobs in one row are suddenly running slower. Which facility interdependency could explain this?
- A) The colour of the racks
- B) The time zone
- C) The office lighting schedule
- D) Cooling degradation (e.g. pump or CDU issue) causing GPU thermal throttling

<details><summary>Answer</summary>

**D.** Facility conditions show up as IT symptoms. Cross-team communication speeds diagnosis.
</details>

**Q41 (D5).** What should a good shift handoff include?
- A) A list of everyone's lunch orders
- B) Nothing; the next shift can read the logs
- C) Open issues and alarms, work in progress, abnormal conditions, pending actions and who owns them
- D) Only the weather

<details><summary>Answer</summary>

**C.** Handoffs carry situational awareness across shifts. Missing ones cause repeated or unsafe actions.
</details>

**Q42 (D5).** Which operational practice can improve energy efficiency without compromising IT?
- A) Disabling containment
- B) Raising cooling setpoints within documented equipment limits and using free cooling when conditions allow
- C) Keeping every redundant chiller running at full load
- D) Running chilled water as cold as possible all the time

<details><summary>Answer</summary>

**B.** Warmer setpoints (within specification) reduce chiller energy and improve PUE.
</details>

**Q43 (D5).** Which belongs in an incident report?
- A) Only the final outcome
- B) Blame for individuals
- C) Rumours from other teams
- D) What happened, when, where, the impact, the cause (if known), actions taken and follow-up actions

<details><summary>Answer</summary>

**D.** Factual, structured reports support learning and prevention. → 🧪 [Lab 10 Ex 5](../labs/lab-10-facility-tabletop-exercises.md)
</details>

---

## Domain 6: Safety, Work Boundaries and Communication (Q44–Q50)

**Q44 (D6).** What is the purpose of lockout/tagout (LOTO)?
- A) To isolate hazardous energy and prevent unexpected re-energisation while people work on equipment, with zero energy verified before work
- B) To speed up maintenance
- C) To lock the data hall doors at night
- D) To label equipment for inventory

<details><summary>Answer</summary>

**A.** OSHA 1910.147 in the US and AS/NZS 4836 in Australia. Each worker applies their own lock. → [06](06-safety-boundaries-communication.md)
</details>

**Q45 (D6).** Halfway through a MOP, you find a valve in a different position from what the MOP says. What should you do?
- A) Continue, because the MOP is probably wrong
- B) Stop work, make the situation safe, and contact the supervisor or MOP owner before going on
- C) Leave without telling anyone
- D) Improvise a new sequence

<details><summary>Answer</summary>

**B.** Unexpected conditions are a stop-work trigger. The procedure must be confirmed or revised first.
</details>

**Q46 (D6).** Which message best follows clear communication practice when reporting an issue?
- A) "CDU-3, Hall 2 Row D, filter ΔP alarm active since 14:05, flow down to 70%, standby CDU running; concern: rising GPU temperatures in Row D"
- B) A message with no location given
- C) "The thing is beeping again"
- D) "Something's wrong somewhere, come quick"

<details><summary>Answer</summary>

**A.** System, location, condition, time, status and immediate concern.
</details>

**Q47 (D6).** Your work pack contains a drawing at revision B, but the document system shows revision D is current. What should you do?
- A) Average the two revisions
- B) Stop and get the current revision before proceeding
- C) Use revision B, because it's in your hands
- D) Use whichever looks simpler

<details><summary>Answer</summary>

**B.** Working from outdated documents is a common cause of errors. Use controlled, current revisions only.
</details>

**Q48 (D6).** Who may perform work on or near exposed energised electrical parts?
- A) Visitors with an escort
- B) Only qualified persons, trained and authorised, using the required PPE and safe work practices
- C) Anyone wearing gloves
- D) Any IT technician

<details><summary>Answer</summary>

**B.** OSHA 1910.333/1910.335, NFPA 70E, and AS/NZS 3000/4836 in Australia.
</details>

**Q49 (D6).** A contractor wants to post photos of the new AI data hall, including rack layouts and access doors, on social media. What is the correct response?
- A) Allow it if the faces are blurred
- B) Allow it, because it's good publicity
- C) Allow it after working hours
- D) Not without authorisation. Site layouts and security details are confidential and governed by the site's information-security rules

<details><summary>Answer</summary>

**D.** Physical and information security apply to facility data too (e.g. NIST 800-53-style controls).
</details>

**Q50 (D6).** What is the purpose of a permit-to-work system?
- A) To formally control hazardous work: who may do what, where, when, under which isolations and precautions, with sign-off on completion
- B) To record GPU utilisation
- C) To track holiday leave
- D) To replace training

<details><summary>Answer</summary>

**A.** Permits coordinate hazardous work and make sure precautions are in place and later removed safely.
</details>

---

## After the test
| Score | Next step |
|---|---|
| < 70% | Re-read the domain notes and do the [Lab 10](../labs/lab-10-facility-tabletop-exercises.md) exercises in writing |
| 70–84% | Review every miss. Re-read the [cheatsheet](cheatsheet.md) traps. Retake in 3–4 days |
| ≥ 85% twice | Book the exam |
