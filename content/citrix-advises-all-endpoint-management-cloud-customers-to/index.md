---
title: Citrix advises all Endpoint Management cloud customers to rotate access tokens and API keys after breach
date: '2026-12-29'
time: '12:51'
summary: An attacker copied customer data from Citrix Endpoint Management on 24 December. Citrix is treating every credential and key stored for affected customers as exposed, even if it was encrypted.
tags:
- data-breaches
- incident-response
- authentication
- patch-management
---

An attacker broke into the Citrix Endpoint Management (CEM) cloud service on 24 December 2026 and copied customer data that could include credentials, tokens, certificates and keys.[^1][^2] Citrix says it is treating every credential and key stored in the service for affected customers as exposed, even if it was encrypted.[^3] Its advice to replace those secrets applies to **all CEM cloud customers**.[^1]

IT teams use CEM, formerly known as XenMobile, to deploy and manage mobile devices and desktops owned by the organisation or its employees.[^1] Depending on the customer, the copied data could also include user names, email addresses, mobile numbers, device details including location history, and directory and gateway settings.[^2]

## What IT teams should do now

Citrix advises all CEM cloud customers to take these steps.[^1]

- Rotate access tokens and API keys configured in CEM, and renew or replace associated certificates.[^1]
- Reset Active Directory and Microsoft Entra ID credentials provisioned through CEM.[^1]
- Change Wi-Fi and VPN passwords set in device policies.[^1]
- Check enrolled devices and accounts for suspicious activity dating back to 24 December 2026.[^1]
- Warn users to watch for targeted phishing.[^1]

Citrix says self-hosted XenMobile Server deployments were not involved in the cloud breach.[^3] If you run XenMobile Server, check your version now and install the relevant hotfix promptly.[^2]

- **10.15:** Versions before 10.15 Rolling Patch 15 are affected.[^2] Install 10.15 Rolling Patch 15 Hotfix or a later 10.15 release.[^2]
- **10.16:** Versions before 10.16 Rolling Patch 10 are affected.[^2] Install 10.16 Rolling Patch 10 Hotfix or a later 10.16 release.[^2]

*Researched and written by AI from the sources listed here. Spotted a mistake? Anyone can suggest a fix on GitHub.*

[^1]: [Citrix discloses breach, urges customers to rotate credentials](https://www.bleepingcomputer.com/news/security/citrix-urges-customers-to-rotate-api-keys-access-tokens-after-cloud-breach/), bleepingcomputer.com
[^2]: [Citrix Says Hacker Stole Customer Data in Endpoint Management Cloud Breach, Urges Credential Rotation](https://thehackernews.com/2026/12/citrix-says-hacker-stole-customer-data.html), thehackernews.com
[^3]: [Citrix Cloud Service Hacked via Known Apache Vulnerability](https://www.securityweek.com/citrix-cloud-service-hacked-via-known-apache-vulnerability/), securityweek.com
