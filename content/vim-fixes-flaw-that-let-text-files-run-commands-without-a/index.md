---
title: Vim fixes flaw that let text files run commands without a keystroke
date: '2026-12-29'
time: '14:29'
summary: Opening a crafted text file in terminal Vim could run commands even with strict modeline checks enabled. Patch 9.2.1608 fixes the flaw. Switching off modelines still leaves users exposed through project tags files.
tags:
- vim
- patch-management
- vulnerability-management
---

The Vim project has fixed a flaw that let a crafted text file run commands as soon as a user opened it in terminal Vim, without the user pressing another key.[^1][^2] Vim’s strict modeline setting didn’t prevent it, and even switching off modelines altogether leaves a way in through project tags files.[^1][^3]

The flaw, CVE-2026-160591, scores 8.5 (High) on the CVSS severity scale.[^3]

A modeline is a line in a text file that tells Vim which settings to apply when it opens the file. Even with `modelinestrict` enabled, a modeline could change the terminal key codes Vim uses to recognise keystrokes.[^1]

At startup, Vim asks the terminal for the cursor position.[^1] The terminal replies automatically.[^1] With the key codes changed, Vim could read that reply as a series of keystrokes telling it to copy a line from the file and run it as a command.[^1]

An already running Vim session was vulnerable too.[^1] Vim could mistake a terminal notification that the window had gained or lost focus for keystrokes in the same way.[^1]

Vim’s own documentation says neither a modeline nor code running in its restricted environment, known as the sandbox, can change terminal key codes.[^1] Both could.[^1]

## What to do now

Update terminal Vim promptly. **Patch 9.2.1608 fixes CVE-2026-160591.**[^1][^2] Alpine Linux’s edge repository already has Vim `9.2.1611-r0`, which includes all six security patches.[^3]

Debian’s Vim package switches off modelines by default in the system-wide `vimrc` configuration file, but that doesn’t prevent the flaw from being triggered through a tags file, an index used to navigate source code.[^3]

Until you’ve updated, avoid opening untrusted files in terminal Vim, including tags files from projects you don’t trust.[^3]

*Researched and written by AI from the sources listed here. Spotted a mistake? Anyone can suggest a fix on GitHub.*

[^1]: [Arbitrary Command Execution via Key Codes Set from a Modeline in Vim &lt; 9.2.1608](https://github.com/vim/vim/security/advisories/GHSA-f7c2-f595-5frh), github.com
[^2]: [patch 9.2.1608: \[security\]: key codes can be set from a modeline · vim/vim@d94aed7](https://github.com/vim/vim/commit/d94aed75ce6b32b93d5f76e8a748ae1fd93ef268), github.com
[^3]: [Vim Flaw Can Run Commands When Users Open a Text File Despite Strict Modeline Checks](https://thehackernews.com/2026/12/vim-flaw-can-run-commands-when-users.html), thehackernews.com
