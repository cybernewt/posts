---
title: CISA gives US federal agencies until 3 January to fix exploited HaloPSA flaw
date: '2027-01-01'
time: '15:42'
summary: Attackers can exploit Halo2Shell without logging in and run code as SYSTEM on self-hosted HaloPSA servers. Fixes are available for stable and beta builds.
tags:
- cisa-kev
- patch-management
- authentication
- malware
---

**TL;DR**

- Self-hosted HaloPSA administrators should update now to 2.250.115 (stable) or 2.264.9 (beta) or later.
- CVE-2026-160777 (Halo2Shell) lets attackers run code as SYSTEM on self-hosted Windows servers without logging in.
- CISA added the flaw to its Known Exploited Vulnerabilities catalogue on 31 December 2026 and gave US federal agencies until 3 January 2027 to act.
- Security teams should check for cryptocurrency miners after updating because the patch won’t remove them.

CISA has given US federal agencies until 3 January 2027 to address an authentication bypass that lets attackers take control of servers running self-hosted HaloPSA ticketing software without a login.[^1][^2][^3] It added CVE-2026-160777, known as Halo2Shell, to its Known Exploited Vulnerabilities catalogue on 31 December 2026.[^1][^3]

The Hacker News reports that Halo detected attacks exploiting the flaw on some unpatched self-hosted instances.[^4] Security researchers at Lupovis say a Monero mining crew began targeting HaloPSA the day after the Halo2Shell proof of concept appeared on 27 December. Lupovis found seven HaloPSA configuration files for the Windows version of the XMRig miner on the crew’s server.[^3]

The flaw starts in HaloPSA’s ticket-creation API, which can mistake an anonymous request for a trusted Slack import. HaloPSA then processes additional actions attached to the ticket, including asset records with custom fields that let the sender run arbitrary SQL under HaloPSA’s database account.[^2]

Attackers can create an Administrator API application, reset administrator passwords and delete tickets.[^1] The attack can ultimately run code as SYSTEM on the Windows server.[^3]

The National Vulnerability Database rated the flaw critical, scoring it 9.3 out of 10 under CVSS 4.0 and 9.8 under CVSS 3.1.[^1]

## What to do now

All HaloPSA stable releases before 2.250.115 and beta builds before 2.264.9 are vulnerable. Self-hosted administrators should install the fixed release for their branch or a later version now.[^1] The Hacker News reports that Halo urged self-hosted customers to take their instances offline and update them.[^4]

The Hacker News reports that Halo recommended all customers review their API applications, remove unused ones and give the rest only the privileges they need. Halo also recommended enforcing single sign-on or multi-factor authentication for agents.[^4]

After patching, check for cryptocurrency miners already on the server. The update won’t remove an installed miner.[^3]

[^1]: [National Vulnerability Database entry for CVE-2026-160777](https://nvd.nist.gov/vuln/detail/CVE-2026-160777), nist.gov
[^2]: [HaloPSA &lt; 2.250.115 and Beta &lt; 2.264.9 Unauthenticated Authentication Bypass via Slack Import in /api/Tickets](https://www.vulncheck.com/advisories/halopsa-2.250.115-and-beta-2.264.9-unauthenticated-authentication-bypass-via-slack-import-in-api-tickets), vulncheck.com
[^3]: [A Monero crew turned the PaperCut and Halo2Shell flaws into mining routes within a day](https://www.lupovis.io/blog/papercut-halo2shell-monero-crew-p2s), lupovis.io
[^4]: [CISA Orders Federal Agencies to Patch HaloPSA by January 3 Amid Active Exploitation](https://thehackernews.com/2027/01/cisa-orders-federal-agencies-to-patch.html), thehackernews.com
