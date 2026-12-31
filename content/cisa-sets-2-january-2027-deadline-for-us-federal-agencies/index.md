---
title: CISA sets 2 January 2027 deadline for US federal agencies to fix VMware vCenter flaw
date: '2026-12-31'
time: '15:11'
summary: CISA has added a command injection flaw in VMware vCenter’s sendmail workflow to its Known Exploited Vulnerabilities catalogue. Here are the updates and remediation instructions for affected VMware products.
tags:
- cisa-kev
- patch-management
- vulnerability-management
---

**TL;DR**

- US federal agencies must address CVE-2026-149566 in Broadcom VMware vCenter by 2 January 2027.
- CISA added the flaw to its Known Exploited Vulnerabilities catalogue on 30 December 2026.
- The flaw affects vCenter’s sendmail workflow and involves operating system command injection.
- Administrators should update vCenter 9.1.x.x to 9.1.2.0100, 9.0.x.x to 9.0.2.0400 or 8.0 to 8.0 U3n now.
- VMware Telco Cloud administrators should follow KB467817.

CISA added a flaw in Broadcom VMware vCenter to its Known Exploited Vulnerabilities catalogue on 30 December 2026 and gave US federal agencies until 2 January 2027 to fix it.[^1]

The flaw, tracked as CVE-2026-149566, is an operating system command injection vulnerability in vCenter’s sendmail workflow.[^1] Mandiant’s Bryce Greathouse, Steve Rasch, Jayson Frost and John Palmisano reported it to Broadcom.[^2]

## Which vCenter update to install

Check the vCenter version in each deployment and apply the relevant update now.

- VMware Cloud Foundation and VMware vSphere Foundation 9.1.x.x: update vCenter to 9.1.2.0100.
- VMware Cloud Foundation and VMware vSphere Foundation 9.0.x.x: update vCenter to 9.0.2.0400.
- VMware vCenter 8.0: update to 8.0 U3n.
- VMware Cloud Foundation 5.x: apply the asynchronous patch that brings vCenter to 8.0 U3n.
- VMware Telco Cloud Platform 3.0, 4.x, 5.0.x, 5.1.x and 5.2, and VMware Telco Cloud Infrastructure 3.0: follow the vCenter remediation instructions in KB467817.[^2]

US federal agencies must assess each asset’s exposure to the internet and apply mitigations as Broadcom directs. They must also follow the patching guidance in CISA’s Binding Operational Directive (BOD) 26-04 and comply with CISA’s Forensics Triage Requirements.[^1]

For cloud services, agencies must follow the applicable BOD 26-04 guidance. If no mitigations are available, CISA instructs agencies to stop using vCenter.[^1]

[^1]: [CISA Known Exploited Vulnerabilities catalogue: Broadcom VMware vCenter OS Command Injection Vulnerability (CVE-2026-149566)](https://nvd.nist.gov/vuln/detail/CVE-2026-149566), nist.gov
[^2]: [Support Content Notification - Support Portal](https://support.broadcom.com/web/ecx/support-content-notification/-/external/content/SecurityAdvisories/0/39937), broadcom.com
