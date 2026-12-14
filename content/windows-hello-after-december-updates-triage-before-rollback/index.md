---
title: 'Windows Hello after December updates: triage before rollback'
date: 2026-12-14
time: 12:00
summary: Compare reported Windows Hello failures with the documented configuration, check conflicting PIN advice, and distinguish preventive KIR deployment from unconfirmed recovery.
tags: [windows, windows-hello, authentication, patch-management]
---

## TL;DR

As of 14 December 2026, an archived Microsoft alert links Windows Hello failures to an Intune-managed Windows 11 configuration, while reports disagree on whether PIN sign-in remains available.  Check configuration and verify an authorised sign-in route before changing authentication settings or removing updates.

## Background

The practical question is not simply whether a device stopped accepting Windows Hello after an update. It is whether that device matches the reported incident, and whether the proposed response applies before installation or after access has already failed.

The evidence has an important boundary: Microsoft's final status for incident MO1587500 describes a Known Issue Rollback (KIR) fix and points to Windows release health item WI1588583, but that deployment page was not directly retrieved in the available research. The account comes through an archived service alert and secondary reporting, not independently inspected deployment instructions.[^1]

Enhanced sign-in security, or ESS, also makes authentication changes consequential. Updating a device's login security to ESS removes existing non-ESS enrolments and associated credentials such as passkeys; these must be reprovisioned after setup. Treat an ESS transition as a credential change, not a harmless troubleshooting toggle.[^2]

## What happened

**Start with the reported configuration.** According to the archived MO1587500 alert, Microsoft described the issue as specific to Microsoft Intune-managed Windows 11 devices running KB5135566 with the Intune policy `EnableESSwithSupportedPeripherals` enabled. That is a reported incident scope, not proof that every failure on a matching device has the same cause. 

The chronology also complicates a December-only explanation. The archived alert records the incident start as 19 November 2026 at 6:00 PM UTC, the same day as optional preview update KB5132057 and nineteen days before KB5135566. Secondary reporting therefore cautions against attributing every affected sign-in failure to KB5135566 alone; the original admin-portal notice was not directly inspected.[^3][^4]

**Do not assume PIN is the escape route.** University of Michigan IT guidance advises affected users to sign in with a password or Windows Hello PIN. Microsoft's service alert, however, describes an ESS requirements update preventing some previously supported devices from using facial recognition, fingerprint or PIN sign-in. These accounts disagree on whether PIN remains a usable fallback. 

MalwareTips likewise reports that the advisory includes PIN failures, conflicting with biometric-only wording in MO1587483 and the university's PIN advice. Switching between Hello methods is therefore not an assured recovery path in the reported incident.[^5]

**Separate an announced mitigation from an installed fix.** As of 14 December, Microsoft's final MO1587500 status says it developed a KIR that can be deployed before installing the December 2026 security update. Earlier reporting had said no general release date or final patch version was announced; the later status changes that account, but the returned deployment details remain incomplete.[^1]

There is a further distinction in the reporting: Microsoft documentation says KIR applies only to non-security updates, while the incident closing note describes KIR deployment ahead of a security update. EveryWAN also stresses that the note describes a fix developed for deployment, not one already present on affected machines. Do not interpret the announcement as confirmation that a device has received a fix.[^3][^1]

The reported KIR would revert the specific change without uninstalling the entire security update. Its stated timing is preventive: effectiveness after installation is not confirmed in the available excerpts. That boundary matters when the device is already locked out. 

## Who is affected

Use the reported Windows 11, Intune and policy combination as a comparison checklist, not a complete affected-device inventory. The available alert does not establish equivalent scope for personal deployments, other configurations or every Windows build. 

University of Michigan IT documentation says the December incident is not a hardware fault and that replacing cameras or fingerprint readers, or reinstalling drivers, will not fix it. That is incident-specific guidance, not a diagnosis of all Windows Hello failures. 

The broader technical record needs a different boundary. ESS requires camera firmware support and the standard Windows UVC camera driver, so firmware or driver mismatches can cause failures independently of this update. Other documented causes include BIOS settings, ESS state changes, organisational policy including TPM requirements, and a closed camera shutter. These do not necessarily contradict the university's incident-specific advice; they contradict treating every post-update failure as the same incident. 

## What to do

1. **Record the case before choosing a remedy.** Capture the installed update, Windows version, management status, relevant ESS policy and which sign-in methods actually fail. Compare those observations with the alert's reported configuration rather than using update timing as your sole classification rule. 

2. **Check ESS status where Settings is accessible.** Open **Settings > Accounts > Sign-in options > Additional settings** and check whether Enhanced sign-in security displays a pending-setup status or prompts you to update the PIN. Record the result before making changes.[^2]

3. **Verify an authorised alternative sign-in route.** The university recommends password or PIN sign-in, but the conflicting alert includes PIN failures. Treat password sign-in as an option to verify under your organisation's access policy, and PIN as something to test—not a guaranteed fallback. 

4. **Plan credential reprovisioning before changing ESS.** Account for existing non-ESS enrolments and associated passkeys that an ESS upgrade removes. Do not use that transition as an exploratory reset without a recovery plan.[^2]

5. **Resolve deployment prerequisites before using KIR.** For Intune-managed devices, KIR deployment requires custom settings for ADMX policy ingestion rather than direct Group Policy Object deployment, because GPOs are incompatible with MDM solutions such as Intune. This route requires devices running the 26 July 2022 cumulative update or later.[^6]

6. **Keep prevention separate from recovery.** Obtain the complete WI1588583 instructions before planning the reported pre-installation KIR. For already affected devices, do not describe it as a verified recovery procedure: post-installation effectiveness remains unconfirmed.[^1]

The evidence does not establish which recovery option is safest in every case. Require a verified access route and a configuration-matched procedure before authorising a change; do not substitute blanket update removal, credential deletion or authentication bypass for that decision.

## What we could not confirm

The research for this post (evidence as of 2026-12-14) did not settle the questions below, so nothing above answers them.

- What dated primary records and independently corroborated reports establish Windows Hello issues associated with December 2026 updates, and what remains unconfirmed?
- Which Windows versions, builds, update identifiers, device configurations and Windows Hello sign-in methods are affected, and how do personal and managed deployments differ?
- What evidence could show that the reported failures pre-date the updates or arise from policy, hardware, driver or account changes rather than the updates themselves?
- Is there evidence that targeted recovery is ineffective or less safe than update removal in any confirmed case, and what findings or subsequent fixes would require revising the guidance?

[^1]: [MO1587500 — Some users may be unable to sign in using Windows Hello after installing a December Windows update (Microsoft 365 suite incident) | M365 Archive](https://m365archive.com/health/MO1587500/)
[^2]: [Windows Hello Enhanced Sign-in Security | Microsoft Learn](https://learn.microsoft.com/en-us/windows-hardware/design/device-experiences/windows-hello-enhanced-sign-in-security)
[^3]: [When Windows Hello fails, the PIN fails too | everyWAN - IT Solutions](https://everywan.com/en/blog/when-windows-hello-fails-the-pin-fails-too)
[^4]: [Microsoft Details Windows Hello Sign-In Bug](https://www.abijita.com/microsoft-windows-hello-sign-in-bug-intune/)
[^5]: [Windows Hello Fails After KB5135566: What Intune Users Should Check First](https://malwaretips.com/blogs/windows-hello-kb5135566-intune-sign-in-issues/)
[^6]: [Use Group Policy to deploy a Known Issue Rollback - Windows Client | Microsoft Learn](https://learn.microsoft.com/en-us/troubleshoot/windows-client/group-policy/use-group-policy-to-deploy-known-issue-rollback)
