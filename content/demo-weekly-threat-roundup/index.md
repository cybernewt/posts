---
title: "Demo: what a weekly threat roundup looks like"
date: 2026-12-09
summary: A demo post showing the shape of a weekly roundup, with invented vendors and reserved CVE numbers so nothing here can be mistaken for real news.
tags: [demo, roundup]
---

This is a **demo post**. Every vendor, product and identifier below is invented. The CVE numbers use the year 2099, which will never be assigned, and the addresses come from the range reserved for documentation.

## This week at a glance

| Item | What happened | Who should act |
| ---- | ------------- | -------------- |
| CVE-2099-0001 | Remote code execution in the fictional ExampleCorp Gateway | Anyone running Gateway 4.x |
| CVE-2099-0002 | Authentication bypass in the made-up Acme Backup agent | Teams using Acme Backup |
| Phishing wave | Fake "shared document" emails sending people to a look-alike sign-in page | Everyone |

## The big one: ExampleCorp Gateway

The vendor published a fix and says exploitation has been seen. A good roundup entry answers four questions in this order:

1. **What is affected?** Gateway 4.0 to 4.3, internet-facing management interface.
2. **Is it being used in attacks?** Yes, according to the vendor advisory.
3. **What should I do?** Update to 4.3.1. If you cannot today, block access to the management interface from the internet.
4. **How do I know if I was hit?** Look for unexpected administrator accounts and requests to `/admin/api` from addresses such as `198.51.100.23`.

> Updating is not the end. If the interface was reachable from the internet before the fix, treat the device as possibly compromised and review it.

## Also worth knowing

- A reminder that multi-factor authentication stops most password-only attacks, but only if it is switched on for every account, including old service accounts.
- A short checklist for the next phishing email you get:
  - [x] Look at the real sender address, not the display name
  - [x] Hover over the link before clicking
  - [ ] When unsure, open the site yourself instead of using the link

## How to write one

Keep each item to what changed, who it affects and what to do. Link to the primary source, then add your own judgment in a sentence or two.
