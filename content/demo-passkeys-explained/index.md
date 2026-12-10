---
title: "Demo: passkeys explained without the jargon"
date: 2026-12-07
summary: A demo explainer on what passkeys are, why they resist phishing, and what to check before switching an account over to one.
tags: [demo, explainer, authentication]
---

This is a **demo post**, written to show an explainer. The technical points are accurate, but it is not tied to any news event.

## The short version

A passkey replaces your password with a pair of cryptographic keys. The **private key** stays on your device. The **public key** is stored by the website. To sign in, your device proves it holds the private key, usually after you unlock it with a fingerprint, face or PIN. No secret ever travels to the site, so there is nothing for an attacker to steal from the site's password database.

## Why they resist phishing

A passkey is bound to the real website address it was created for. If you land on a look-alike page such as `examp1e.com`, your device will not offer the passkey, because it was never registered there. With a password, you can be tricked into typing it on the wrong site. With a passkey, that mistake is not possible.

## What to check before switching

| Question | Why it matters |
| -------- | -------------- |
| Where is the passkey stored? | Some are tied to one device, others sync through your phone or password manager |
| What if I lose that device? | Make sure you have a second sign-in method or a recovery route |
| Does the site still allow passwords? | If it does, an attacker may still try the password route |

## A sensible way to start

1. Pick one important account, such as your email.
2. Add a passkey in its security settings.
3. Keep your existing recovery method until you have tested the passkey on a second device.
4. Repeat for other accounts over time.

Passkeys do not fix everything. Malware on your device, or someone who can unlock it, is still a problem. They do remove the most common route in: a stolen or guessed password.
