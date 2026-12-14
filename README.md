# Likh4ry: INTE 403 Final Project

Vulnerability assessment and security monitoring lab for PUP Taguig, built with **OpenVAS (Greenbone Community Edition)** and **Wazuh**.

INTE 403, Systems Administration & Maintenance · Group Likh4ry (Group 3) · Instructor: Louie Carl R. Mandapat, MIT

**Due Friday, 18 December 2026** as `INTE403_FinalProject___likh4ry_[SystemName].pdf`

| Member | Role |
|---|---|
| Jakim D. Lopez | Execution lead (all technical work) |
| Zyra Joy O. Niones | Report review, institutional write-up, defense |
| Annie Rose S. Raquem | Report review, institutional write-up, defense |
| Kalelle Mae B. Victorio | Report review, institutional write-up, defense |

## What it does

OpenVAS scans a test server for known weaknesses. Wazuh watches that server continuously. OpenVAS findings are fed into Wazuh so both can be seen in one place.

## Architecture (three VirtualBox VMs)

```
Ubuntu host (192.168.56.1)
  |
  |  Host-Only network 192.168.56.0/24
  +-- openvas-srv     .10   OpenVAS / Greenbone      --scans-->  .30
  +-- wazuh-srv       .20   Wazuh manager + dashboard <--agent--  .30
  +-- pup-target-web  .30   Test web server with deliberate weaknesses
```

Each VM also has a NAT adapter for downloads. It is switched off on the test server after setup.

## Sprint milestones

| Date | Milestone |
|---|---|
| Mon 14 Dec | VMs ready, design agreed, OpenVAS feed sync started |
| Tue 15 Dec | First scan completes, test server reports to Wazuh |
| Wed 16 Dec | OpenVAS findings appear as Wazuh alerts |
| Thu 17 Dec | Tests done, full draft reviewed, defense rehearsed |
| Fri 18 Dec | Final PDF submitted |

These are targets. Progress is shown by the ticked boxes in the task files.

## Directory map

| Path | Contents |
|---|---|
| [PROJECT_PLAN.md](PROJECT_PLAN.md) | Scope, rubric, team, schedule, risks |
| [Likh4ry_Report_Skeleton.md](Likh4ry_Report_Skeleton.md) | The report being filled in |
| [01](01-project-overview/OVERVIEW_TASKS.md) | Project overview |
| [02](02-architecture-design/ARCHITECTURE_TASKS.md) | Architecture and design |
| [03](03-infrastructure-implementation/INFRASTRUCTURE_TASKS.md) | Installation and integration |
| [04](04-security-implementation/SECURITY_TASKS.md) | Security, risk, backup |
| [05](05-testing-validation/TESTING_TASKS.md) | Testing |
| [06](06-results-analysis/RESULTS_TASKS.md) | Results and impact |
| [07](07-annexes/ANNEXES_TASKS.md) | Annexes A-G |
| [08](08-submission-and-defense/SUBMISSION_TASKS.md) | Submission, defense, reflection |
| `scripts/` | Lab setup scripts |

## For teammates: where to contribute

| Section | What to write | Draft in | Draft by |
|---|---|---|---|
| [01 Overview](01-project-overview/OVERVIEW_TASKS.md) | Campus problem, who benefits, objectives (OV-05 to OV-11) | `01-project-overview/DRAFT.md` | Tue 15 |
| [Annex C](07-annexes/ANNEXES_TASKS.md) | PUP Taguig deployment plan and costs (ANX-C) | `07-annexes/DRAFT_annex-c.md` | Wed 16 |
| [06 Results](06-results-analysis/RESULTS_TASKS.md) | Benefits and cost comparison (RES-07 to RES-09) | `06-results-analysis/DRAFT.md` | Wed 16 |
| [08 Defense](08-submission-and-defense/SUBMISSION_TASKS.md) | Slides, likely questions, reflections | `08-submission-and-defense/DRAFT.md` | Thu 17 |

- Cite a source for every factual claim about PUP or about prices.
- Write in your own words. The HAKX document is another group's work.
- Send drafts to Jakim, who merges them into the report.

## Rules

- Never commit passwords, keys, VM images or the course PDFs.
- Screenshots go in `<section-folder>/evidence/TASKID_desc.png`, with no passwords visible.
- Only our own lab VMs are scanned.

## Lab setup (execution lead)

```bash
./scripts/00_create_vms.sh        # on the Ubuntu host, as your normal user
scp scripts/01_deploy_openvas.sh likh4ry@192.168.56.10:/tmp/
ssh -t likh4ry@192.168.56.10 'bash /tmp/01_deploy_openvas.sh'
```
