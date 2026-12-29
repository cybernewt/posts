# cybernewt posts

The markdown posts for [cybernewt](https://cybernewt.net), and the checks that keep them valid.
Write a post here, merge it, and a few minutes later it is on the site.

## Layout

```
content/
  <slug>/
    index.md          the post
    ...               optional: files that belong to this post, such as images
schema/
  post.schema.json    what the frontmatter may contain
scripts/check.hs       the checker and its tests, in Haskell (one file)
```

- **One folder per post.** The folder name is the post's address: `content/patch-tuesday-recap/` becomes
  `/blog/patch-tuesday-recap`. Use lowercase words joined by hyphens, and avoid renaming once published.
- **The frontmatter is a contract.** `schema/post.schema.json` lists every field, and the checker rejects anything
  else, so a typo like `tag:` is caught here instead of silently ignored.

## Writing a post

Create `content/<slug>/index.md`:

```md
---
title: "Patch Tuesday, in short"
date: 2026-12-09
summary: One or two sentences, shown under the title in lists.
tags: [microsoft, patching]
---

The body is GitHub-flavoured markdown: headings, lists, tables, task lists, footnotes and fenced code.
```

| Field     | Required | Rules                                                                  |
| --------- | -------- | ---------------------------------------------------------------------- |
| `title`   | yes      | Up to 120 characters. Quote it if it contains a colon                  |
| `date`    | yes      | `YYYY-MM-DD`, a real date. Newest first on the site                    |
| `time`    | no       | `"HH:MM"`, 24-hour, UTC: when the post was made. Quote it           |
| `summary` | yes      | 20 to 280 characters                                                   |
| `tags`    | yes      | One to six, no repeats, lowercase words joined by hyphens (`supply-chain`) |
| `draft`   | no       | `true` keeps the post off the site while you write it                  |

Raw HTML in the body is dropped when the site renders it, so stick to markdown. The site does not yet resolve
relative image links such as `![](chart.png)`, so link images by full address for now.

## Checking your work

```sh
cabal run scripts/check.hs              # validates every post and says exactly what is wrong
cabal run scripts/check.hs -- --test    # tests for the checker itself
```

You need [GHC and cabal](https://www.haskell.org/ghcup/). CI uses GHC 9.14.1 and cabal 3.18.2.0, the versions GitHub's
runners already have installed. Run the commands from the root of this repository. The first run downloads and compiles
a few small libraries, which takes a couple of minutes. After that it takes a second or two. There is no project file: the
libraries are listed at the top of `scripts/check.hs`, along with a date that fixes which versions of them are used.

## Publishing

Every push to `main` that changes a post is checked again, and once it passes the posts are published to the site, usually within a few
minutes. A push that fails the checks does not start a publish, but
its files are still on `main` and can be published later. To keep a bad post off `main` entirely, work in pull requests
and wait for the *check* job to pass before merging. It only runs when something in `content/` changes, so do not make it
a required check: pull requests that change no post would wait for it forever.

## Licence

The articles and the software in this repository are licensed separately. [`LICENSE`](LICENSE) explains the
structure and lists exactly which files each licence covers.

| What                                                                              | Licence                                                                       |
| --------------------------------------------------------------------------------- | ----------------------------------------------------------------------------- |
| `content/`: articles, blog posts and other original editorial content             | CC BY-NC-ND 4.0, in [`LICENSE-CC-BY-NC-ND`](LICENSE-CC-BY-NC-ND)              |
| `scripts/`, `schema/`, `.github/`, supporting files and this README               | MIT, in [`LICENSE-MIT`](LICENSE-MIT)                                          |
| The CyberNewt name, logo and associated branding                                  | All rights reserved                                                           |

In short: you may share the articles for non-commercial purposes, with credit and unchanged, but not publish modified
versions. You may reuse the code, schema and workflows under the MIT licence. The name and branding are not licensed
for use. Third-party materials keep their own licences. Earlier versions of this repository were published under
different terms; the new terms apply going forward and do not take away anything already received. See `LICENSE`.
