# Group Likh4ry final project: rules

INTE 403 final project, Group Likh4ry (Group 3). OpenVAS and Wazuh vulnerability assessment and monitoring lab for PUP Taguig.

## Locked decisions (14 December 2026)
- Deadline: Friday, 18 December 2026. Sprint 14-17 December.
- Members: Jakim D. Lopez, Zyra Joy O. Niones, Annie Rose S. Raquem, Kalelle Mae B. Victorio. One is the execution lead (all technical work); the others do report review, institutional write-up and defense. Do not name the execution lead in any file.
- System name: MASID (Monitoring, Assessment and Scanning for Intrusions and Defects), chosen by the group on 14 December 2026. Title: "MASID: Monitoring, Assessment and Scanning for Intrusions and Defects at PUP Taguig". Submission filename: `INTE403_FinalProject_Likh4ry_MASID.pdf`.
- Host: Ubuntu Desktop, 22.7 GiB RAM, VirtualBox. Guests: Ubuntu Server 24.04 LTS only.
- Network: NAT (adapter 1) and Host-Only `vboxnet0` 192.168.56.0/24 (adapter 2).
  - `openvas-srv` .10: 6 GB, 4 vCPU, 60 GB
  - `wazuh-srv` .20: 6 GB, 4 vCPU, 50 GB
  - `pup-target-web` .30: 2 GB, 2 vCPU, 25 GB; NAT disabled after setup
- Defense: a 5-7 minute recorded video on Google Classroom, six parts in the template's order, demo-heavy. Plan: `08-submission-and-defense/VIDEO_PRESENTATION_PLAN.md`.
- `PROJECT_PLAN.md` wins where an older file disagrees.

## Working rules
- After each **verified** milestone, update `Likh4ry_Report_Skeleton.md` for that milestone only. Record only what was actually run and observed.
- Save screenshots as `<section-folder>/evidence/TASKID_desc.png`.
- Task files are `<section-folder>/<NAME>_TASKS.md`; tick a task only when verified.
- Never commit credentials, keys, VM images or the two reference PDFs. No passwords in scripts, docs or screenshots.
- HAKX's PDF is another group's work: do not copy its text or figures.
- Scan only the three lab VMs. Never scan campus or third-party systems.

## Scripts
- `scripts/00_create_vms.sh`: host; creates the VMs and `01-base-clean` snapshots.
- `scripts/01_deploy_openvas.sh`: inside `openvas-srv`; deploys Greenbone.
- `scripts/02_deploy_wazuh.sh`: inside `wazuh-srv`; installs the Wazuh all-in-one. Run before 03.
- `scripts/03_setup_target.sh`: inside `pup-target-web`, while NAT is on; installs the Wazuh agent and the intentionally weak test services.
- Scripts must stay safe to re-run.
