# 02. System Architecture & Design: Tasks

Report section 2 · Lead: **Execution lead** · Phase P1 (Mon 14 Dec) · Rubric: Technical Implementation, System Integration

## Locked lab design

Host: Ubuntu Desktop (22.7 GiB RAM), Oracle VirtualBox. All VMs run Ubuntu Server 24.04 LTS.

| VM | IP (Host-Only) | RAM | vCPU | Disk | Role |
|---|---|---|---|---|---|
| `openvas-srv` | 192.168.56.10 | 6 GB | 4 | 60 GB | Greenbone Community Edition (containers) |
| `wazuh-srv` | 192.168.56.20 | 6 GB | 4 | 50 GB | Wazuh manager, indexer, dashboard |
| `pup-target-web` | 192.168.56.30 | 2 GB | 2 | 25 GB | Wazuh agent, intentionally vulnerable test services, scan target |

| Network | Range | Used for |
|---|---|---|
| Adapter 1, NAT | assigned by VirtualBox | Updates and feed downloads. Disabled on `pup-target-web` after setup |
| Adapter 2, Host-Only `vboxnet0` | 192.168.56.0/24, host .1 | Administration, web interfaces, scans, agent traffic |

Management and scan traffic share one flat network. Report this as a lab limitation: there are no VLANs, and separation relies on bind addresses and host firewalls.

## Tasks
- [x] **AR-01** Hypervisor, VM list, sizes and addresses decided (14 Dec).
- [ ] **AR-02** 2.1.1-2.1.2 Purpose and main services (scanner, web interface, gvmd, feed sync, database; Wazuh manager, indexer, dashboard, agent).
- [ ] **AR-03** 2.1.3 Users table: Security Administrator, IT Operator, Auditor/Guest, with permissions in **both** OpenVAS and Wazuh.
- [ ] **AR-04** 2.2 Architecture diagram showing the host, three VMs, both networks and data flows. *Done when:* it matches the built system (recheck after M3).
- [ ] **AR-05** 2.3.1 IP addressing table from the design above, confirmed with `ip addr` on each VM.
- [ ] **AR-06** 2.3.2 Segmentation: NAT and Host-Only networks, why there are no VLANs, and the isolated-from-internet state of the target.
- [ ] **AR-07** 2.3.3 Ports and protocols table. Candidates: 22 SSH, 443 (both web interfaces), 9392 Greenbone, 1514/1515 Wazuh agent traffic and enrollment, 55000 Wazuh API, 9200 indexer (not exposed outside the server), outbound DNS and update ports. Verify each with `ss -tlnp` on the running system.
- [ ] **AR-08** 2.3.4 Firewall zones (host, management/scan network, NAT egress) and which may reach which.
- [ ] **AR-09** 2.4.1 Data flow: scan flow, agent log flow, and findings export into Wazuh.
- [ ] **AR-10** 2.4.2 Authentication flow for each web interface, SSH and agent enrollment.
- [ ] **AR-11** 2.4.3 Service interactions.

Screenshots: `02-architecture-design/evidence/TASKID_desc.png`
