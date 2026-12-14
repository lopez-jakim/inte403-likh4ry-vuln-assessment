# Final Project Video Presentation: Plan

Rubric: Presentation & Defense (10%). Tasks: SUB-07 to SUB-11 and SUB-14 to SUB-17 in [SUBMISSION_TASKS.md](SUBMISSION_TASKS.md).

## 1. Instructor's requirements (announced 14 December 2026)

- Each group submits a **5-7 minute video recording** of its Final Project Presentation.
- Upload it to the **designated Google Classroom assignment**.
- Follow the **INTE 403 Final Project Template** as the presentation guide.
- The video must be clear, organized and inside the 5-7 minute limit.
- **Prioritize the actual system demonstration** over long explanations.
- Screen recording, audio and presentation must be clear and understandable.
- Show understanding of the technology **and** its practical use as a proposed ICT solution for PUP Taguig.

Required content, in this order:

1. **Project Overview**: project title, group members, objectives, institutional relevance to PUP Taguig.
2. **System Architecture & Design**: system overview, architecture, network topology.
3. **Infrastructure Implementation**: installation, configuration and actual system functionality, demonstrated.
4. **Security Implementation**: security controls, access management, backup/recovery strategy.
5. **Testing & Results**: system functionality, testing and actual outputs, demonstrated.
6. **Conclusion**: key achievements, benefits, proposed implementation at PUP Taguig.

## 2. Time budget (target 6:00-6:30)

Aim for about 6:15 so editing cuts or a slow segment never push the video under 5:00 or over 7:00. About 4 of the 6 minutes are live screen demo.

| # | Segment | Time | Mostly | What is on screen |
|---|---|---|---|---|
| 1 | Project Overview | 0:00-0:45 (45 s) | Slides | Title slide with `[SystemName]`, four members, objectives, the PUP Taguig problem (no recurring vulnerability assessment or monitoring; Data Privacy Act duties; no budget for commercial tools) |
| 2 | Architecture & Design | 0:45-1:30 (45 s) | Slides | Architecture diagram and topology: `openvas-srv` .10, `wazuh-srv` .20, `pup-target-web` .30 on Host-Only 192.168.56.0/24; OpenVAS findings flowing into Wazuh |
| 3 | Infrastructure Implementation | 1:30-3:00 (90 s) | **Demo** | VirtualBox with the three VMs running; Greenbone feed status Current; Wazuh dashboard with the target agent Active; key config files or script run (sped up) |
| 4 | Security Implementation | 3:00-4:15 (75 s) | **Demo** | Role-based logins (admin vs. limited user); firewall test, blocked host refused and allowed host connects; backup run, then delete-and-restore of real OpenVAS/Wazuh data |
| 5 | Testing & Results | 4:15-5:45 (90 s) | **Demo** | A completed scan report (severity counts, real CVEs); the same findings appearing as Wazuh alerts; a fix plus rescan showing the finding gone; short test-case table |
| 6 | Conclusion | 5:45-6:15 (30 s) | Slides | Achievements, benefits, phased rollout at PUP Taguig (from Annex C), one limitation |

## 3. Recording rules for the group

- **Record the demo in short clips per segment**, then join them. Do not attempt a single take.
- **Never wait on screen.** Use a scan that already finished; speed up or cut install and feed-sync footage.
- **No passwords on screen.** Type them off-camera or blur them in editing. Check every frame of login clips.
- Zoom browser and terminal text so it is readable at 1080p (terminal font 16 pt or larger, browser zoom 125%).
- Record at 1920x1080. Close notifications, unrelated tabs and personal bookmarks before recording.
- Use one quiet room per speaker and a headset mic if possible. Keep music off or very low.
- Each speaker introduces themself the first time they talk. Every member speaks at least once.
- Narration is short: say what is on screen and why it matters to PUP Taguig. Do not read the report.
- Show only our own lab VMs. Do not show or scan any campus or third-party system.
- Do not reuse HAKX's slides, diagrams or wording.

## 4. Speaker split (fill in)

Assign by segment. The member who did the technical work records the demo clips; the others can narrate over them if the group prefers.

| Segment | Speaker | Clip recorder |
|---|---|---|
| 1 Project Overview | [MEMBER] | n/a |
| 2 Architecture & Design | [MEMBER] | n/a |
| 3 Infrastructure Implementation | [MEMBER] | [MEMBER] |
| 4 Security Implementation | [MEMBER] | [MEMBER] |
| 5 Testing & Results | [MEMBER] | [MEMBER] |
| 6 Conclusion | [MEMBER] | n/a |

## 5. Pre-upload checklist

- [ ] Length is between 5:00 and 7:00 (check the exported file, not the editor timeline).
- [ ] All six required parts appear, in order.
- [ ] Title, all four member names and `[SystemName]` are shown in segment 1.
- [ ] Every demo clip is readable and the audio is clear on laptop speakers.
- [ ] No password, private key or personal data visible anywhere.
- [ ] Version, IPs and VM specs said in the video match the report.
- [ ] Exported as MP4 (H.264), uploaded to the Google Classroom assignment, and the upload plays back.
