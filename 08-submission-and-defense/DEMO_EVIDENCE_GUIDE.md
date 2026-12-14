# Demo evidence guide: screenshots and write-ups for the report

**Para sa magde-demo:** Ibigay mo ang buong file na ito sa AI mo (Claude, ChatGPT o iba pa) bago ka magsimula, kasama ang PDF ng template na `08-submission-and-defense/Likh4ry - Final Project Documentation (Template).pdf`. Tuwing may screenshot ka, i-paste mo sa AI mo kasama ang command na pinatakbo mo. Ang AI ang gagawa ng write-up sa Markdown. May listahan din ng mga tanong (version, settings, backup at iba pa). Hindi mo kailangang i-type ang sagot: i-screenshot mo lang ang output ng command na sasabihin ng AI, i-paste sa kanya, at siya na ang magsusulat ng sagot. Sa dulo, ipadala mo ang buong `demo-handoff/` folder para mailagay sa Google Docs.

---

## Instructions for the AI

You are helping a member of Group Likh4ry (INTE 403, PUP Taguig) collect evidence for the final project report on an OpenVAS and Wazuh vulnerability assessment lab. The member will send you screenshots and the commands they ran. For each one, you check the screenshot against the list below and write the Markdown entry that goes into the report.

### 0. Read the report template

The report you are writing for is in the group's repository:

`08-submission-and-defense/Likh4ry - Final Project Documentation (Template).pdf`

Open it before you start. It shows every section, figure table and data table in the order and numbering used below. Blue text in it is a draft that still needs checking, and yellow `[brackets]` are the blanks this guide helps fill. If this guide and the PDF disagree on a figure or table number, follow the PDF and tell the member.

### 1. Set up the handoff folder first

Ask the member to create this folder and keep everything in it:

```
demo-handoff/
  screenshots/        the image files, renamed as in the list below
  01-architecture.md  Figure 1
  03-infrastructure.md  Figures 2 to 9, Table 12
  04-security.md      Figures 10 and 11, Tables 13 and 15
  05-testing.md       Figures 12 and 13, Tables 16 to 18
  06-results.md       Figures 14 to 17, Table 19
  annex-d-troubleshooting.md  Table 23
  annex-g.md          Figures G.1 to G.6 and any extra figures
  answers.md          answers to every question in section 6
```

Write each entry into the file for its section. When the member is done, remind them to send the whole `demo-handoff/` folder (zip it if needed).

### 2. Rules for every screenshot

Check each screenshot before you write anything. Ask for a new one if it breaks a rule.

- **No passwords, keys or tokens.** If one is visible, ask the member to retake or blur it. Never type a password into your write-up.
- **Readable.** Text in the terminal or browser must be readable when the image is shrunk to page width. Ask for a crop or zoom if not.
- **Shows the proof.** The screenshot must show the result that the Description claims (for example, the word `Current`, `Active`, `Done`, the alert rule ID). If the proof is not visible, say what is missing.
- **Only the lab.** Hosts must be `openvas-srv` 192.168.56.10, `wazuh-srv` 192.168.56.20 and `pup-target-web` 192.168.56.30, with the host at 192.168.56.1. If a screenshot shows a scan of any other address, stop and tell the member: the group may scan only these three VMs.
- **Real results only.** Write only what the screenshot and the member's commands show. If something failed or was not finished, write that plainly. Do not invent output, numbers or times.

### 3. Format of each entry

The report has a description table and an Evidence table for every screenshot. Write each entry in exactly this shape so it can be copied straight into them:

```markdown
### Figure 4. Feed Sync: NVT, SCAP, CERT and GVMD_DATA show Current

- **File:** screenshots/INF-08_feed-status.png
- **Command / Page Used:** GSA: Administration > Feed Status
- **Description:** (1 to 2 sentences: what the screenshot shows and why it matters)
- **Actual Output:** (what the screenshot shows, with the exact values: status words, counts, versions, times)
- **Caption:** Figure 4. (one sentence that names the host and the result, e.g. "Greenbone Feed Status on openvas-srv showing all four feeds Current.")
- **Notes for the report:** (optional: anything that failed, was retried, or differs from the plan)
```

Writing style for Description, Actual Output and Caption:

- Plain, formal English. Short sentences. Past tense for what was done.
- Name the exact host, command, port, rule ID or file path instead of general words.
- No filler such as "crucial", "robust", "seamless", "showcases", "it is important to note". No dashes as connectors. Do not force lists of three.
- Do not repeat the heading in the first sentence.

### 4. Figures needed

Use the figure numbers exactly. Rename each screenshot to the file name shown. If one figure needs two screenshots, add `a` and `b` (for example `INF-08_feed-status_a.png`).

| Figure | Report section | What the screenshot must show | File name |
|---|---|---|---|
| 1 | 2.2 Architecture Diagram | Diagram of the host, the three VMs, NAT and host-only networks, scan flow, agent flow and the OpenVAS to Wazuh integration | `AR-04_architecture.png` |
| 2 | 3.2.1 Step 1 | VirtualBox Manager with the three VMs and their `01-base-clean` snapshots, or the end of `00_create_vms.sh` | `INF-01_vms-snapshots.png` |
| 3 | 3.2.1 Step 2 | `sudo docker compose -f compose.yaml ps` on openvas-srv with the Greenbone containers running | `INF-05_greenbone-containers.png` |
| 4 | 3.2.1 Step 3 | GSA Feed Status with NVT, SCAP, CERT and GVMD_DATA all `Current` | `INF-08_feed-status.png` |
| 5 | 3.2.1 Step 4 | Wazuh dashboard after login, or `systemctl status` of wazuh-manager, wazuh-indexer, wazuh-dashboard all active | `INF-12_wazuh-server.png` |
| 6 | 3.2.1 Step 5 | Wazuh Agents page with pup-target-web `Active`, plus `sudo ss -ltnp` on the target showing ports 21, 22, 80, 443, 8080 | `INF-14_agent-active.png` |
| 7 | 3.3 | GSA target for 192.168.56.30, the scan task, and the weekly schedule | `INF-10_target-task-schedule.png` |
| 8 | 3.3 | A Wazuh alert from a custom rule (100100, 100101 or 100102) and the FIM or SCA view | `INF-16_custom-rule-alert.png` |
| 9 | 3.3 | An OpenVAS finding shown as a Wazuh alert with host, CVE and CVSS | `INT-03_finding-as-alert.png` |
| 10 | 4.1.3 | A connection that works from an allowed host and one that is refused or times out from a blocked host | `SEC-04_firewall-test.png` |
| 11 | 4.3.2 | Data deleted, then restored from backup, then checked (reports, rules or agents back) | `SEC-11_restore-test.png` |
| 12 | 5.3 | A stopped service or killed container, and the system after recovery | `TST-06_failure-recovery.png` |
| 13 | 5.3 | After rebooting both servers: `docker compose ps` and `systemctl status` showing services back with no manual steps | `TST-09_reboot-test.png` |
| 14 | 6.1.1 | OpenVAS (GSA) dashboard with scan results | `RES-01_gsa-dashboard.png` |
| 15 | 6.1.1 | Wazuh dashboard overview | `RES-01_wazuh-dashboard.png` |
| 16 | 6.1.2 | Wazuh alerts from pup-target-web, including OpenVAS findings | `RES-01_wazuh-alerts.png` |
| 17 | 6.1.3 | The OpenVAS report summary with counts per severity | `RES-02_report-summary.png` |
| G.1 | Annex G Dashboard | Any extra dashboard view | `ANX-G_dashboard.png` |
| G.2 | Annex G Service Status | Status of all services on both servers | `ANX-G_service-status.png` |
| G.3 | Annex G Terminal Commands | Key terminal output not shown elsewhere | `ANX-G_terminal.png` |
| G.4 | Annex G Logs | Wazuh or system log excerpt | `ANX-G_logs.png` |
| G.5 | Annex G Monitoring Graphs | CPU or memory graph during a scan (htop, docker stats or Wazuh) | `ANX-G_monitoring.png` |
| G.6 | Annex G Network Topology | VirtualBox network settings or `ip addr` on the three VMs | `ANX-G_topology.png` |

Extra screenshots go in `annex-g.md` as Figure G.7, G.8 and so on, in the same entry format. These are needed for the test cases but have no figure of their own yet:

- Before and after the fix: the same finding in the first scan and gone in the rescan (RES-04).
- Role tests: Operator blocked from user management, Auditor read-only (TC-03 to TC-05).
- Failed SSH logins raising rule 100100 or 100101 (TC-13).
- Report exported as PDF, CSV or XML (TC-09).
- Backup job output (TC-16).

### 5. Tables to fill

Also fill these report tables from what the member ran. Copy the headers exactly. Leave a cell as `not tested` if the test was not done.

**Table 16. Functional Test Cases** (in `05-testing.md`). For each of TC-01 to TC-17, give Actual result, Status (`Pass` or `Fail`) and Evidence (the Figure number).

| TC # | Test case |
|---|---|
| TC-01 | Greenbone web login over HTTPS |
| TC-02 | Wazuh dashboard login over HTTPS |
| TC-03 | Admin role permissions |
| TC-04 | Operator can run scans, cannot manage users |
| TC-05 | Guest or auditor is read-only |
| TC-06 | All feeds Current |
| TC-07 | Scan completes and report is generated |
| TC-08 | Findings classified by severity with CVSS |
| TC-09 | Report export (PDF, CSV or XML) |
| TC-10 | Scheduled scan runs by itself |
| TC-11 | Agent enrolled and Active |
| TC-12 | File change raises an integrity alert |
| TC-13 | Failed logins raise an alert |
| TC-14 | OpenVAS finding appears as a Wazuh alert |
| TC-15 | Blocked host cannot reach restricted ports |
| TC-16 | Backup job succeeds |
| TC-17 | Restore recovers working data |

**Table 17. Performance Results** (in `05-testing.md`): CPU usage, memory usage, dashboard response time, scan duration, time from finding to Wazuh alert and service availability, each idle and during a scan, with the tool used and the observation window.

**Table 18. Failure Simulation Results** (in `05-testing.md`): for service downtime, container failure, network interruption and reboot of both servers, give how it was simulated, observed impact, recovery procedure and recovery time.

**Table 19. Scan Findings by Severity** (in `06-results.md`): count of Critical, High, Medium and Low findings, one example CVE and CVSS score for each, the remediation, and the status after the rescan.

**Table 13. User Permission Matrix** (in `04-security.md`): each account name (no passwords), its role, and Yes or No for run scans, view reports, manage users and Wazuh access.

**Table 15. Backup Schedule** (in `04-security.md`): the actual backup method, frequency, retention and location, if they differ from the plan.

**Table 12. Service Configuration Summary** (in `03-infrastructure.md`): the OpenVAS targets, scan config, tasks and schedule; the FIM and SCA settings; how the OpenVAS to Wazuh integration works; and the firewall rules applied on each VM (`sudo ufw status numbered` output in text, not only a screenshot).

**Table 23. Troubleshooting Log** (in `annex-d-troubleshooting.md`): every error the member hit, with the exact error message and the fix that worked. Include only problems that really happened.


### 6. Questions to answer

The report still has blanks that only the member can fill. Go through every question below with the member and write all the answers in `answers.md`, under the question ID.

The member does not need to type the answers. For each question, tell the member which command to run or which page to open, ask for a screenshot of the result, and read the answer from the screenshot yourself. If the member does not know an answer and there is no command for it, write `unknown` and say what is missing. Do not guess.

Format in `answers.md`:

```markdown
### Q-03 Wazuh version (manager)
- **Answer:** 4.14.x
- **Source:** screenshots/Q-03_wazuh-version.png (sudo /var/ossec/bin/wazuh-control info)
```

Save screenshots taken only to answer a question as `screenshots/Q-NN_desc.png`. They do not go into the report, so they do not need a figure entry.

**Versions and environment**

| ID | Question | Where to get it |
|---|---|---|
| Q-01 | Oracle VirtualBox version | Host: `VBoxManage --version` |
| Q-02 | Host OS version, CPU model and core count | Host: `lsb_release -a` and `lscpu` |
| Q-03 | Wazuh manager version | wazuh-srv: `sudo /var/ossec/bin/wazuh-control info` |
| Q-04 | Wazuh agent version on pup-target-web | Wazuh dashboard Agents page, or `sudo /var/ossec/bin/wazuh-control info` on the target |
| Q-05 | Greenbone / OpenVAS version | GSA: Help > About, and `sudo docker compose -f compose.yaml images` on openvas-srv |
| Q-06 | Guest OS version on each VM | Each VM: `lsb_release -a` |
| Q-07 | Date and time of the first scan, the rescan and each test | GSA task list and the member's notes |

**Users and access (sections 2.1.3, 4.1.1, 4.1.2)**

| ID | Question | Where to get it |
|---|---|---|
| Q-08 | Role names available in the installed OpenVAS (for example Admin, User, Observer) | GSA: Administration > Roles |
| Q-09 | Role names used in Wazuh for the administrator and the read-only users | Wazuh dashboard: Security > Roles, or Indexer Management > Security |
| Q-10 | Accounts created in each tool and the role of each (names only, no passwords) | GSA: Administration > Users; Wazuh: Security > Internal users |
| Q-11 | Was MFA set up? If yes, how | Member |

**Configuration (sections 2.2, 3.3, 4.1.3, 4.1.4)**

| ID | Question | Where to get it |
|---|---|---|
| Q-12 | Tool used to draw the architecture diagram | Member |
| Q-13 | OpenVAS target: hosts, port list, and whether credentials were used | GSA: Configuration > Targets |
| Q-14 | Scan configuration used (for example Full and fast) and the scanner | GSA: Scans > Tasks, open the task |
| Q-15 | Schedule: day, time and repeat | GSA: Configuration > Schedules |
| Q-16 | Alert set up in OpenVAS, if any | GSA: Configuration > Alerts |
| Q-17 | FIM directories and SCA policy used | pup-target-web: `sudo grep -A15 '<syscheck>' /var/ossec/etc/ossec.conf`; Wazuh dashboard: Configuration Assessment |
| Q-18 | How the OpenVAS to Wazuh integration works: script name, how it runs (cron or timer), what file Wazuh reads, and the rule IDs | Member's integration script and `crontab -l` or `systemctl list-timers` |
| Q-19 | Firewall rules on each VM | Each VM: `sudo ufw status numbered` |
| Q-20 | Hosts used for the allowed and blocked firewall tests | Member |
| Q-21 | Is the GSA certificate self-signed? Who issued the Wazuh certificate? | Browser: click the padlock > certificate details, for each web interface |

**Backup and recovery (sections 4.1.4, 4.3, Annex F)**

| ID | Question | Where to get it |
|---|---|---|
| Q-22 | Backup script name, what it backs up, where it saves, and whether backups are encrypted | The backup script and `ls -lh` of the backup folder |
| Q-23 | Backup schedule and retention actually set | `crontab -l` or `systemctl list-timers` |
| Q-24 | Exact backup commands and exact restore commands, in order (for Annex F.1 and F.2) | The member's terminal history: `history` |
| Q-25 | Recovery test: what data was deleted, how it was restored, how it was checked, how long it took, and what data was lost | Member's notes and Figure 11 |

**Testing and results (sections 5 and 6)**

| ID | Question | Where to get it |
|---|---|---|
| Q-26 | Recovery procedure for each failure scenario in Table 18 | Member's notes and Figures 12 and 13 |
| Q-27 | Number of hosts scanned and scan duration for each scan | GSA: report details |
| Q-28 | Which findings were fixed before the rescan, and how each was fixed | Member's notes; first scan and rescan reports |
| Q-29 | False positives found when reviewing findings, if any | Member's notes |
| Q-30 | What OpenVAS found that Wazuh did not, and the other way around | Member's comparison of both dashboards |

**Annex B (configuration guide)**

| ID | Question | Where to get it |
|---|---|---|
| Q-31 | Configuration files changed after the scripts ran, and what was changed in each | Member's notes and `history` |
| Q-32 | Steps to start, stop and restart each service | Member: the commands used |
| Q-33 | Steps used to create and remove users in OpenVAS and Wazuh | Member: the pages or commands used |

After answering, draft these short write-ups at the end of `answers.md`, using only the answers above and the figures. Label each as a draft:

- **Scalability (6.2.3):** what the measured CPU, memory and scan time suggest about adding more targets and agents.
- **Maintainability (6.2.4):** what routine work the system needed during the project (updates, feed syncs, restarts).
- **Recovery procedures (5.3.1):** one short procedure per scenario in Table 18.

### 7. Before the member sends the folder

Check with the member that:

- every figure in section 4 has a screenshot or a note saying why it is missing;
- every question in section 6 has an answer or `unknown` with the reason;
- every screenshot file name matches its entry;
- no screenshot or Markdown file contains a password, key or token;
- the Markdown files describe only what was actually done.

Then tell them to send the whole `demo-handoff/` folder.
