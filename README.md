# cybernewt posts

The markdown posts for [cybernewt](https://github.com/cybernewt/site), and the checks that keep them valid.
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

## How posts reach the site

The site does not hold a copy of these files in git, and it never reads this repository. It reads each post from a
Cloudflare R2 bucket while it runs: the rendered article, its details and the markdown (the site's README, *Where posts
come from*, describes exactly what the bucket holds).

The site repository fills that bucket. On every push to `main` the workflow in `.github/workflows/ci.yml`:

1. runs the checks again, and
2. if they pass, sends a `posts-updated` event naming the commit to the site repository. Its *Publish posts* workflow
   checks out that commit, renders every post with the site's own code, writes the new and changed posts to the bucket
   and deletes the ones removed from here or turned into drafts. A post that cannot be rendered stops the publish
   before anything is written.

About a minute after the publish ends, the new post is live (the site keeps what it read for a minute). No deploy is
needed. A push that fails the checks sends nothing, but its files are still on `main`, and the site also publishes
`main` after each of its own deploys. To keep a bad post off `main` entirely, work in pull requests and require the
*check* job to pass before merging.

The workflow can also be run by hand from the Actions tab, which publishes `main` again.

### One-time setup

The workflow needs a token that is allowed to send events to the site repository. The built-in `GITHUB_TOKEN` cannot,
because it only works inside this repository.

1. Create a fine-grained personal access token whose only repository is `cybernewt/site`, with the
   *Contents: Read and write* permission. GitHub requires that permission to send a `repository_dispatch` event.
2. Save it in this repository under *Settings → Secrets and variables → Actions* as `SITE_DISPATCH_TOKEN`. Anyone with
   the token can push to the site repository and start publishes, so treat it like a password.

Until the secret exists the publish step fails with a message saying so. Re-run the workflow once it is added. The
site repository needs its own secrets for writing to the bucket; its README covers them.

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
