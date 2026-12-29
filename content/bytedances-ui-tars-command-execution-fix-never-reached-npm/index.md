---
title: ByteDance’s UI-TARS command execution fix never reached npm
date: '2026-12-29'
time: '22:01'
summary: ByteDance fixed a flaw that lets attackers run commands on UI-TARS MCP servers without credentials, but the fix never reached npm and a second flaw still affects localhost-only servers.
tags:
- vulnerability-management
- patch-management
- authentication
- ui-tars
- mcp
---

**TL;DR**

- VulnCheck added CVE-2026-81735 (CVSS 10.0) to its Known Exploited Vulnerabilities catalogue. The flaw allows command execution without credentials on reachable UI-TARS command servers.
- The affected npm versions are `mcp-http-server` 1.2.0–1.2.4 and `@agent-infra/mcp-server-commands` and `@agent-infra/mcp-server-filesystem` 1.2.0–1.2.29.
- ByteDance fixed the default listen address on GitHub on 1 July 2026 but never published the fix to npm.
- Administrators running these servers over HTTP should set `--host 127.0.0.1` now to close network access.
- A separate, unpatched DNS rebinding flaw (CVSS 9.6) can let a web page on the same private network run commands on a localhost-only server.

VulnCheck has added a flaw in ByteDance’s UI-TARS AI agent software to its Known Exploited Vulnerabilities catalogue.[^1] The flaw lets anyone who can reach the command server run shell commands without logging in.[^2] As recently as 28 December 2026, installing the latest Model Context Protocol (MCP) packages from npm still gave users the vulnerable code. Even servers built from ByteDance’s patched source and listening only on localhost remain vulnerable to a second flaw.[^1]

CVE-2026-81735 carries the maximum CVSS severity score of 10.0. VulnCheck listed it on 26 December 2026 after detecting activity on its network of decoy systems.[^1] The Hacker News says no details are available on how attackers are exploiting it in the wild.[^3]

## The help text said localhost, but the server listened on every interface[^2][^1]

ByteDance’s open-source UI-TARS lets AI agents use what they see on screen to control a computer. The UI-TARS-desktop repository contains a desktop app and a command-line agent called Agent TARS. Its MCP servers give agents access to shell commands, file operations and browser controls.[^1]

On 24 June 2025, the default listen address changed from the local machine to every network interface. The help text still told users the default was localhost.[^1]

When a user started a server in HTTP mode without specifying a host, `startServer.ts` in the shared `mcp-http-server` package used the IPv6 address `::`. That made both Streamable HTTP and server-sent events (SSE) connections available on every network interface.[^2]

Neither the command server nor the filesystem server supplied the shared library with authentication checks. Anyone who could reach the command server’s port could use its `run_command` tool to execute arbitrary shell commands with the privileges of the user running the server.[^2] The filesystem server let anyone list, read and write files, but only in directories its owner had allowed.[^1]

## The fixed and vulnerable builds both say 1.2.4[^1]

These npm packages expose the server to the network when started in HTTP mode without an explicit host.[^2][^1]

| npm package | Affected versions |
|---|---|
| `mcp-http-server` | 1.2.0 to 1.2.4[^1] |
| `@agent-infra/mcp-server-commands` | 1.2.0 to 1.2.29[^1] |
| `@agent-infra/mcp-server-filesystem` | 1.2.0 to 1.2.29[^1] |

ByteDance received a private report of the command execution flaw on 8 June 2026 and merged pull request #1918 on 1 July.[^1] Commit `c2ad42e3eb9b27830db41a3e6f51ca7179d9b168` restored the default listen address to `127.0.0.1`.[^2]

No npm release followed. The patched GitHub source kept the same `mcp-http-server` version number as the vulnerable npm package, 1.2.4, so scanners that rely on version numbers cannot tell them apart. ByteDance archived the UI-TARS-desktop repository on 9 November 2026, making it read-only.[^1]

The second flaw allows DNS rebinding and remains unpatched. Reported on 22 June 2026 and tracked as GHSA-h392-jwjc-v348, it has a CVSS 3.1 score of 9.6. The reports of active exploitation concern CVE-2026-81735, not this second flaw.[^1]

DNS rebinding can trick a browser into treating a web page and a service on the local machine as part of the same site. The `mcp-http-server` package does not check the HTTP `Host` header to reject requests for unfamiliar hostnames. The official MCP software kit includes that protection, but the server never enables it.[^1]

Chrome and recent Firefox versions block DNS rebinding against localhost from public websites, but not from pages on the same private network. Pluto Security demonstrated how the two flaws could work together: the researchers compromised an exposed server, hosted a web page on it and ran commands on a colleague’s laptop whose patched server listened only on `127.0.0.1`.[^1]

A malicious browser extension with permission to access `127.0.0.1` or all websites can also run commands on a local server, even with Chrome 159’s default settings.[^1]

## How to close network access now

Administrators who need HTTP should set `--host 127.0.0.1` now. That closes direct network access in the npm releases but does not protect against DNS rebinding or a malicious extension.[^1]

Pluto Security recommends removing the servers or switching to standard input and output (stdio) by leaving out both `--port` and `--host`.[^1] With stdio, the agent communicates with the server through a local process rather than a network port.

For developers building on `mcp-http-server`, the team’s advice is to set the host explicitly, reject unknown `Host` headers and reject requests that carry an `Origin` header.[^1]

Any machine whose server was ever reachable over the network warrants investigation, according to Pluto Security. Its researchers advise checking for unexpected child processes of the server, then rotating any SSH keys, cloud credentials and tokens the account running the server could read.[^1]

[^1]: [TARS Wars: UI-TARS CVE-2026-81735 Is Under Attack](https://pluto.security/blog/cvss-10-in-bytedance/), pluto.security
[^2]: [UI-TARS-desktop @agent-infra MCP Servers Bind Every Interface Without Authentication, Exposing Arbitrary Command Execution](https://www.vulncheck.com/advisories/ui-tars-desktop-agent-infra-mcp-servers-bind-every-interface-without-authentication-exposing-arbitrary-command-execution), vulncheck.com
[^3]: [Hackers Exploit CVSS 10.0 ByteDance UI-TARS Flaw Still Unpatched in 3 npm Packages](https://thehackernews.com/2026/12/hackers-exploit-cvss-100-bytedance-ui.html), thehackernews.com
