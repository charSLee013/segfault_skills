# segfault-advanced skill

> 让 AI agent 更稳地使用 Segfault：重连同一台服务器、保活任务、上传和运行程序、以及正确使用 reverse port / cloudflared / WireGuard / GSocket。

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Agent Skill](https://img.shields.io/badge/Agent-Skill-7c3aed)](skills/segfault-advanced/SKILL.md)

这是一个面向 **Segfault root server 实操** 的单技能仓库。它不讲抽象理念，重点是把最容易出错的地方打包成一个可以安装给 Codex 或 Claude 的 skill：

- `SECRET` 怎么获取、保存、验证
- 怎么确保回到的是同一台 Segfault 服务器
- SSH 断开后如何保证任务不死
- 自己的 Python / Node / 单二进制程序应该放哪、怎么跑
- 什么时候用 reverse port，什么时候用 `cloudflared`
- 什么时候该上 WireGuard 或 GSocket

## Quick Start

如果你只想复制一条命令直接安装，不想先 clone 到本地：

### Install this skill to talk to your Claude Code

```bash
curl -fsSL https://raw.githubusercontent.com/charSLee013/segfault_skills/master/scripts/install-skill.sh | bash -s -- claude
```

### Install this skill for Codex

```bash
curl -fsSL https://raw.githubusercontent.com/charSLee013/segfault_skills/master/scripts/install-skill.sh | bash -s -- codex
```

### Auto-detect Codex vs Claude

```bash
curl -fsSL https://raw.githubusercontent.com/charSLee013/segfault_skills/master/scripts/install-skill.sh | bash -s -- auto
```

这三条命令都不需要你先把仓库 clone 到本地。脚本会：

- 从 GitHub 下载本 skill
- 安装到对应的 user-level skills 目录
- 校验 `SKILL.md`、`references/`、`checklists/`
- 打印最终安装路径

## Install

你安装的实际 skill 内容在：

```text
skills/segfault-advanced/
```

### A. One-command remote install

No local clone required:

```bash
curl -fsSL https://raw.githubusercontent.com/charSLee013/segfault_skills/master/scripts/install-skill.sh | bash -s -- codex
```

or:

```bash
curl -fsSL https://raw.githubusercontent.com/charSLee013/segfault_skills/master/scripts/install-skill.sh | bash -s -- claude
```

or:

```bash
curl -fsSL https://raw.githubusercontent.com/charSLee013/segfault_skills/master/scripts/install-skill.sh | bash -s -- auto
```

### B. One-command local install

From a cloned copy of this repository:

```bash
bash scripts/install-skill.sh codex
```

or:

```bash
bash scripts/install-skill.sh claude
```

or:

```bash
bash scripts/install-skill.sh auto
```

What the script does:

- copies `skills/segfault-advanced/` into your user-level skills directory
- verifies that `SKILL.md`, `references/`, and `checklists/` are present
- prints the final install path

### C. Codex manual install

Clone this repository, then copy the skill directory into your Codex skills path:

```bash
git clone https://github.com/charSLee013/segfault_skills.git
cp -R segfault_skills/skills/segfault-advanced ~/.codex/skills/segfault-advanced
```

If you use `CODEX_HOME`, install to:

```text
$CODEX_HOME/skills/segfault-advanced
```

### D. Claude Code manual install

Clone this repository, then copy the skill directory into your Claude skills path:

```bash
git clone https://github.com/charSLee013/segfault_skills.git
cp -R segfault_skills/skills/segfault-advanced ~/.claude/skills/segfault-advanced
```

### E. Paste this into Claude Code

If you like the “install this skill to talk to your Claude Code” style, paste this:

```text
Install the segfault-advanced skill for me.

1. Download and run:
   curl -fsSL https://raw.githubusercontent.com/charSLee013/segfault_skills/master/scripts/install-skill.sh | bash -s -- claude
2. Verify that SKILL.md, references/, and checklists/ are present.
3. Tell me the final install path.
```

### F. Or paste this to your AI agent

```text
Install the segfault-advanced skill for me:

1. Run the published installer script from:
   https://raw.githubusercontent.com/charSLee013/segfault_skills/master/scripts/install-skill.sh
2. Use target:
   - codex for Codex
   - claude for Claude Code
   - auto if the environment should be detected automatically
3. Verify that SKILL.md, references/, and checklists/ are present.
4. Tell me the final install path.
```

### G. Codex-specific installer route

If this repository is published on GitHub, Codex users can also use the GitHub skill-install flow instead of copying the directory manually. Manual install is still the canonical path for this repository.

## What you get

安装后，这个 skill 会帮助 agent 更稳地处理：

- `SECRET` 获取、保存、验证、重连
- `info` 免密码/简化登录工作流
- `/sec`、`/tmp`、`/sec/usr` 的持久化边界
- `tmux` / `nohup` / `rc.local` 的使用场景
- Python / Node / 单二进制程序的上传、运行、日志和保活
- reverse port / `cloudflared` / WireGuard / GSocket 的选择和用法

## Use cases

### Case 1: “Why did my Segfault files disappear?”

The answer is often not data loss. It is usually one of:

- reconnecting without the original `SECRET`
- starting work before testing reconnect
- storing important files outside persistent paths

The skill routes the agent to the practical recovery and prevention flow.

### Case 2: “How do I keep my job alive after SSH disconnect?”

The skill explains:

- why plain foreground shells are fragile
- when to use `tmux`
- when `nohup` is enough
- when `/sec/usr/etc/rc.local` is appropriate

### Case 3: “How do I upload and run my own program on Segfault?”

The skill gives operational patterns for:

- `scp` / `sftp`
- Python apps with persistent virtualenvs
- Node apps with project-local dependencies
- single static binaries
- logs, reattach, and verification

### Case 4: “How do I expose or route traffic correctly?”

The skill covers:

- reverse port for temporary raw `IP:PORT`
- `cloudflared` for browser-friendly HTTPS URLs
- WireGuard for custom exit routing
- GSocket for peer-to-peer style SSH/SFTP/mount/relay between self-controlled hosts behind NAT

## What this is

This repository packages a single installable agent skill for **real Segfault operations**.

It is designed for:

- Codex users
- Claude Code users
- anyone who wants a portable skill folder instead of loose notes

It is not designed as:

- a general Linux sysadmin skill
- an offensive operations playbook
- a multi-skill suite

## Repository layout

```text
.
├── README.md
├── LICENSE
└── skills/
    └── segfault-advanced/
        ├── SKILL.md
        ├── references/
        │   ├── 01-session-maintenance.md
        │   ├── 02-reverse-port.md
        │   ├── 03-cloudflared.md
        │   ├── 04-wireguard.md
        │   └── 05-gsocket.md
        └── checklists/
            ├── first-login-and-reconnect.md
            ├── long-running-task-survival.md
            ├── upload-and-run-python.md
            ├── upload-and-run-node.md
            └── publish-web-service.md
```

## How the skill is organized

### `SKILL.md`

The entrypoint. It is intentionally short and discovery-focused:

- when the skill applies
- which bundled reference to open next
- which checklist to use for copy-paste execution

### `references/`

The long-form, explanation-heavy docs:

- `SECRET`
- `info`
- `/sec`
- `tmux`
- runtime layout
- upload workflows
- reverse port
- `cloudflared`
- WireGuard
- GSocket

### `checklists/`

Short operational playbooks for the most common tasks.

## Sources and grounding

This skill is grounded primarily in:

- Segfault main page: <https://www.thc.org/segfault/>
- Segfault FAQ: <https://www.thc.org/segfault/faq/>
- Segfault WireGuard docs: <https://www.thc.org/segfault/wireguard/>
- GSocket project docs: <https://github.com/hackerschoice/gsocket>
- THC cheat sheet: <https://github.com/hackerschoice/thc-tips-tricks-hacks-cheat-sheet>

## License

MIT — see [LICENSE](LICENSE).
