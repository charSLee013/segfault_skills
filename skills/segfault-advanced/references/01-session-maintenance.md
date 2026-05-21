# Segfault Shared Reuse Runbook

This is the operational path for Segfault free-tier work. Treat the server as a
shared scarce resource. Always try to reuse `Host segfault-*` from
`~/.ssh/config` before creating a new server.

## 1. Reuse Before Create

List known hosts:

```bash
skills/segfault-advanced/scripts/list-segfault-hosts
```

Or inspect manually:

```bash
grep -nE '^[[:space:]]*Host[[:space:]]+segfault-' ~/.ssh/config
```

A reusable block must contain:

```sshconfig
Host segfault-primary
    User root
    HostName lsd.segfault.net
    IdentityFile ~/.ssh/id_sf-lsd-segfault-net
    SetEnv SECRET=...
```

`SECRET` is the server identity. If the client reconnects without the original
`SECRET`, Segfault may create a different server and the old `/sec` will appear
to be gone.

Verify the host before doing work:

```bash
ssh segfault-primary 'hostname; cat /config/self/limits; ls -la /sec'
```

If this fails for every `segfault-*` host, creating a replacement is allowed.
After creation, immediately save the new key/config/SECRET back into
`~/.ssh/config` under a `segfault-*` alias.

## 2. First Login and Bootstrap

First login is interactive:

```bash
ssh root@segfault.net
```

Expect the free-tier flow:

- password prompt
- 30 second wait
- a "Press any key to continue" prompt
- optional prompt to print the `SECRET`
- server creation
- printed private key, SSH config, and `SECRET`

Keep that SSH session in the foreground. Copy the full printed block to a local
transcript file, then convert it into a reusable host:

```bash
skills/segfault-advanced/scripts/segfault-bootstrap \
  --from-transcript transcript.txt \
  segfault-primary
```

The script backs up `~/.ssh/config`, writes the private key, and appends a
`Host segfault-primary` block with `SetEnv SECRET=...`.

## 3. Local and Remote tmux

Use local `tmux` to keep the foreground SSH control connection visible and
alive:

```bash
skills/segfault-advanced/scripts/segfault-keepalive-tmux segfault-primary
```

Use remote `tmux` for task execution:

```bash
ssh segfault-primary
tmux new -s task-name
cd /sec/work/task-name
./run.sh 2>&1 | tee -a /sec/logs/task-name.log
```

`tmux` is not persistence by itself. If the container is destroyed, tmux and its
scrollback are gone. Persist code, logs, and outputs under `/sec`.

## 4. Durable Layout

Create this once per server:

```bash
ssh segfault-primary 'mkdir -p /sec/work /sec/bin /sec/logs /sec/tmp /sec/run'
```

Use:

- `/sec/work/<task>` for uploaded source, scripts, and outputs
- `/sec/logs/<task>.log` for command logs
- `/sec/bin` for reusable binaries or wrappers
- `/sec/tmp` for scratch that should survive reconnects
- `/sec/run` for small state markers

Avoid relying on `/tmp`, `/usr`, or terminal scrollback for anything important.

## 5. Local Build, Upload, Remote Run

The stable pattern is local editing plus remote execution:

```bash
skills/segfault-advanced/scripts/segfault-deploy-run \
  segfault-primary \
  ./my-task \
  my-task \
  './run.sh'
```

The helper uploads `./my-task` to `/sec/work/my-task`, creates
`/sec/logs/my-task.log`, and starts the command inside remote `tmux`.

Manual equivalent:

```bash
rsync -az ./my-task/ segfault-primary:/sec/work/my-task/
ssh segfault-primary 'mkdir -p /sec/logs && tmux new-session -d -s my-task "cd /sec/work/my-task && ./run.sh 2>&1 | tee -a /sec/logs/my-task.log"'
```

## 6. Limits Shape the Task

Read this before each real job:

```bash
ssh segfault-primary 'cat /config/self/limits'
```

Pay attention to:

- `SERVERS`: free-tier server count is scarce; reuse first.
- `TX`: large downloads and uploads are slow.
- `MEMORY` and `CPUS`: build and scan jobs must fit the box.
- `SYN_RATE` and `SYN_BURST`: network probing must be slow and deliberate.

Do not use masscan on Segfault. It conflicts with the free-tier rate limits and
is not an appropriate default for this environment.

For HTTP/TLS parity, prefer `curl-impersonate` or another JA3/TLS-compatible
curl build. Install reusable binaries under `/sec/bin`, not under `/usr/local`
unless you accept losing them on lifecycle changes.

If `curl-impersonate` is still blocked because the target needs a real browser,
JavaScript execution, CDP, or browser fingerprint behavior, CloakBrowser is a
heavy optional fallback. It is a patched Chromium wrapper, not the default
Segfault path.

Start with the smallest smoke test:

```bash
docker run --rm cloakhq/cloakbrowser cloaktest
```

If a long-lived CDP service is truly needed, bind it only to loopback:

```bash
docker run -d --name cloak -p 127.0.0.1:9222:9222 cloakhq/cloakbrowser cloakserve
```

Treat `127.0.0.1:9222` as a full browser-control endpoint. Do not expose it
publicly. CloakBrowser can require Docker or a large browser download, Chromium
system libraries, fonts, and Xvfb/headed mode on harder sites, so use it only
after the lighter HTTP/TLS path is insufficient.

## 7. Recovery and Cleanup

To inspect a running job:

```bash
ssh segfault-primary 'tmux ls; tail -n 80 /sec/logs/task-name.log'
```

To retrieve results:

```bash
rsync -az segfault-primary:/sec/work/task-name/results/ ./results/
```

Avoid aggressive parallel polling. Free-tier Segfault can fail or lock when
multiple SSH/SFTP observers hit the same server at once. Prefer one loop:

```bash
while true; do
  ssh segfault-primary 'date; tmux ls; tail -n 20 /sec/logs/task-name.log'
  sleep 60
done
```

Only destroy a server after extracting useful artifacts and confirming no other
user or agent needs it. If you do destroy it, remember that remote tmux and
non-`/sec` state disappear.
