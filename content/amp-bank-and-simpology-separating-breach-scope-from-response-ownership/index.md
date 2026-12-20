---
title: 'AMP Bank and Simpology: separating breach scope from response ownership'
date: 2026-12-20
time: "03:42"
summary: AMP Bank attributes the breach to Simpology, but customer exposure and notification depend on the supplier’s continuing investigation. Separate the system boundary, exposed records and response responsibilities.
tags: [third-party-risk, data-breaches, incident-response, financial-services]
draft: true
---

## TL;DR

On 18 December 2026, AMP Bank reported a breach involving mortgage technology supplier Simpology, with approximately 4,950 individuals preliminarily identified as having information accessed.[^1] Keep the reported supplier-system boundary separate from customer exposure, and track notification against verified individual records rather than treating that estimate as a completed affected-customer list. 

## Background

Simpology supports AMP Bank’s mortgage lending operations and processes customer information on the bank’s behalf. AMP Bank’s 18 December security alert places the incident within Simpology’s systems and says the bank itself was not hacked; that is the bank’s account, not an independently published technical finding.[^1][^2]

The important distinction is between where the incident occurred and whose information was exposed. AMP Bank says there is no impact to its savings and transaction accounts or account information. It nevertheless says accessed information includes mortgage applicants’ identity document details, names, contact details and mortgage application information, varying between customers. The account assurance should therefore not be read as an assurance that customer information was unaffected.[^1][^2][^1][^2][^2]

For a security team, the useful response structure is to keep three questions separate: which systems were involved, which individual records were exposed, and who must act next. In this case, the organisations’ notices place the incident at the supplier while making customer identification and direct notification a shared dependency: Simpology is establishing the affected list, and AMP Bank says it will contact customers once their information is verified.[^2]

## What happened

Simpology says it identified unauthorised activity on its Loanapp lending platform on 17 December and closed the access route by late morning that day. This is the supplier’s reported containment action, not independent confirmation of the incident’s complete technical scope.[^3][^3]

The supplier also says it temporarily took some Loanapp application services offline as a precaution. Restoration was conditional on completing security checks; as of 20 December, restoration is not confirmed. Keep the reported closure of the access route distinct from the status of those services.[^3][^3]

AMP Bank’s 18 December media statement says Simpology took containment steps and that the supplier’s preliminary investigation indicated information relating to approximately 4,950 individuals had been accessed. As of 20 December, that remains an approximate preliminary figure, not a final verified total; no published correction had revised the estimate. 

The bank’s fuller notices qualify that number rather than replace it. AMP Bank says it does not yet have a confirmed list of all affected customers and that Simpology is working to establish one. An estimate of the affected population and a verified list suitable for individual notification are therefore different response milestones. 

The possible exposure is also not identical for everyone. AMP Bank lists driver’s licence, passport and Medicare card information alongside names, contact details and mortgage application information, but says the information accessed varies between customers. The exact fields exposed for each individual are not yet established, so that list should not become a claim that every affected person lost every listed category.[^2][^2]

Simpology’s current preliminary account uses a different unit of scope: it says data relating to one lender customer was retrieved and that it has found no evidence of retrieval involving other customers. It does not name that lender. This supplier-level statement is not an alternative count of affected individuals, and its no-evidence wording remains a preliminary finding rather than a final assurance about every other customer.[^3]

The terminology also needs care. AMP Bank describes information as accessed, while Simpology describes data as retrieved. Whether retrieved data has been misused or published is unknown; neither term should be turned into a claim about those subsequent outcomes. 

Notification status is less clear than the response roles. AMP Bank’s security alert says direct contact will follow verification, while its My AMP login page says affected customers are being contacted as a priority. Those messages leave unresolved how far notification has progressed; they do not establish that every affected person has been identified or contacted. 

As of 20 December, Simpology says its investigation continues with external advisers and that it will share a fuller account when complete. No completion date or fuller account is yet published.[^3]

## What to do

**Maintain separate status entries.** Record the reported access-route closure, service availability and investigation status independently. Do not mark the whole incident resolved simply because one containment action is reported complete: Simpology’s restoration remains conditional and its investigation continues.[^3][^3][^3]

**Keep the exposure estimate provisional.** In an internal briefing, label approximately 4,950 as the preliminary number of individuals whose information was reportedly accessed. Track the verified affected-customer list separately, and avoid substituting Simpology’s one-lender finding for a person-level exposure count.[^3]

**Tie protective advice to individual exposure.** Use the reported data categories to organise response work, but distinguish possible categories from fields verified for a particular customer. AMP Bank says exposure varies, and its notification process depends on verification; do not present the entire category list as each person’s confirmed exposure.[^2]

**Make the handover explicit.** For response tracking, distinguish Simpology’s work to establish affected records from AMP Bank’s work to identify, contact and advise affected individuals. Record notification progress as unresolved rather than complete while the bank’s public messages differ. AMP Bank advises customers receiving suspicious communications to use official contact channels.[^2]

The transferable lesson is to close each response question on its own evidence: a containment statement does not supply an individual exposure record, and an exposure estimate does not demonstrate completed notification. Keep those milestones separate when briefing colleagues or assessing the next supplier update.[^3]

[^1]: [AMP Bank home loan customer security update](https://www.amp.com.au/about-amp/news/2026/december/AMP-Bank-home-loan-customer-security-update)
[^2]: [Security alerts - AMP](https://www.amp.com.au/amp/online-services/security-alerts)
[^3]: [update on the recent cyber incident – simpology](https://simpology.com.au/update-on-the-recent-cyber-incident/)
