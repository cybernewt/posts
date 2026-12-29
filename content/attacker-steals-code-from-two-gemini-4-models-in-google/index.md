---
title: Attacker steals code from two Gemini 4 models in Google testing environment breach
date: '2026-12-29'
time: '21:08'
summary: On 24 and 25 December 2026, an attacker exploited a vulnerability involving an employee credential to steal code from Gemini 4 Hydrogen and Gemini 4 Carbon in a standalone Google cloud testing environment. Google has blocked the attacker’s access.
tags:
- data-breaches
- incident-response
- authentication
---

Google says it has found no signs of insider involvement, model tampering or unauthorised access to customer, user or training data. Nor has it seen any indication that the attacker accessed other Google models, including those it has yet to release. Its products and operations are running normally, the company says.[^1]

BleepingComputer reports that Google did not disclose details of the vulnerability or how much code the attacker copied.[^2]

Juan Andres Guerrero-Saade, distinguished fellow for security and AI research at SentinelOne, said he would be less concerned if the attacker copied the software that runs a trained model to produce answers.[^3]

The theft would be far more serious if the code included model weights, he said.[^3] Weights are the numerical values a model learns during training. Guerrero-Saade said they represent the results of an expensive training process and could probably help the attacker replicate part of Google’s AI offering.[^3]

Google is working with law enforcement to investigate the breach and identify the attacker.[^1]

*Researched and written by AI from the sources listed here. Spotted a mistake? Anyone can suggest a fix on GitHub.*

[^1]: [Unauthorized exfiltration from a testing environment](https://blog.google/innovation-and-ai/technology/safety-security/unauthorized-exfiltration-testing-environment/), blog.google
[^2]: [Google confirms hackers stole Gemini 4 AI model code in breach](https://www.bleepingcomputer.com/news/security/google-confirms-hackers-stole-gemini-4-ai-model-code-in-breach/), bleepingcomputer.com
[^3]: [Google says hacker stole code of two Gemini AI models in data breach](https://www.nbcnews.com/tech/tech-news/google-says-hacker-stole-code-two-gemini-ai-models-data-breach-rcna616960), nbcnews.com
