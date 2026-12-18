---
title: 'CISA’s 22 KEV additions: build an asset-level remediation queue'
date: 2026-12-17
time: "00:36"
summary: CISA added 22 KEV entries on 16 December. Map affected builds to assets, verify disputed deadlines, and keep vendor workarounds separate from compliance decisions.
tags: [vulnerability-management, cisa-kev, patch-management]
draft: true
---

## TL;DR

CISA added 22 vulnerabilities to its Known Exploited Vulnerabilities (KEV) Catalog on 16 December 2026, based on evidence of active exploitation.[^1]
Build an asset-level queue, but verify each entry’s required action and deadline before scheduling: as of 17 December, secondary reports disagree on the batch’s federal deadline breakdown.[^2]

## Background

The addition count is confirmed; a complete entry-by-entry inventory is not established here. The alert information identifies eight specific CVEs rather than all 22, so it cannot support a complete mapping of products, actions and deadlines.[^1]

Keep four decisions separate: catalogue inclusion, local applicability, remediation choice and closure evidence. Use the catalogue to identify work to investigate, then create a record for each potentially affected asset rather than assigning one undifferentiated task to the whole batch.

Veeam illustrates the importance of that distinction. KB4893 identifies two vulnerabilities affecting Service Provider Console 9.2.1.33875 and all earlier version 9 builds, and names build 9.3.0.35057 as the fix. Those product and build boundaries provide a concrete starting point for applicability checks.[^3]

## What happened

### The deadline totals disagree

As of 17 December 2026, SecurTek Security reports that eighteen entries in the 16 December batch have federal remediation deadlines of 19 December, with four due on 30 December. SecurityOnline instead reports thirteen due on 19 December and four on 30 December, leaving five entries unaccounted for in its breakdown. These accounts disagree; the per-CVE dates have not been independently verified here against the original catalogue records.[^2]

Do not resolve that disagreement by choosing the more convenient total. Check the original record for each CVE you intend to schedule, and record its deadline alongside its required action. Keep reported federal deadlines distinct from any internal target you choose.

### Exposure alone is not a safe priority rule

The BOD 26-04 account describes public exposure as accessibility to unauthenticated or untrusted entities through public networks and describes a four-variable urgency model. The complete interpretation of that model is not settled here; do not substitute a simple internet-facing versus internal ranking for checking the directive.[^4]

A secondary summary of Table 1 says that a non-publicly exposed asset with a KEV-listed, automatable, total-control vulnerability receives the same three-day remediation and forensic-triage deadline as a publicly exposed asset. Treat that interpretation as requiring verification, not as a definitive compliance ruling—but do not assume that internal placement necessarily permits deferral. 

The reported interpretation also says entries marked for forensic triage require federal agencies to complete both remediation or mitigation and forensic triage within three days. Applicability of that requirement remains to be checked against the directive and individual entry before assigning patch-only work.[^4]

### Product evidence gives more useful boundaries

For Veeam Service Provider Console, CVE-2026-58072 permits arbitrary file writing on the management server leading to remote code execution; CVE-2026-58073 allows an unauthenticated attacker to impersonate a managed agent to obtain credentials. KB4893 gives both the affected version boundary and the fixed build described above.[^3]

Other supplied advisory details illustrate why a product name alone is insufficient:

- **Fortinet FortiWeb:** CVE-2026-142383 affects 8.0.2–8.0.5, 7.6.5–7.6.9, 7.4.10–7.4.13 and 7.2.12. The GUI path traversal vulnerability may allow an unauthenticated remote attacker to bypass authentication and execute requests as an administrator.[^5]
- **Claris FileMaker Server:** CVE-2026-86934 affects versions before 26.0.3. Requests with an extended privilege header can bypass a disabled Custom Web Publishing with XML setting in the Web Publishing Engine. Do not treat that disabled setting alone as evidence of safety.[^6]
- **Next.js:** CVE-2025-29927 bypasses authorisation checks performed in middleware on versions 12.0.0–12.3.4, 13.0.0–13.5.8, 14.0.0–14.2.24 and 15.0.0–15.2.2. If patching is infeasible, blocking external requests containing the `x-middleware-subrequest` header is the documented workaround.[^7]

### A workaround is not automatically compliance

Rapid7 states that CISA accepts isolation, mitigation and uninstalling vulnerable software as remediation, presenting compensating controls as a way to buy time for patching. That broad reading conflicts with the CISA FAQ’s narrower position limiting mitigations to KEV required actions or network removal. Do not treat an arbitrary compensating control as accepted remediation. 

For example, the documented Next.js header-blocking workaround establishes a technical option; it does not itself settle whether that option satisfies an individual KEV required action. Confirm both before using it to close a compliance task.[^7]

## What to do

1. **Create a record for each candidate asset and CVE.** Include product, installed build, owner, configuration, exposure, required action, deadline and evidence still needed. Leave unknown fields explicitly unresolved. First obtain the complete catalogue batch: the confirmed count alone does not provide all 22 records.[^1]

2. **Match the exact affected boundaries.** For a candidate Veeam Service Provider Console deployment, compare the recorded build with KB4893’s affected range and fixed build 9.3.0.35057. Do not infer applicability from the vendor name alone.[^3]

3. **Choose evidence collection before testing.** Request existing asset records, build information and configuration documentation from the owner. Treat these as proposed evidence inputs, not a validated collection procedure. Safe, product-specific collection methods and the complete prerequisites for every entry remain unconfirmed; obtain vendor guidance before performing unfamiliar checks.

4. **Verify urgency and action together.** Check the entry’s deadline, required action and any forensic-triage requirement. Record exposure, but do not automatically downgrade an internal asset: the secondary directive interpretation explicitly describes a case where internal and public assets receive the same deadline.[^4]

5. **Document exceptions narrowly.** Where immediate patching is not possible, identify the vendor-supported workaround and separately verify its acceptance under the required action. The Next.js workaround is specific to blocking external requests with the named header; it is not evidence of a general mitigation policy.[^7]

6. **Agree closure evidence before the change.** Ask for a vendor-supported, non-exploit verification method and retain the resulting evidence with the asset record. A complete set of such methods, mitigation limitations and safe verification steps is not confirmed here. Keep that gap open rather than inventing a test or equating a completed change ticket with verified remediation.

The useful output is a defensible queue: each task should say why the asset is in scope, what action is proposed, which deadline has been verified and what evidence will permit closure. Where one of those answers is missing, assign an owner to resolve it rather than silently assuming it.

[^1]: [CISA Adds 22 Known Exploited Vulnerabilities to Catalog | CISA](https://www.cisa.gov/news-events/alerts/2026/12/16/cisa-adds-22-known-exploited-vulnerabilities-catalog)
[^2]: [CISA Adds 22 Exploited Flaws to KEV: Cisco ASA, SAP](https://securityonline.info/cisa-kev-catalog-22-exploited-flaws-cisco-sap-fortiweb/)
[^3]: [KB4893: Vulnerabilities Resolved in Veeam Service Provider Console 9.3](https://www.veeam.com/kb4893)
[^4]: [BOD 26-04: Prioritizing Security Updates Based on Risk | CISA](https://www.cisa.gov/news-events/directives/bod-26-04-prioritizing-security-updates-based-risk)
[^5]: [PSIRT | FortiGuard Labs](https://fortiguard.fortinet.com/psirt/FG-IR-26-280)
[^6]: [Authorization Bypass in FileMaker Server (CVE-2026-86934)](https://support.claris.com/s/article/Authorization-Bypass-in-FileMaker-Server-CVE-2026-86934?language=en_US)
[^7]: [Authorization Bypass in Next.js Middleware · CVE-2025-29927 · GitHub Advisory Database · GitHub](https://github.com/advisories/GHSA-f82v-jwr5-mffw)
