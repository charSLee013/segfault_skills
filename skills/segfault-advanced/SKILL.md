---
name: segfault-advanced
description: Use when working with Segfault disposable root servers, especially when the user needs to reconnect to the same server with SECRET, preserve long-running work across SSH disconnects, upload or run their own programs under persistent storage, expose a service through reverse port or cloudflared, or route traffic through Segfault using WireGuard or GSocket.
---

# Segfault Advanced

This skill is for practical work on Segfault root servers. It focuses on the parts that usually go wrong in real use: reconnecting to the same server, keeping tasks alive after SSH disconnect, storing code and logs in the right place, and choosing the right network path for exposure or routing.

## How to use this skill

Start by routing the task to the right bundled file:

- Reconnect, `SECRET`, `info`, `/sec`, `tmux`, uploads, running your own programs:
  `references/01-session-maintenance.md`
- Temporary public `IP:PORT` exposure:
  `references/02-reverse-port.md`
- HTTPS publishing through Cloudflare Tunnel:
  `references/03-cloudflared.md`
- Sending Segfault traffic through your own exit path:
  `references/04-wireguard.md`
- SSH, SFTP, mounting, or relaying traffic between self-controlled hosts behind NAT:
  `references/05-gsocket.md`

Use the short operational checklists when the user wants a copy-paste flow instead of a detailed explanation:

- first login and preserving `SECRET`:
  `checklists/first-login-and-reconnect.md`
- keeping jobs alive after disconnect:
  `checklists/long-running-task-survival.md`
- uploading and running a Python app:
  `checklists/upload-and-run-python.md`
- uploading and running a Node app:
  `checklists/upload-and-run-node.md`
- publishing a local web service:
  `checklists/publish-web-service.md`

## Core rules

- `SECRET` decides whether the user returns to the same Segfault server.
- `/sec` is the default persistent home for code, logs, and reusable tools.
- `tmux` is the default protection layer for long-running work.
- `info` is the preferred long-term access workflow once the first login is complete.
- Reverse port and `cloudflared` solve inbound access.
- WireGuard and GSocket solve outbound routing or peer-to-peer reachability.

## Common mistakes to catch early

- Reconnecting without the old `SECRET` and accidentally creating a fresh server.
- Running long-lived work in the foreground plain SSH shell instead of `tmux`.
- Installing or storing important runtime state in non-persistent locations like `/tmp` or ephemeral system paths.
- Treating SSH keepalive as a substitute for `tmux`.
- Uploading code to the wrong Segfault server because identity was not verified first.
