# Project Plan: Group Likh4ry (Group 3)

**Course:** INTE 403, Systems Administration & Maintenance (BSIT 4-1, 1st semester 2026-2027)
**Instructor:** Louie Carl R. Mandapat, MIT
**Topic:** Cybersecurity and Vulnerability Assessment
**Suggested tools:** OpenVAS / Wazuh
**Plan status:** Decisions locked 14 December 2026
**System name:** MASID (Monitoring, Assessment and Scanning for Intrusions and Defects at PUP Taguig)
**Deadline:** Friday, 18 December 2026
**Submission filename:** `INTE403_FinalProject_Likh4ry_MASID.pdf`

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
| Technical Implementation | 25% | [03](03-infrastructure-implementation/INFRASTRUCTURE_TASKS.md) |
| Institutional Relevance | 20% | [01](01-project-overview/OVERVIEW_TASKS.md), [06](06-results-analysis/RESULTS_TASKS.md), Annex C in [07](07-annexes/ANNEXES_TASKS.md) |
| Security & Reliability | 15% | [04](04-security-implementation/SECURITY_TASKS.md), [05](05-testing-validation/TESTING_TASKS.md) |
| Documentation & Annexes | 15% | [07](07-annexes/ANNEXES_TASKS.md) and every section folder |
| System Integration | 10% | Integration tasks in [03](03-infrastructure-implementation/INFRASTRUCTURE_TASKS.md), [02](02-architecture-design/ARCHITECTURE_TASKS.md) |
| Presentation & Defense | 10% | [08](08-submission-and-defense/SUBMISSION_TASKS.md) |
| Reflection & Peer Evaluation | 5% | [08](08-submission-and-defense/SUBMISSION_TASKS.md) |

The template also expects the system to be deployable at PUP Taguig, follow best practices, be documented and maintainable by future ICT staff, and simulate real IT operations.

## 4. Work folders

| Folder | Report section | Task IDs |
|---|---|---|
| [01-project-overview](01-project-overview/OVERVIEW_TASKS.md) | 1 | OV |
| [02-architecture-design](02-architecture-design/ARCHITECTURE_TASKS.md) | 2 | AR |
| [03-infrastructure-implementation](03-infrastructure-implementation/INFRASTRUCTURE_TASKS.md) | 3 | INF, INT |
| [04-security-implementation](04-security-implementation/SECURITY_TASKS.md) | 4 | SEC |
| [05-testing-validation](05-testing-validation/TESTING_TASKS.md) | 5 | TST |
| [06-results-analysis](06-results-analysis/RESULTS_TASKS.md) | 6 | RES |
| [07-annexes](07-annexes/ANNEXES_TASKS.md) | Annexes A-G | ANX |
| [08-submission-and-defense](08-submission-and-defense/SUBMISSION_TASKS.md) | Submission, defense, reflection | SUB |

## 5. Team and roles

**Members:** Jakim D. Lopez, Zyra Joy O. Niones, Annie Rose S. Raquem, Kalelle Mae B. Victorio

| Role | Leads |
|---|---|
| Execution lead (technical execution) | 02, 03, 04, 05, technical parts of 06 and 07, submission |
| Review, institutional write-up, defense (three members) | Shared: 01, 06 impact, Annex C, 08 |

The task files still carry role tags from the first draft. Read **R2, R3 and R4** as the execution lead, and **R1** as the three teammates with the execution lead. Where a task says "All", all four members take part.

Every member writes their own reflection and rehearses the defense.

## 6. Lab environment

Host: Ubuntu Desktop, 22.7 GiB RAM, Oracle VirtualBox. All VMs run Ubuntu Server 24.04 LTS. Adapter 1 is NAT, Adapter 2 is Host-Only (`vboxnet0`, 192.168.56.0/24, host at .1).

| VM | IP | RAM | vCPU | Disk | Purpose |
|---|---|---|---|---|---|
| `openvas-srv` | 192.168.56.10 | 6 GB | 4 | 60 GB | Greenbone Community Edition |
| `wazuh-srv` | 192.168.56.20 | 6 GB | 4 | 50 GB | Wazuh manager, indexer, dashboard |
| `pup-target-web` | 192.168.56.30 | 2 GB | 2 | 25 GB | Wazuh agent and intentionally vulnerable test services |

NAT on `pup-target-web` is disabled **after** its setup is complete and **before** vulnerable services are left running for scans.

## 7. Four-day sprint

| Date | Phases | Work (execution lead) | Teammates | Milestone (exit check) |
|---|---|---|---|---|
| Mon 14 Dec | P0, P1, P2 starts | Create VMs, deploy OpenVAS, start feed sync, design tables | Read the plan, start 1.3 and Annex C | **M0** VMs reachable, **M1** design agreed, feed sync running |
| Tue 15 Dec | P2 | Install Wazuh, enroll agent, set up target, first scan | Draft section 1 | **M2** A scan completes and the agent reports to Wazuh |
| Wed 16 Dec | P3, P4 starts | Integration, hardening, backup scripts | Draft Annex C and 6.2 | **M3** OpenVAS findings appear as Wazuh alerts |
| Thu 17 Dec | P4, P5 | Tests, restore and failure drills, results, annexes | Review full draft, reflections, rehearse | **M4** tests run, **M5** draft reviewed |
| Thu 17 Dec | P6 | Record demo clips | Record slide segments, edit video | **M5b** video edited, 5-7 min |
| Fri 18 Dec | P6 | Export PDF, final check, submit | Upload video, final read | **M6** PDF and video submitted |

**Critical path:** VMs → Greenbone install and feed sync → first scan → integration → testing → write-up.

After each verified milestone, save the evidence and update `Likh4ry_Report_Skeleton.md`. Do not leave the writing to Thursday.

**If behind:** keep, in order, a working scan, a Wazuh agent with alerts, the integration, backup/restore, and the report. Drop optional items first (INT-04, INT-05, MFA, extra dashboards).

## 8. Project risks

| Risk | Effect | Response |
|---|---|---|
| The three VMs need 14 GB of the host's 22.7 GiB | Host swaps or VMs stall | Close other apps and VMs; start only the VMs a task needs |
| Feed sync is slow or fails | No scan results | Start Monday; snapshot after the first good sync |
| Wazuh gets 6 GB, likely below its recommended all-in-one size | Indexer is slow or stops | Check current Wazuh requirements, watch memory, reduce indexer heap if needed |
| Docker-published ports bypass UFW | Firewall claims are wrong | Bind to the management IP; test from a blocked host (SEC-04) |
| Integration takes longer than planned | M3 slips | Prototype early (INT-01); fall back to manual report import |
| Vulnerable target exposed beyond the lab | Compromise | Disable its NAT; no bridged adapter |
| Scanning devices without permission | Legal and ethical breach | Scan only our own lab VMs; record authorization (SEC-01) |
| One person does all technical work | Schedule and defense risk | Commit notes daily; walk teammates through the system on Thursday |

## 9. Definition of done

A task is done when it works, its evidence is saved, its report section is written, and a teammate has reviewed the write-up.

Save screenshots as `<section-folder>/evidence/TASKID_desc.png`, for example `03-infrastructure-implementation/evidence/INF-08_feed-status.png`. Never commit passwords, private keys or real personal data.

## 10. Gaps in the HAKX reference to avoid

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

## 11. To confirm with the instructor

- [x] Group decision: system name is MASID (14 December 2026)

- [x] Defense format: a 5-7 minute recorded video, uploaded to Google Classroom (announced 14 December 2026). See [08-submission-and-defense/VIDEO_PRESENTATION_PLAN.md](08-submission-and-defense/VIDEO_PRESENTATION_PLAN.md).
- [ ] Video upload deadline (assumed the same as the report, 18 December 2026)
- [x] Filename: single underscore, `INTE403_FinalProject_Likh4ry_MASID.pdf`. The double underscore on the template page is a typo; past groups' submissions use one underscore.
- [ ] Are both OpenVAS and Wazuh required, or is one enough? (This plan assumes both.)
- [ ] Is a peer evaluation form provided?
