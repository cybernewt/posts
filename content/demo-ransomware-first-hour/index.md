---
title: "Demo: the first hour of a ransomware incident"
date: 2026-12-04
summary: A demo checklist for the first hour after ransomware is found, written to show how a how-to is laid out. It is general guidance, not a substitute for your own incident plan.
tags: [demo, ransomware, incident-response]
---

This is a **demo post**, showing a checklist layout. It is general guidance. Your own incident response plan, your insurer and your legal advisers come first.

## Before anything else

Stay calm and write things down. Note the time, who found it, and what they saw. Decisions in the first hour matter, and notes made later from memory are never as good.

## The first hour

1. **Contain.** Disconnect affected machines from the network, by unplugging the cable or turning off Wi-Fi. Do not wipe or rebuild them yet.
2. **Do not power off unless you have to.** Memory can hold evidence, such as encryption keys, that is lost when a machine shuts down.
3. **Protect the backups.** Check that backups are offline or otherwise out of reach, and keep them disconnected until you know how the attackers got in.
4. **Call for help.** Contact your incident response lead, your IT provider or retained responders, and your cyber insurer if you have one. Many policies require early notice.
5. **Preserve evidence.** Keep ransom notes, sample encrypted files and logs. Take photos of screens if that is quicker.
6. **Reset credentials from a clean machine.** Assume that accounts used on affected machines are exposed.

## Questions to answer next

- How did they get in? Phishing, an exposed remote access service and stolen credentials are the usual suspects.
- Did they take data before encrypting it? If so, this is a data breach as well, with its own notification duties.
- What must be restored first to keep the business running?

## Things to avoid

- Rushing to pay. Payment does not guarantee you get your data back, and it should be a considered decision made with advice.
- Restoring from backup before the attackers are out. They may simply encrypt the system again.
- Telling the world before you know the facts. Agree who speaks for the organisation.

## After the first hour

Keep a timeline, work out what was touched, and plan the rebuild. A review a few weeks later, covering what worked and what did not, is where most of the long-term improvement comes from.
