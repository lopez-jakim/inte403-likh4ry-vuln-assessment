# MASID: Monitoring, Assessment and Scanning for Intrusions and Defects at PUP Taguig

*A Cybersecurity and Vulnerability Assessment Project Using OpenVAS and Wazuh*

**INTE 403 – Systems Administration & Maintenance**
**Group:** Likh4ry (Group 3)
**Members:** [Member 1], [Member 2], [Member 3], [Member 4]
**Professor:** Louie Carl R. Mandapat, MIT
**Date:** December 2026
**Submission file name:** `INTE403_FinalProject_Likh4ry_MASID.pdf`

> Legend: `[TODO]` = to fill in · `[SCREENSHOT]` = insert evidence · `[OWNER: x]` = person responsible.
> Write in your own words and use your own screenshots. Delete this note before submission.

---

## 1. PROJECT OVERVIEW

### 1.1 Project Title, Group Name & Members, Professor
- Project title: [TODO]
- Group name: Likh4ry
- Members: [TODO – full names]
- Professor: Louie Carl R. Mandapat, MIT

### 1.2 Project Category / Assigned Technology
- Category: Cybersecurity and Vulnerability Assessment
- Technologies: OpenVAS (Greenbone Community Edition) and Wazuh [TODO versions]

### 1.3 Institutional Relevance
#### 1.3.1 What problem in PUP Taguig does this solve?
[TODO – e.g. no formal, recurring vulnerability assessment; limited budget for commercial tools; Data Privacy Act of 2012 (RA 10173) obligations; no continuous monitoring between scans. Add facts you can verify.]
#### 1.3.2 Which office or department benefits?
[TODO – IT staff of the campus DOST laboratory (no separate IT office), Campus Director, academic departments, CCIS, students and staff whose data is protected]
#### 1.3.3 How can this improve campus ICT operations?
[TODO – proactive posture, cost, compliance readiness, capacity building, regular audits, risk-based decisions]

### 1.4 Project Objectives
#### 1.4.1 General Objective
[TODO – one sentence]
#### 1.4.2 Specific Objectives
1. [TODO – deploy OpenVAS]
2. [TODO – deploy Wazuh server and agents]
3. [TODO – integrate OpenVAS findings with Wazuh]
4. [TODO – scan a lab target and classify findings by severity/CVSS]
5. [TODO – implement security controls (RBAC, firewall, TLS)]
6. [TODO – implement and test backup and recovery]
7. [TODO – test performance and failure recovery]
8. [TODO – prepare a PUP Taguig implementation plan]

---

## 2. SYSTEM ARCHITECTURE & DESIGN

### 2.1 System Overview
- 2.1.1 Purpose of the system: [TODO]
- 2.1.2 Main services: [TODO – OpenVAS scanner, GSA, gvmd, feed sync, PostgreSQL; Wazuh manager, indexer, dashboard, agents]
- 2.1.3 Users:

| Role | Access level | Permitted actions | Tool |
|---|---|---|---|
| Security Administrator | Full | [TODO] | OpenVAS + Wazuh |
| IT Operator | Execute + read | [TODO] | [TODO] |
| Auditor / Guest | Read-only | [TODO] | [TODO] |

### 2.2 Architecture Diagram
[DIAGRAM – components and flows between them] `[OWNER: ]`

### 2.3 Network Topology
- 2.3.1 IP addressing

| Host | Role | IP | Network |
|---|---|---|---|
| [TODO] | OpenVAS | | |
| [TODO] | Wazuh server | | |
| [TODO] | Vulnerable target | | |
| [TODO] | Agent endpoint | | |

- 2.3.2 VLANs / subnets: [TODO – if no VLANs, explain how segmentation is done]
- 2.3.3 Ports and protocols

| Port | Protocol | Service | Direction | Purpose |
|---|---|---|---|---|
| 443 | TCP | GSA / Wazuh dashboard | Inbound | [TODO] |
| 1514 / 1515 | TCP | Wazuh agent comms / enrollment | Inbound | [TODO] |
| 55000 | TCP | Wazuh API | Inbound | [TODO] |
| 22 | TCP | SSH | Inbound | [TODO] |
| [TODO] | | | | |

- 2.3.4 Firewall zones: [TODO – management, scanner, target/lab, internet]

### 2.4 Data Flow Explanation
- 2.4.1 How data travels (scan flow, agent log flow): [TODO]
- 2.4.2 User authentication flow: [TODO]
- 2.4.3 Service interactions: [TODO]

---

## 3. INFRASTRUCTURE IMPLEMENTATION

### 3.1 Environment Setup
- 3.1.1 OS used: [TODO]
- 3.1.2 VM / container specifications: [TODO – table of VMs and vCPU/RAM/disk]
- 3.1.3 Hardware requirements: [TODO – minimum and recommended]

### 3.2 Installation & Configuration
- 3.2.1 Installation process (numbered steps with `[SCREENSHOT]`): [TODO]
- 3.2.2 Configuration files: [TODO]
- 3.2.3 Commands used: [TODO]

### 3.3 Service Configuration
- OpenVAS targets, scan configs, tasks, schedules, alerts: [TODO]
- Wazuh agents, groups, decoders/rules, FIM and SCA settings: [TODO]
- OpenVAS → Wazuh integration method: [TODO]
- Firewall rules: [TODO]

---

## 4. SECURITY IMPLEMENTATION

### 4.1 Security Controls
- 4.1.1 Access controls: [TODO – RBAC, least privilege, SSH keys, MFA if any]
- 4.1.2 User permissions: [TODO – permission matrix]
- 4.1.3 Firewall configuration: [TODO – rules and rationale]
- 4.1.4 Encryption methods: [TODO – TLS, certificates, agent-manager encryption, disk]

### 4.2 Risk Assessment
| Threat | Vulnerability | Likelihood | Impact | Mitigation |
|---|---|---|---|---|
| [TODO] | | | | |

### 4.3 Backup & Recovery Strategy
- 4.3.1 Backup schedules (what, how often, retention, location): [TODO]
- 4.3.2 Recovery testing (delete, restore, verify, RTO/RPO): [TODO]
- 4.3.3 Disaster recovery workflow: [TODO – detect → notify → identify → restore → validate → document]

---

## 5. TESTING & VALIDATION

### 5.1 Functional Testing
| TC # | Test case | Expected result | Actual result | Status | Evidence |
|---|---|---|---|---|---|
| TC-01 | [TODO] | | | | |

Suggested coverage: dashboard access, RBAC per role, feed sync, agent connection, scan completes, findings classified, Wazuh alert triggers, report export, scheduled scan, firewall rules, backup, restore.

### 5.2 Performance Testing
| Metric | Idle | During scan | Notes |
|---|---|---|---|
| CPU usage | [TODO] | | |
| Memory usage | | | |
| Response time (dashboard) | | | |
| Service availability | | | |

### 5.3 Failure Simulation
| Scenario | How simulated | Observed impact | Recovery procedure | Recovery time |
|---|---|---|---|---|
| Service downtime | [TODO] | | | |
| Container failure | | | | |
| Network interruption | | | | |

---

## 6. RESULTS & ANALYSIS

### 6.1 System Output
- 6.1.1 Dashboards: [SCREENSHOT]
- 6.1.2 Logs / Wazuh alerts: [SCREENSHOT]
- 6.1.3 Scan results – findings by severity:

| Severity | Count | Example CVE / CVSS | Remediation | Status after rescan |
|---|---|---|---|---|
| Critical | [TODO] | | | |
| High | | | | |
| Medium | | | | |
| Low | | | | |

- 6.1.4 Reports: [TODO – exports and Wazuh summary]

### 6.2 Institutional Impact
- Benefits to PUP Taguig: [TODO]
- Cost efficiency: [TODO – comparison table, realistic costs]
- Scalability: [TODO]
- Maintainability: [TODO]

### 6.3 Conclusion & Reflection
- Key achievements: [TODO]
- Limitations: [TODO]
- Lessons learned and future work: [TODO]

---

## ANNEXES

### Annex A – Installation Guide
Prerequisites · installation commands · dependencies: [TODO]

### Annex B – Configuration Guide
Configuration files · service setup · user management · networking setup: [TODO]

### Annex C – PUP Taguig Implementation Plan
1. Proposed deployment (on-premises server vs cloud VM – compare; consider Data Privacy Act and data residency): [TODO]
2. Hardware requirements: [TODO]
3. Proposed network integration (where the scanner sits, scan windows, approvals): [TODO]
4. Sustainability & maintenance (daily / weekly / monthly / semester tasks, responsible office): [TODO]
5. Estimated deployment cost (if applicable): [TODO]
6. Authorization and scan policy (written approval before scanning production assets): [TODO]

### Annex D – Troubleshooting Guide
| Issue | Error message | Solution applied |
|---|---|---|
| [TODO] | | |

### Annex E – Security Hardening Guide
Firewall rules · password policies · access restrictions · security recommendations: [TODO]

### Annex F – Backup & Restore Procedures
Backup process · recovery process · disaster recovery steps (with commands): [TODO]

### Annex G – Screenshots & System Outputs
Dashboard · service status · terminal commands · logs · monitoring graphs. Number each figure (Figure G.1, G.2, …): [TODO]

---

## Reflection & Peer Evaluation (5% of grade)
- Individual reflection: [TODO – each member]
- Peer evaluation: [TODO – per the professor's form]

## References
[TODO – Greenbone docs, Wazuh docs, RA 10173, any other sources]
