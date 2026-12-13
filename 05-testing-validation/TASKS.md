# 05. Testing & Validation: Tasks

Report section 5 · Lead: **R4** · Phase P4 · Rubric: Security & Reliability, Technical Implementation

Write expected results **before** running the test. Record actual results honestly, including failures and their fixes.

## 5.1 Functional testing
- [ ] **TST-01** (R4) Prepare the test case table: ID, description, expected, actual, status, evidence.

| Test | Covers | Done |
|---|---|---|
| TC-01 | Greenbone web login over HTTPS | ☐ |
| TC-02 | Wazuh dashboard login over HTTPS | ☐ |
| TC-03 | Admin role permissions | ☐ |
| TC-04 | Operator can run scans, cannot manage users | ☐ |
| TC-05 | Guest or auditor is read-only | ☐ |
| TC-06 | All feeds Current | ☐ |
| TC-07 | Scan completes and report is generated | ☐ |
| TC-08 | Findings classified by severity with CVSS | ☐ |
| TC-09 | Report export (PDF, CSV or XML) | ☐ |
| TC-10 | Scheduled scan runs by itself | ☐ |
| TC-11 | Agent enrolled and Active | ☐ |
| TC-12 | File change raises an integrity alert | ☐ |
| TC-13 | Failed logins raise an alert | ☐ |
| TC-14 | OpenVAS finding appears as a Wazuh alert | ☐ |
| TC-15 | Blocked host cannot reach restricted ports | ☐ |
| TC-16 | Backup job succeeds | ☐ |
| TC-17 | Restore recovers working data | ☐ |

- [ ] **TST-02** (R4, All) Run all test cases and save evidence.

## 5.2 Performance testing
- [ ] **TST-03** (R4) Measure CPU and memory on both servers, idle and during a scan.
- [ ] **TST-04** (R4) Measure dashboard response time, scan duration and time from finding to Wazuh alert.
- [ ] **TST-05** (R4) Check service availability over an observation window. State the window length.

## 5.3 Failure simulation
- [ ] **TST-06** (R4) Service downtime: stop a Greenbone service and the Wazuh manager. Record detection, recovery steps and time.
- [ ] **TST-07** (R2) Container failure: kill a container and check whether it restarts.
- [ ] **TST-08** (R3) Network interruption: disconnect an agent, reconnect, and check which events arrive.
- [ ] **TST-09** (R4) Reboot both servers and confirm services return without manual steps.
- [ ] **TST-10** (R4) Write the recovery procedure for each scenario and add problems to Annex D.
