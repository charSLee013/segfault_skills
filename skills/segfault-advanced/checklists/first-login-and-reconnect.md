# Checklist: First Login and Reconnect

Use this when you have just created a new Segfault server and want a safe setup path before doing real work.

## First login

1. Log in:
   ```bash
   ssh root@segfault.net
   ```
2. Start a persistent terminal session immediately:
   ```bash
   tmux new -s segfault-main
   ```
3. Create durable working paths:
   ```bash
   mkdir -p /sec/work /sec/bin /sec/logs /sec/tmp /sec/run
   ```
4. Set up the easier long-term login method:
   ```bash
   info
   ```
5. Before your first real disconnect, log out once and copy the full line that looks like:
   ```text
   Access with      : ssh -o "SetEnv SECRET=XXX..." root@NNN.segfault.net
   ```
6. Save that full reconnect command locally.

## Reconnect test

1. Reconnect using the saved command exactly.
2. Verify that you are back on the same server:
   ```bash
   hostname
   echo "$SF_HOSTNAME $SF_LID $SF_FQDN"
   ls /sec
   tmux attach -t segfault-main
   ```

## If `SetEnv` is not supported

Use the FAQ fallback:

```bash
SECRET=XXX ssh -o "SendEnv SECRET" root@segfault.net
```

Or:

```bash
ssh secret@NNN.segfault.net
```

## Success condition

You are done when:

- you can reconnect to the same server without guessing
- `/sec` still contains your setup directories
- your `tmux` session is still there
