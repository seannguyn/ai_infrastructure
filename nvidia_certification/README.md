# NVIDIA Certification Study Notes

Study notes and hands-on labs for these NVIDIA certifications:

| Cert | Full name | Level | Format | Status |
|---|---|---|---|---|
| **NCA-AIIO** | AI Infrastructure and Operations | Associate | 50 Qs · 60 min · $125 · remote proctored | 🟡 studying |
| **NCA-APC** | AI Power and Cooling | Associate | 50 Qs · 60 min · $125 · pass/fail | 🟡 studying |
| NCP-AII | AI Infrastructure | Professional | (future) | ⚪ later |
| NCP-AIO | AI Operations | Professional | (future) | ⚪ later |
| NCP-AIN | AI Networking | Professional | (future) | ⚪ later |

Both associate certs are **valid for 2 years**. You recertify by taking the exam again. You book through Certiverse.
Blueprints were checked against NVIDIA's official pages on **2026-12-18**. Check them again before you book, because NVIDIA revises them.

---

## How this repo is organised

```
nvidia_certification/
├── README.md                     ← you are here: roadmap + study plan
├── 00-fundamentals/              ← SHARED knowledge every cert builds on (single source of truth)
│   ├── 01 AI/ML/DL foundations        07 Electrical power fundamentals
│   ├── 02 CPU vs GPU architecture     08 Cooling & thermal fundamentals
│   ├── 03 NVIDIA hardware platforms   09 AI factory & facilities
│   ├── 04 NVIDIA software stack       10 Linux, containers, orchestration
│   ├── 05 Networking for AI           11 Operations & monitoring
│   ├── 06 Storage for AI              glossary.md
├── nca-aiio/                     ← exam-specific notes, mapped 1:1 to the official blueprint
│   ├── README.md                 ← exam facts, objective→note map, checklist
│   ├── 01-essential-ai-knowledge/   (38%)
│   ├── 02-ai-infrastructure/        (40%)
│   ├── 03-ai-operations/            (22%)
│   ├── cheatsheet.md
│   └── practice-questions.md
├── nca-apc/                      ← same pattern, 6 domains
│   ├── README.md
│   ├── 01 … 06 domain notes
│   ├── cheatsheet.md
│   └── practice-questions.md
└── labs/                         ← hands-on labs on AWS + Nebius (and paper "tabletop" labs for APC)
    ├── README.md                 ← lab index, costs, safety rules
    ├── 00-setup/                 ← account prep + launch/teardown scripts
    ├── lab-01 … lab-10
    └── scripts/                  ← code the labs run
```

### The design rules
1. **Fundamentals hold the concepts and cert folders hold the exam view.** Each concept, such as NVLink, PUE or MIG, is explained in depth in one place under `00-fundamentals/`. Cert notes link to that explanation and add what the exam needs on top: the objective, decision tables, scenarios, traps and practice.
2. **Every cert note maps to official objectives.** Each note's header lists the objective numbers it covers, such as `2.7, 2.8, 2.9`, so you can tick off the blueprint.
3. **Hands-on work comes wherever it helps.** Notes link to the lab that makes the concept concrete. Run the lab after you read the note.
4. **Every note follows the same template:** Learning objectives → Explanation → Exam lens → Check yourself → Going deeper (pro-level) → References.
5. **The professional certs reuse this repo.** They get new folders (`ncp-aii/`, `ncp-aio/` …) that link to the same fundamentals, so nothing is rewritten.

### Conventions
- `> [!TIP]`, `> [!WARNING]` and `> [!IMPORTANT]` are GitHub-style callouts. They render on GitHub, in Obsidian and in VS Code.
- Diagrams use **Mermaid**. GitHub and Obsidian render it natively. VS Code needs the "Markdown Preview Mermaid Support" extension.
- Answers are hidden inside `<details>` blocks. Try each question before you expand it.
- 🧪 marks a link to a lab. 🎯 marks an exam trap. 🚀 marks pro-level depth you can skip for the associate exams.

---

## Recommended study path

The two exams overlap in power, cooling and facilities. AIIO objective 2.3/2.6 is a small version of APC, so studying them together saves time.

```mermaid
flowchart LR
  A[Phase 0<br/>Fundamentals 01–06<br/>compute, software, network] --> B[Phase 1<br/>NCA-AIIO Domain 1 + 3]
  A --> C[Phase 2<br/>Fundamentals 07–09<br/>power, cooling, facility]
  C --> D[NCA-AIIO Domain 2]
  B --> E[AIIO practice exam → BOOK AIIO]
  D --> E
  C --> F[Phase 3<br/>NCA-APC Domains 1–6<br/>+ tabletop lab]
  E --> F
  F --> G[APC practice exam → BOOK APC]
  G --> H[Phase 4<br/>Pro track: NCP-AII / NCP-AIO]
```

### Suggested 8-week plan (≈8–10 h/week)

| Week | Read | Do (labs) | Output |
|---|---|---|---|
| 1 | Fundamentals 01, 02, glossary | Lab 00 setup, Lab 01 GPU first contact | Can explain CPU vs GPU and AI/ML/DL out loud |
| 2 | Fundamentals 03, 04, 10 | Lab 02 software stack, Lab 03 training vs inference | Can draw the NVIDIA stack from memory |
| 3 | Fundamentals 05, 06 · AIIO Domain 1 notes | Lab 07 multi-GPU NCCL (short paid session) | AIIO D1 checklist ✅ |
| 4 | Fundamentals 07, 08, 09 · AIIO Domain 2 notes | Lab 09 power & thermal telemetry | AIIO D2 checklist ✅ |
| 5 | Fundamentals 11 · AIIO Domain 3 notes | Lab 04 DCGM, Lab 05 K8s, Lab 06 Slurm, Lab 08 MIG | AIIO D3 checklist ✅ |
| 6 | AIIO cheatsheet + practice questions (score ≥ 85% twice) | Redo any weak lab | **Sit NCA-AIIO** |
| 7 | APC Domains 1–4 | Lab 10 tabletop exercises 1–4 | APC D1–D4 checklist ✅ |
| 8 | APC Domains 5–6 · cheatsheet · practice (≥ 85%) | Lab 10 exercises 5–6 | **Sit NCA-APC** |

> [!TIP]
> **How to get deep understanding, not just a pass:**
> 1. Before you read a note, skim its "Check yourself" questions. They tell you what to look for.
> 2. After you read it, close it and explain the topic out loud in 2 minutes (the Feynman test).
> 3. Run the lab, then write down one thing that surprised you at the bottom of the note.
> 4. Do the practice questions under time pressure: 50 questions in 60 minutes is about 70 seconds each.

---

## Exam-day facts (both associate exams)
- 50 multiple-choice questions in 60 minutes, online with remote proctoring.
- NVIDIA doesn't publish the passing score, so aim for **≥ 85%** on the practice questions.
- No calculator questions are expected on APC. AIIO may ask for simple sizing reasoning.
- You can schedule up to 60 days ahead and cancel up to 24 hours before.

## Related notes outside this folder
- [`../AIDataCenter.md`](../AIDataCenter.md): your notes on the AI factory and its economics, which feed Fundamentals 09.
- [`../DataCenterPower.md`](../DataCenterPower.md): your power notes, which feed Fundamentals 07, 08 and 09.

## Official sources
- NCA-AIIO page: https://www.nvidia.com/en-us/learn/certification/ai-infrastructure-operations-associate/
- NCA-AIIO study guide PDF: https://dam-cdn.nvd.orangelogic.com/AssetLink/x874j05hy3m3r2sor84kpvp70750m468.pdf
- NCA-AIIO course: *AI Infrastructure and Operations Fundamentals* (self-paced, ~7 h): https://www.nvidia.com/en-us/training/academy/course-detail/?id=course%3A15139841
- NCA-APC page (blueprint + suggested reading + practice questions): https://www.nvidia.com/en-us/learn/certification/ai-power-and-cooling-associate/
- All NVIDIA certifications: https://www.nvidia.com/en-us/learn/certification/
