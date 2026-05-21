# segfault-advanced skill

> 让 AI agent 以共享、可恢复的方式使用 Segfault：先复用同一台
> `segfault-*` 机器，保留 `SECRET`，本地 tmux 挂前台 SSH，远端
> `/sec` + tmux + 日志执行任务。

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Agent Skill](https://img.shields.io/badge/Agent-Skill-7c3aed)](skills/segfault-advanced/SKILL.md)

这是一个面向 **Segfault root server 实操** 的单技能仓库。它现在只保留一条主线：共享复用、可恢复执行、日志落盘、少创建新 VM。

## Quick Start

### Install for Codex

```bash
curl -fsSL https://raw.githubusercontent.com/charSLee013/segfault_skills/master/scripts/install-skill.sh | bash -s -- codex
```

### Install for Claude Code

```bash
curl -fsSL https://raw.githubusercontent.com/charSLee013/segfault_skills/master/scripts/install-skill.sh | bash -s -- claude
```

### Auto-detect Codex vs Claude

```bash
curl -fsSL https://raw.githubusercontent.com/charSLee013/segfault_skills/master/scripts/install-skill.sh | bash -s -- auto
```

The installer copies `skills/segfault-advanced/` into the selected user-level
skills directory and verifies `SKILL.md`, `references/`, `checklists/`, and
`scripts/`. It is idempotent: running the same command again replaces the same
target directory with the current skill contents instead of creating duplicate
skills.

## What This Skill Enforces

- `~/.ssh/config` is the shared state source.
- Reusable Segfault hosts must be named `Host segfault-*`.
- Each reusable host must include `SetEnv SECRET=...`.
- Agents must check existing `segfault-*` hosts before creating a new VM.
- If reuse fails and a new VM is created, the new key/config/SECRET must be
  written back to `~/.ssh/config` immediately.
- A local `tmux` session should keep the foreground SSH control connection open.
- Remote work runs under remote `tmux`, with durable files in `/sec/work` and
  logs in `/sec/logs`.
- Each job starts by reading `/config/self/limits`.
- Do not use masscan on Segfault.
- For HTTP/TLS fingerprint parity, prefer a JA3/TLS-compatible curl build such
  as `curl-impersonate`.
- If a target needs a real browser or JavaScript/CDP behavior after that,
  CloakBrowser is documented as a heavy optional fallback, not the default path.

## Typical Workflow

List reusable machines:

```bash
skills/segfault-advanced/scripts/list-segfault-hosts
```

Verify one:

```bash
ssh segfault-primary 'hostname; cat /config/self/limits; ls -la /sec'
```

Keep the control connection alive locally:

```bash
skills/segfault-advanced/scripts/segfault-keepalive-tmux segfault-primary
```

Upload local work and run it remotely:

```bash
skills/segfault-advanced/scripts/segfault-deploy-run \
  segfault-primary \
  ./my-task \
  my-task \
  './run.sh'
```

If no existing host works, capture the first-login transcript and write the new
shared entry:

```bash
ssh root@segfault.net | tee transcript.txt
skills/segfault-advanced/scripts/segfault-bootstrap \
  --from-transcript transcript.txt \
  segfault-primary
```

## Goal Controller Runner

For this repository's `goal/` controller, two runner scripts are intentionally
separated:

- Preflight understanding only:

```bash
bash scripts/run-ccd-goal-preflight.sh
```

- Real task execution:

```bash
bash scripts/run-ccd-goal-exec.sh
```

## Repository Layout

```text
.
├── README.md
├── LICENSE
├── scripts/
│   └── install-skill.sh
└── skills/
    └── segfault-advanced/
        ├── SKILL.md
        ├── scripts/
        │   ├── list-segfault-hosts
        │   ├── segfault-bootstrap
        │   ├── segfault-keepalive-tmux
        │   └── segfault-deploy-run
        ├── references/
        │   └── 01-session-maintenance.md
        └── checklists/
            ├── first-login-and-reconnect.md
            ├── long-running-task-survival.md
            ├── upload-and-run-python.md
            └── upload-and-run-node.md
```

## Sources and Grounding

This skill is grounded primarily in:

- Segfault main page: <https://www.thc.org/segfault/>
- Segfault FAQ: <https://www.thc.org/segfault/faq/>
- curl-impersonate: <https://github.com/lwthiker/curl-impersonate>

## License

MIT — see [LICENSE](LICENSE).
