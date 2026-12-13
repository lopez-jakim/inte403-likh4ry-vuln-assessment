# 03. Infrastructure Implementation: Tasks

Report section 3 · Leads: **R2** (OpenVAS), **R3** (Wazuh, integration) · Phase P2-P3 · Rubric: Technical Implementation (25%), System Integration (10%)

Record every command and take screenshots as you go. They feed Annexes A, B, D and G.

## Environment
- [ ] **INF-01** (R2) Create the virtual networks and VMs from AR-01. *Done when:* VMs reach each other as designed and the target has no internet.
- [ ] **INF-02** (All) Install and update the operating systems, set static IPs, hostnames and time sync. Snapshot each VM.
- [ ] **INF-03** (R2) Write 3.1: OS, VM specifications, and minimum/recommended/actual hardware.

## OpenVAS (Greenbone Community Edition)
- [ ] **INF-04** (R2) Install Docker Engine and Compose from the official repository.
- [ ] **INF-05** (R2) Deploy the Greenbone stack using the compose file from the **current** official documentation. The filename and steps may differ from HAKX's.
- [ ] **INF-06** (R2) Set a strong admin password.
- [ ] **INF-07** (R2) Make the web interface reachable from the management network only.
- [ ] **INF-08** (R2) Wait for NVT, SCAP, CERT and GVMD_DATA feeds to show Current. Snapshot the VM.
- [ ] **INF-09** (R2) Configure services to start after a reboot. *Done when:* a reboot needs no manual commands.
- [ ] **INF-10** (R2) Create targets, scan configuration, tasks, a weekly schedule and an alert.
- [ ] **INF-11** (R2) Run unauthenticated and authenticated (credentialed) scans of the lab VMs and compare results.

## Wazuh
- [ ] **INF-12** (R3) Install the Wazuh server, indexer and dashboard. Record the version.
- [ ] **INF-13** (R3) Change the default or generated passwords.
- [ ] **INF-14** (R3) Enroll agents on the monitored hosts and assign groups. *Done when:* agents show Active.
- [ ] **INF-15** (R3) Configure file integrity monitoring, Security Configuration Assessment, vulnerability detection and log collection.
- [ ] **INF-16** (R3) Add at least one custom rule and trigger it (for example, repeated failed SSH logins).

## Integration
- [ ] **INT-01** (R3, R2) Prototype early: export one OpenVAS report (XML) and get one finding into Wazuh.
- [ ] **INT-02** (R3) Automate it: a scheduled script exports new reports (for example with `gvm-tools` or `python-gvm`), converts findings to JSON, and Wazuh reads them as a log source.
- [ ] **INT-03** (R3) Write Wazuh rules that map severity to alert level. *Done when:* a High or Critical finding raises an alert showing host, CVE and CVSS.
- [ ] **INT-04** (R3) Build a dashboard view of OpenVAS findings next to Wazuh events.
- [ ] **INT-05** (R3, optional) Add email or chat notification for Critical findings.

Keep integration credentials outside the script and out of the repository.

## Write-up
- [ ] **INF-17** (R2, R3) 3.2 Installation process, configuration files and commands, in numbered steps with figures.
- [ ] **INF-18** (R2, R3) 3.3 Service configuration: scan settings, agents, rules, integration, firewall rules.
- [ ] **INF-19** (R4) Follow the written steps on a clean VM or snapshot and note anything missing.
