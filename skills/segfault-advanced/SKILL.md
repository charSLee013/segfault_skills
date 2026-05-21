---
name: segfault-advanced
description: Use when working with Segfault disposable root servers, especially when an agent must reuse an existing server, preserve SECRET-based access, keep a foreground SSH control connection alive, run recoverable tasks under tmux, or upload and execute code under /sec.
---

# Segfault Advanced

Use Segfault as a scarce shared machine, not as a throwaway VM factory. The
default workflow is: reuse an existing `Host segfault-*`, keep one local tmux
window attached to SSH, put all durable work under `/sec`, and run long tasks in
remote `tmux` with logs under `/sec/logs`.

## Mandatory Order

1. Check `~/.ssh/config` for `Host segfault-*` entries before creating anything.
   Use `scripts/list-segfault-hosts` if available.
2. Prefer an existing host that has `HostName`, `IdentityFile`, and
   `SetEnv SECRET=...`. Missing `SECRET` means it is not a safe reusable entry.
3. Verify identity and limits before work:

   ```bash
   ssh segfault-primary 'hostname; cat /config/self/limits; ls -la /sec'
   ```

4. Keep a foreground SSH control connection open in local `tmux`:

   ```bash
   scripts/segfault-keepalive-tmux segfault-primary
   ```

5. Develop locally. Upload to `/sec/work/<task>` with `scp` or `rsync`.
6. Run long tasks inside remote `tmux`; write logs and outputs to `/sec/logs`
   and `/sec/work`, not to terminal scrollback.
7. If all reusable `segfault-*` hosts fail, create a replacement only after the
   failure is clear. Immediately write the new `Host segfault-*` block back to
   `~/.ssh/config` so later agents reuse it.

## Core Rules

- `~/.ssh/config` is the shared state source. Do not invent a second registry.
- Host aliases must use the `segfault-*` prefix.
- `SECRET` is the server identity. No `SECRET` or wrong `SECRET` can create a
  different server and make `/sec` look empty.
- The free tier requires an interactive first login: 30 second wait, keypress,
  then SECRET/key/config capture. Use `scripts/segfault-bootstrap` to turn the
  captured transcript into a reusable `segfault-*` entry.
- Local `tmux` protects the foreground SSH control connection. Remote `tmux`
  protects long-running commands from ordinary SSH disconnects.
- `tmux` does not protect against container destruction. Important work must
  land in `/sec/work` and `/sec/logs`.
- Read `/config/self/limits` at the start of each task. Respect `SERVERS`,
  `TX`, `MEMORY`, and `SYN_RATE`.
- Do not use masscan on Segfault. For HTTP/TLS fingerprint parity, prefer a
  JA3/TLS-compatible curl build such as `curl-impersonate`.
- If `curl-impersonate` is still not enough because the target requires a real
  browser, JavaScript execution, CDP, or browser fingerprint behavior, treat
  CloakBrowser as a heavy optional fallback. It is not the default path.
- Avoid parallel watchdog SSH/SFTP polling on the free tier. Use one observer or
  retrieval loop.

## What To Read Next

- Practical runbook and recovery details:
  `references/01-session-maintenance.md`
- First login/reconnect checklist:
  `checklists/first-login-and-reconnect.md`
- Long task survival checklist:
  `checklists/long-running-task-survival.md`
- Upload and run app checklists:
  `checklists/upload-and-run-python.md`,
  `checklists/upload-and-run-node.md`

This skill intentionally omits advanced networking and public publishing
features. Keep this project focused on shared Segfault reuse and recoverable
execution.
