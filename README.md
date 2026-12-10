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

You need [GHC and cabal](https://www.haskell.org/ghcup/) (GHC 9.10, cabal 3.16 are what CI uses). Run the commands from
the root of this repository. The first run downloads and builds a few libraries, which takes a few minutes. After that
it is quick. There is no project file: the dependencies are listed at the top of `scripts/check.hs`.

The same checks run on every pull request and every push to `main`. A post that fails them does not get
published.

## How posts reach the site

The site does not hold a copy of these files in git. Its build (`npm run build` in
[cybernewt/site](https://github.com/cybernewt/site)) starts by pulling `content/` and `schema/` from this repository's
`main` branch, then generates every page and an index (`/posts.json`) from them. The live site is static files: it never
calls GitHub and never reads a post per request.

So publishing is a deploy of the site. On every push to `main` the workflow in `.github/workflows/ci.yml`:

1. runs the checks again, and
2. if they pass, sends a `posts-updated` event to the site repository. Its *Test and deploy* workflow starts, skips its
   tests (no code changed), builds with the latest posts and deploys.

A couple of minutes later the new post is live. A push that fails the checks sends nothing, but its files are still on
`main`, so the site's next deploy would pick them up (the site skips a post it cannot read and logs why). To keep a bad
post off `main` entirely, work in pull requests and require the *check* job to pass before merging.

The workflow can also be run by hand from the Actions tab, which redeploys the site without changing anything.

### One-time setup

The workflow needs a token that is allowed to send events to the site repository. The built-in `GITHUB_TOKEN` cannot,
because it only works inside this repository.

1. Create a fine-grained personal access token whose only repository is `cybernewt/site`, with the
   *Contents: Read and write* permission. GitHub requires that permission to send a `repository_dispatch` event.
2. Save it in this repository under *Settings → Secrets and variables → Actions* as `SITE_DISPATCH_TOKEN`. Anyone with
   the token can trigger deploys of the site, so treat it like a password.

Until the secret exists the publish step fails with a message saying so. Re-run the workflow once it is added. The
site repository needs its own secrets for deploying; its README covers them.

## Licence

GPL-3.0, see `LICENSE`.
