---
title: "Sample: every markdown feature in one post"
date: 2026-12-08
summary: Sample content for development. Exercises headings, lists, tables, code and quotes so the post styling can be checked at a glance.
tags: [sample, formatting]
---

This is a **sample post** bundled with the site for local development. It is not news. It exists so every piece of markdown the blog supports can be seen rendered in one place.

## Text and links

Body copy uses *emphasis*, **strong emphasis**, ~~strikethrough~~ and `inline code`. Links go to [a plain internal page](/blog) or to [an external source](https://example.com/advisory), and external links get `rel="noopener noreferrer"` automatically.

> Blockquotes are for quoting a vendor advisory or a researcher. They can run over
> more than one line, and carry **inline formatting**.

### Lists

An unordered list:

- Patch internet-facing systems first
- Rotate any credential that may have been exposed
- Check logs for the indicators below

An ordered list:

1. Identify the affected asset
2. Contain it
3. Recover, then review

A task list:

- [x] Read the advisory
- [ ] Confirm exposure
- [ ] Patch

## Code

Inline commands such as `Get-FileHash -Algorithm SHA256` sit in a sentence. Longer snippets get a block:

```bash
# Hash a suspicious file without opening it
sha256sum suspicious-attachment.bin
```

```json
{
  "indicator": "198.51.100.23",
  "type": "ipv4",
  "note": "Documentation address range, not a real indicator"
}
```

## Tables

| Severity | CVSS v3 score | Typical response           |
| -------- | ------------- | -------------------------- |
| Low      | 0.1 – 3.9     | Patch in the normal cycle  |
| Medium   | 4.0 – 6.9     | Patch within weeks         |
| High     | 7.0 – 8.9     | Patch within days          |
| Critical | 9.0 – 10.0    | Patch or mitigate at once  |

---

That is everything: headings, rules, quotes, lists, code and tables.
