# Likh4ry: INTE 403 Final Project

![MASID: Monitoring, Assessment and Scanning for Intrusions and Defects at PUP Taguig](assets/masid-cover.png)

Vulnerability assessment and security monitoring lab for PUP Taguig, built with **OpenVAS (Greenbone Community Edition)** and **Wazuh**.

INTE 403, Systems Administration & Maintenance · Group Likh4ry (Group 3) · Instructor: Louie Carl R. Mandapat, MIT

**Due Friday, 18 December 2026** as `INTE403_FinalProject_Likh4ry_MASID.pdf`

| Member | Role |
|---|---|
| Jakim D. Lopez | Execution lead (all technical work) |
| Zyra Joy O. Niones | Report review, institutional write-up, defense |
| Annie Rose S. Raquem | Report review, institutional write-up, defense |
| Kalelle Mae B. Victorio | Report review, institutional write-up, defense |

## Submission

The final PDF and the presentation video go in the [SUBMISSION folder on Google Drive](https://drive.google.com/drive/folders/10vQKGjTInX8nRLln2X4jPhylss53BY5-?usp=sharing).

## What it does

OpenVAS scans a test server for known weaknesses. Wazuh watches that server continuously. OpenVAS findings are fed into Wazuh so both can be seen in one place.

## Architecture (three VirtualBox VMs)

![MASID system architecture and network topology](assets/masid-architecture.png)

Editable source: [MASID.drawio](02-architecture-design/MASID.drawio) (open it in [diagrams.net](https://app.diagrams.net/)), also on [Google Drive](https://drive.google.com/file/d/19EhQYRMzo-3tdLbQ_pgZzsV2oZhTkl6Y/view?usp=sharing).

| VM | IP address | Role |
|---|---|---|
| `openvas-srv` | `192.168.56.10` | OpenVAS / Greenbone; scans `pup-target-web` |
| `wazuh-srv` | `192.168.56.20` | Wazuh manager and dashboard; receives agent data and OpenVAS findings |
| `pup-target-web` | `192.168.56.30` | Test web server with deliberate weaknesses; runs the Wazuh agent |

- **Host-Only Network (`vboxnet0`):** `192.168.56.0/24` (host gateway `192.168.56.1`).
- **NAT Adapter:** Used during initial installation for package downloads. **Keep NAT disabled on `pup-target-web`** after setup so the intentionally vulnerable target remains isolated from external networks.

---

## Lab Setup

### Option 1 (Fastest — Pre-Built `.ova` Import):

Use this option if you are a teammate spinning up the pre-configured 3-VM lab from Team Likh4ry's shared Google Drive.
Google Drive Link: https://drive.google.com/drive/folders/1ddsWgYhCKlgCjsKBYjxpYAoJQYuC51nk?usp=sharing

#### 1. Download the `.ova` appliances
Download all three files from the shared Google Drive folder: 
- `openvas-srv.ova`
- `wazuh-srv.ova`
- `pup-target-web.ova`

#### 2. Configure the VirtualBox Host-Only network (`vboxnet0`)
Ensure `vboxnet0` exists and is configured to `192.168.56.1/24`:

**Using the CLI:**
```bash
VBoxManage list hostonlyifs
# If vboxnet0 does not exist yet:
VBoxManage hostonlyif create
VBoxManage hostonlyif ipconfig vboxnet0 --ip 192.168.56.1 --netmask 255.255.255.0
```

**Using the VirtualBox GUI:**
1. Open VirtualBox → **File → Tools → Network Manager** (or **Host Network Manager**).
2. Create `vboxnet0` if missing, set **IPv4 Address** to `192.168.56.1` and **IPv4 Network Mask** to `255.255.255.0`.
3. Disable the DHCP server on `vboxnet0` (each VM has a static IP).

#### 3. Import the three `.ova` files

**Using the CLI:**
```bash
VBoxManage import openvas-srv.ova --vsys 0 --options keepallmacs
VBoxManage import wazuh-srv.ova --vsys 0 --options keepallmacs
VBoxManage import pup-target-web.ova --vsys 0 --options keepallmacs
```

**Using the VirtualBox GUI:**
1. Go to **File → Import Appliance...**
2. Select each `.ova` file one by one, review the VM name and resources, set **MAC Address Policy** to **Include all network adapter MAC addresses** (otherwise the VM loses its static IP), and click **Finish**.

#### 4. Verify NIC attachments (critical for isolation)
Before starting the VMs, check each VM's **Settings → Network**:
- **Adapter 1 (NAT):** Enabled on `openvas-srv` and `wazuh-srv` if feed/package updates are needed; **Disabled / Not Attached on `pup-target-web`** so the vulnerable target is strictly isolated.
- **Adapter 2 (Host-Only Adapter):** Attached to **`vboxnet0`** on all three VMs (`openvas-srv`, `wazuh-srv`, `pup-target-web`).

You can also enforce `pup-target-web` isolation via CLI:
```bash
VBoxManage modifyvm pup-target-web --nic1 none --nic2 hostonly --hostonlyadapter2 vboxnet0
```

#### 5. Start the VMs and access the web dashboards
Start all three VMs (via VirtualBox GUI or headless CLI):
```bash
VBoxManage startvm wazuh-srv --type headless
VBoxManage startvm openvas-srv --type headless
VBoxManage startvm pup-target-web --type headless
```

You cannot log in to the VMs themselves (SSH accepts only the execution lead's key). Ask Jakim to send you the dashboard passwords privately.

Once booted (allow 1–2 minutes for OpenVAS and Wazuh services to initialize), open your host browser:
- **OpenVAS (Greenbone) Web UI:** `https://192.168.56.10/` (accept the self-signed certificate)
  - Username: `admin`
  - Password: from Jakim (kept in `openvas-srv` at `~/greenbone-community-edition/.admin-password`)
- **Wazuh Dashboard:** `https://192.168.56.20/` (accept the self-signed certificate)
  - Username: `admin`
  - Password: from Jakim (kept in `wazuh-srv` at `~/wazuh-install/credentials.txt`)

---

### Option 2 (From Scratch — Automation Scripts)

If you are rebuilding the lab from clean Ubuntu 24.04 cloud images on the Ubuntu host:

```bash
./scripts/00_create_vms.sh        # on the Ubuntu host, as your normal user
scp scripts/01_deploy_openvas.sh likh4ry@192.168.56.10:/tmp/
ssh -t likh4ry@192.168.56.10 'bash /tmp/01_deploy_openvas.sh'

VBoxManage startvm wazuh-srv --type headless
scp scripts/02_deploy_wazuh.sh likh4ry@192.168.56.20:/tmp/
ssh -t likh4ry@192.168.56.20 'bash /tmp/02_deploy_wazuh.sh'

VBoxManage startvm pup-target-web --type headless   # NAT must still be on
scp scripts/03_setup_target.sh likh4ry@192.168.56.30:/tmp/
ssh -t likh4ry@192.168.56.30 'bash /tmp/03_setup_target.sh'
```

### Exporting `.ova` Appliances (Execution Lead)

To package the configured VMs into OVF 2.0 `.ova` files for teammates, run the helper script on the Ubuntu host:

```bash
./export_ovas.sh
```

Or run the commands manually:
```bash
VBoxManage controlvm openvas-srv acpipowerbutton
VBoxManage controlvm wazuh-srv acpipowerbutton
VBoxManage controlvm pup-target-web acpipowerbutton
# Wait until all three VMs reach poweroff state, then export:
mkdir -p ./ova-exports
VBoxManage export openvas-srv -o ./ova-exports/openvas-srv.ova --ovf20
VBoxManage export wazuh-srv -o ./ova-exports/wazuh-srv.ova --ovf20
VBoxManage export pup-target-web -o ./ova-exports/pup-target-web.ova --ovf20
```

Upload the resulting `./ova-exports/*.ova` files to Team Likh4ry's shared Google Drive. Never commit `.ova` files to Git.

---

## Testing, Hardening & Verification Workflow (Final Report & Video)

For the INTE 403 final report ([05-testing-validation/TESTING_TASKS.md](05-testing-validation/TESTING_TASKS.md), [04-security-implementation/SECURITY_TASKS.md](04-security-implementation/SECURITY_TASKS.md)) and live/recorded defense:

1. **Pre-Scan Baseline & Verification:**
   - Confirm `pup-target-web` (`192.168.56.30`) is isolated from NAT and appears **Active** in the Wazuh dashboard (`lab-targets` group).
   - Confirm all Greenbone feeds show **Current** under **Administration → Feed Status**.
2. **Functional & Security Testing (`TC-01` – `TC-17`):**
   - Verify HTTPS login and role-based access control (Admin, Operator, Guest/Auditor) on Greenbone and Wazuh.
   - Run an OpenVAS vulnerability scan against `192.168.56.30`, export the report (PDF/CSV/XML), and confirm CVSS-scored findings appear as alerts in Wazuh.
   - Trigger detection tests on `pup-target-web`: file integrity changes under `/var/www/html/` or `/etc/ssh/` (rule `100102`) and repeated failed SSH logins (rules `100100`/`100101`).
3. **Hardening & Re-Scan:**
   - Remediate the deliberate weaknesses on `pup-target-web` (disable Apache `TRACE`/directory listing/version disclosure, enforce strong TLS and SSH ciphers, disable anonymous FTP or restrict access, patch/remove the vulnerable `httpd:2.4.49` container).
   - Re-run OpenVAS to verify finding reduction and document the before/after comparison.
4. **Performance, Failure Simulation & Recovery:**
   - Record CPU/memory usage idle vs. during scan, dashboard response times, and alert latency.
   - Test service recovery (restarting Greenbone containers / `wazuh-manager`, reconnecting the Wazuh agent, rebooting both servers) and backup/restore jobs.
5. **Evidence Capture:**
   - Save redacted screenshots (no visible passwords or keys) under `<section-folder>/evidence/TASKID_desc.png` for the final PDF and defense presentation.

---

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
| `assets/` | Images used in this README |
| `export_ovas.sh` | Helper script to shut down and export `.ova` appliances |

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
