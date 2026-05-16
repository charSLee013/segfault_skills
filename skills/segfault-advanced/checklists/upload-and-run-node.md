# Checklist: Upload and Run a Node App

Use this for a Node-based service or script you want to keep persistent on Segfault.

## Upload

Preferred if `info` is already set up:

```bash
scp -r ./my-node-app your-server-name:/sec/work/
```

Fallback:

```bash
scp -r -o "SetEnv SECRET=XXX..." ./my-node-app root@NNN.segfault.net:/sec/work/
```

## Prepare runtime on Segfault

```bash
mkdir -p /sec/logs/my-node-app
cd /sec/work/my-node-app
npm install
```

This keeps the project and its local dependencies under persistent storage.

## Run under `tmux`

```bash
tmux new -s my-node-app
cd /sec/work/my-node-app
node server.js 2>&1 | tee -a /sec/logs/my-node-app/app.log
```

Detach:

```text
Ctrl-b d
```

## Verify later

```bash
tmux attach -t my-node-app
tail -n 50 /sec/logs/my-node-app/app.log
ps -ef | grep node
```

If it exposes a local port:

```bash
ss -lntp | grep 3000
```

## Common mistakes

- relying on global installs instead of project-local runtime state
- writing logs to non-persistent locations
- forgetting to verify that you reconnected to the same server before upload
