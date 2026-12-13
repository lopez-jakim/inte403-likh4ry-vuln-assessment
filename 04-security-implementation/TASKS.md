# 04. Security Implementation: Tasks

Report section 4 · Lead: **R4** · Phase P3 · Rubric: Security & Reliability (15%)

## Authorization (do this before the first scan)
- [ ] **SEC-01** (R4) Write a short scan authorization: which hosts may be scanned, by whom, when. Lab VMs and group-owned devices only. No campus or third-party systems without written approval.

## 4.1 Security controls
- [ ] **SEC-02** (R4) Access controls: separate named accounts, role-based access and least privilege in OpenVAS and Wazuh, SSH keys, MFA if available.
- [ ] **SEC-03** (R4) Permission matrix, tested by logging in as each role.
- [ ] **SEC-04** (R4) Firewall: default deny inbound, allow only the ports in AR-07 from the right zones. **Docker-published ports can bypass UFW**, so restrict them through bind addresses or the `DOCKER-USER` chain. *Done when:* a connection from a blocked host actually fails.
- [ ] **SEC-05** (R4) Encryption: HTTPS on both web interfaces, encrypted agent traffic, protected backups. Note the certificate type and its limits.
- [ ] **SEC-06** (R4) Password policy and host hardening (disable SSH root and password login, automatic security updates).
- [ ] **SEC-07** (R4) Scan our own servers, fix what is reasonable, rescan and record the difference.

## 4.2 Risk assessment
- [ ] **SEC-08** (R4) Risk table with threat, vulnerability, likelihood, impact and mitigation. Cover at least: unauthorized dashboard access, brute force, stolen scan credentials, feed corruption or outdated feeds, data loss, unauthorized scanning, scans disrupting fragile devices, leaked vulnerability reports.

## 4.3 Backup and recovery
- [ ] **SEC-09** (R4, R2, R3) List what must be backed up: Greenbone database and volumes, compose file, Wazuh configuration, rules, keys and indexed data, integration script.
- [ ] **SEC-10** (R4) Write backup scripts and schedule them. Set frequency, retention and an off-VM location.
- [ ] **SEC-11** (R4) Recovery test: destroy data, restore it, and check scans, reports and agents still work. Record recovery time and data lost (compare with target RTO/RPO).
- [ ] **SEC-12** (R4) Disaster recovery workflow: detect, notify, identify, restore, validate, document, with the responsible role for each step.
