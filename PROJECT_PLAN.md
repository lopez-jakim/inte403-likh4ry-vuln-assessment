# Project Plan: Group Likh4ry (Group 3)

**Course:** INTE 403, Systems Administration & Maintenance (BSIT 4-1, 1st semester 2026-2027)
**Instructor:** Louie Carl R. Mandapat, MIT
**Topic:** Cybersecurity and Vulnerability Assessment
**Suggested tools:** OpenVAS / Wazuh
**Plan status:** Draft for team and project manager review (12 December 2026)

## 1. Sources and how they are used

| File | What it is | How this plan uses it |
|---|---|---|
| `Project Template & Assigned Topics - INTE 403-SAM.pdf` | Official template, rubric and submission format | The graded requirements |
| `INTE403_HAKX_Finals_Project_Documentation.pdf` | Group HAKX's documentation (June 2026) on an OpenVAS VAPT framework | Reference for structure and depth |
| `Likh4ry_Report_Skeleton.md` | Our report outline | Where the finished content goes |

**HAKX is another group's work.** Follow the approach, but write our own text, run our own commands and take our own screenshots.

## 2. Goal and scope

Deploy a lab system on which OpenVAS (Greenbone Community Edition) finds vulnerabilities and Wazuh monitors hosts continuously, connect the two, and document how PUP Taguig could run it.

**In scope:** OpenVAS, Wazuh server and agents, OpenVAS-to-Wazuh integration, access control, hardening, backup and recovery, testing, documentation, defense.

**Out of scope:** scanning PUP production systems, exploiting findings, commercial tools.

HAKX lists Wazuh only as a future recommendation (Annex E.4). Building it is our main difference.

## 3. Rubric coverage

| Criterion | Weight | Where it is earned |
|---|---|---|
| Technical Implementation | 25% | [03](03-infrastructure-implementation/TASKS.md) |
| Institutional Relevance | 20% | [01](01-project-overview/TASKS.md), [06](06-results-analysis/TASKS.md), Annex C in [07](07-annexes/TASKS.md) |
| Security & Reliability | 15% | [04](04-security-implementation/TASKS.md), [05](05-testing-validation/TASKS.md) |
| Documentation & Annexes | 15% | [07](07-annexes/TASKS.md) and every section folder |
| System Integration | 10% | Integration tasks in [03](03-infrastructure-implementation/TASKS.md), [02](02-architecture-design/TASKS.md) |
| Presentation & Defense | 10% | [08](08-submission-and-defense/TASKS.md) |
| Reflection & Peer Evaluation | 5% | [08](08-submission-and-defense/TASKS.md) |

The template also expects the system to be deployable at PUP Taguig, follow best practices, be documented and maintainable by future ICT staff, and simulate real IT operations.

## 4. Work folders

| Folder | Report section | Task IDs |
|---|---|---|
| [01-project-overview](01-project-overview/TASKS.md) | 1 | OV |
| [02-architecture-design](02-architecture-design/TASKS.md) | 2 | AR |
| [03-infrastructure-implementation](03-infrastructure-implementation/TASKS.md) | 3 | INF, INT |
| [04-security-implementation](04-security-implementation/TASKS.md) | 4 | SEC |
| [05-testing-validation](05-testing-validation/TASKS.md) | 5 | TST |
| [06-results-analysis](06-results-analysis/TASKS.md) | 6 | RES |
| [07-annexes](07-annexes/TASKS.md) | Annexes A-G | ANX |
| [08-submission-and-defense](08-submission-and-defense/TASKS.md) | Submission, defense, reflection | SUB |

## 5. Roles (proposed for four members)

| Role | Name | Leads |
|---|---|---|
| **R1** Project lead and documentation | ______ | 01, 06, 07, 08 |
| **R2** OpenVAS engineer | ______ | OpenVAS parts of 02 and 03 |
| **R3** Wazuh and integration engineer | ______ | Wazuh and integration parts of 02 and 03 |
| **R4** Security and QA | ______ | 04, 05 |

Everyone captures evidence for their own tasks, writes a reflection and rehearses the defense.

## 6. Phases and milestones

The deadline is "before Finals examination". No date is given, so fill in the dates and compress the weeks if needed.

| Phase | Suggested timing | Work | Milestone (exit check) | Date |
|---|---|---|---|---|
| P0 Kickoff | Days 1-3 | Roles, hardware check, title | **M0** Owners assigned, hardware confirmed | ____ |
| P1 Design | Week 1 | 01, 02 | **M1** Diagram, IP plan, VM sizes agreed | ____ |
| P2 Build | Weeks 2-3 | 03 | **M2** A scan completes and an agent reports to Wazuh | ____ |
| P3 Integrate and secure | Week 3 | INT, 04 | **M3** OpenVAS findings appear as Wazuh alerts | ____ |
| P4 Test | Week 4 | 05 | **M4** All test cases run, evidence saved | ____ |
| P5 Write up | Week 5 | 06, 07 | **M5** Full draft reviewed | ____ |
| P6 Deliver | Final days | 08 | **M6** PDF submitted, defense rehearsed | ____ |

**Critical path:** hardware → VMs → Greenbone install and feed sync → first scan → integration → testing → write-up. Start the feed sync early because the first one can take hours.

Write each report section while doing the work. Do not leave all writing to P5.

## 7. Project risks

| Risk | Effect | Response |
|---|---|---|
| Host hardware cannot run all VMs at once | Build stalls | Check at P0. Split VMs across two members' laptops on one network, or use smaller lab targets |
| Feed sync is slow or fails | No scan results | Sync early, keep a VM snapshot after the first good sync |
| OpenVAS and Wazuh both want port 443 | One dashboard fails to start | Put them on separate VMs |
| Docker-published ports bypass UFW | Firewall claims are wrong | Test from a blocked host (SEC-04) |
| No ready-made OpenVAS-to-Wazuh connector assumed | Integration takes longer | Prototype early (INT-01); fall back to manual report import |
| Scanning devices without permission | Legal and ethical breach | Scan only our own lab VMs; record authorization (SEC-01) |
| Only one person knows a component | Defense and schedule risk | Pair on each component, keep notes in this repo |

## 8. Definition of done

A task is done when it works, its evidence is saved, its report section is written, and a second member has checked it.

Suggested evidence location: an `evidence/` folder inside each work folder, with files named `TASKID_short-description.png`. Never commit passwords, private keys or real personal data.

## 9. Gaps in the HAKX reference to avoid

| Gap seen in HAKX | What we do instead |
|---|---|
| Says VMware in some places and VirtualBox in others | State one hypervisor and version throughout |
| VM specs, minimum hardware and Annex C give different figures without explanation | One sizing table with minimum, recommended and actual |
| Architecture diagram heading has no visible text description | Diagram plus a written explanation |
| No performance testing results (template 5.2) | Measure CPU, memory, response time, availability |
| Results describe the report format but show no findings counts | Severity table with real CVEs, remediation and rescan |
| Backup test uses a sample text file | Back up and restore real OpenVAS and Wazuh data |
| Firewall test relies on `ufw status` | Attempt connections from allowed and blocked hosts |
| Sample password `'password'` in commands; 8 characters, no expiry | Strong unique passwords, never written in the report |
| Troubleshooting suggests deleting the dpkg lock file | Find and wait for or stop the process holding the lock |

These come from a text extraction of the PDF. Figures were not reviewed, so check them in the PDF before repeating any of these points to others.

## 10. To confirm with the team or instructor

- [ ] Exact submission date and defense date
- [ ] Member names and role assignments
- [ ] System name for the title and filename
- [ ] Are both OpenVAS and Wazuh required, or is one enough? (This plan assumes both.)
- [ ] Is a peer evaluation form provided?
- [ ] Is a live demo expected at the defense?
