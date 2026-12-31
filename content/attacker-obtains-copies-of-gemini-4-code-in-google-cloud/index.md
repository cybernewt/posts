---
title: Attacker obtains copies of Gemini 4 code in Google cloud testing breach
date: '2026-12-31'
time: '21:20'
summary: An attacker exploited a flaw involving a Google employee credential to obtain copies of code from versions of Gemini 4 Hydrogen and Gemini 4 Carbon.
tags:
- data-breaches
- incident-response
- authentication
- ai-security
---

**TL;DR**

- An attacker exploited a flaw involving an employee credential to breach a Google cloud testing environment on 24 and 25 December 2026.
- The attacker obtained copies of code from versions of Gemini 4 Hydrogen and Gemini 4 Carbon. Google’s security teams blocked the attacker’s access.
- Google says it found no signs of unauthorised access to customer, user or training data.
- Anthropic blocked similar break-in attempts and found no evidence of theft, a person familiar with the incident told Reuters.
- Reuters could not establish whether the same attacker targeted both companies, Security Affairs reported.

Anthropic detected and blocked attempts to breach its systems similar to the attack Google disclosed, a person familiar with the matter told Reuters.[^1] The person said Anthropic found no evidence of theft and no impact on its source code, customer or employee data, models or model weights – the numerical values a model learns during training.[^2]

At Google, the attacker exploited a vulnerability involving an employee credential to enter a standalone cloud testing environment hosting Gemini models on 24 and 25 December 2026. The attacker obtained copies of code from versions of two widely available models, Gemini 4 Hydrogen and Gemini 4 Carbon. Google’s security teams cut off the attacker’s access to the testing environment.[^3]

Google disclosed the breach on Tuesday, BleepingComputer reported.[^4] Google says it found no signs of model tampering, insider involvement or unauthorised access to customer, user or training data. It also says it found no indication that the attacker accessed other models, including those it has yet to release.[^3]

Google is working with law enforcement to identify the attacker.[^3] Security Affairs reported that Reuters could not establish whether the same person or group was behind both attacks.[^2]

Anthropic CEO Dario Amodei said the company had avoided a compromise but that luck can play a large part in who withstands an attack. He urged the whole AI industry to spend far more on security, even if that slows model development.[^5]

Amodei said Anthropic had spent the past few months moving some of its best staff from AI development to security. The company is making security its top priority in the new year and plans to step up that work in January.[^5]

Anthropic also backs legislation that would tie the amount of computing power available for AI research and development to meeting specific security standards or milestones.[^5]

[^1]: [Anthropic Also Faced Cyberattack Similar to One That Led to Google’s Gemini 4 Code Theft](https://thehackernews.com/2026/12/anthropic-also-faced-cyberattack.html), thehackernews.com
[^2]: [AI Giants Under Attack: Google Suffers Data Theft, Anthropic Stops Intrusion](https://securityaffairs.com/206971/ai/ai-giants-under-attack-google-suffers-data-theft-anthropic-stops-intrusion.html), securityaffairs.com
[^3]: [Unauthorized exfiltration from a testing environment](https://blog.google/innovation-and-ai/technology/safety-security/unauthorized-exfiltration-testing-environment/), blog.google
[^4]: [Anthropic confirms failed cyberattacks amid Google AI breach](https://www.bleepingcomputer.com/news/security/anthropic-confirms-failed-cyberattacks-amid-google-ai-breach/), bleepingcomputer.com
[^5]: [Thread by @DarioAmodei on Thread Reader App](https://threadreaderapp.com/thread/2138418069097906601.html), threadreaderapp.com
