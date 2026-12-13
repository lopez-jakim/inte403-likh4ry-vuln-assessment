# 02. System Architecture & Design: Tasks

Report section 2 · Lead: **R2** with **R3** · Phase P1 · Rubric: Technical Implementation, System Integration

## Proposed lab (confirm in AR-01)

| VM | Role | Starting size |
|---|---|---|
| `openvas` | Ubuntu Server LTS, Greenbone containers | 4 vCPU, 8 GB, 60 GB |
| `wazuh` | Wazuh manager, indexer, dashboard | 4 vCPU, 8 GB, 50 GB |
| `agent-linux` | Monitored endpoint and scan target | 1-2 vCPU, 2 GB, 25 GB |
| `target` | Deliberately vulnerable VM, isolated, no internet | 1 vCPU, 1-2 GB, 20 GB |

Sizes are starting points. Check them against current Greenbone and Wazuh documentation. A Windows agent is a useful addition if hardware allows.

## Tasks
- [ ] **AR-01** (R2, R3) Decide hypervisor, VM list, sizes and versions. *Done when:* it fits the hardware from OV-02.
- [ ] **AR-02** (R2) 2.1.1-2.1.2 Purpose and main services (scanner, web interface, gvmd, feed sync, database; Wazuh manager, indexer, dashboard, agents).
- [ ] **AR-03** (R4) 2.1.3 Users table: Security Administrator, IT Operator, Auditor/Guest, with permissions in **both** OpenVAS and Wazuh.
- [ ] **AR-04** (R3) 2.2 Architecture diagram showing components and flows. *Done when:* it matches the built system (recheck after M3).
- [ ] **AR-05** (R2) 2.3.1 IP addressing table, static addresses.
- [ ] **AR-06** (R2) 2.3.2 Segmentation: management, scan/lab and isolated target networks. Explain if VLANs are not used.
- [ ] **AR-07** (R3) 2.3.3 Ports and protocols table. Candidates: 22 SSH, 443 (both web interfaces), 9392 Greenbone, 1514/1515 Wazuh agent traffic and enrollment, 55000 Wazuh API, 9200 indexer (not exposed outside the server), outbound DNS and feed/update ports. Verify each against the running system.
- [ ] **AR-08** (R2) 2.3.4 Firewall zones and which zone may reach which.
- [ ] **AR-09** (R3) 2.4.1 Data flow: scan flow, agent log flow, and findings export into Wazuh.
- [ ] **AR-10** (R4) 2.4.2 Authentication flow for each web interface and for agent enrollment.
- [ ] **AR-11** (R3) 2.4.3 Service interactions.
