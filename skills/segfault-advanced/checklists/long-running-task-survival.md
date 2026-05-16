# Checklist: Keep a Long-Running Task Alive

Use this when you want a process to survive your SSH disconnect and remain easy to inspect later.

## Recommended pattern: `tmux` + persistent logs

1. Reconnect to the correct server.
2. Attach or create your main session:
   ```bash
   tmux attach -t segfault-main || tmux new -s segfault-main
   ```
3. Create a log directory for the app:
   ```bash
   mkdir -p /sec/logs/my-app
   ```
4. Start the app inside `tmux` and write logs under `/sec`:
   ```bash
   your-command 2>&1 | tee -a /sec/logs/my-app/app.log
   ```
5. Detach:
   ```text
   Ctrl-b d
   ```
6. Disconnect SSH.

## Recheck later

1. Reconnect.
2. Reattach:
   ```bash
   tmux attach -t segfault-main
   ```
3. Inspect the process and logs:
   ```bash
   ps -ef | grep your-command
   tail -n 50 /sec/logs/my-app/app.log
   ```

## If the task is a TCP service

Check the listening port:

```bash
ss -lntp | grep 8080
```

Replace `8080` with the actual port.

## Secondary pattern: detached non-interactive command

Only use this if you do not need an interactive console:

```bash
nohup your-command >/sec/logs/my-app/app.log 2>&1 &
```

Still verify it:

```bash
ps -ef | grep your-command
```

## Do not rely on this alone

- plain foreground SSH shell
- SSH keepalive without `tmux`
- logs under `/tmp`
