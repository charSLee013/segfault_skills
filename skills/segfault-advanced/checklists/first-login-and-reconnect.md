# First Login and Reconnect Checklist

## Reuse Existing Host First

```bash
skills/segfault-advanced/scripts/list-segfault-hosts
ssh segfault-primary 'hostname; cat /config/self/limits; ls -la /sec'
```

Proceed only if the chosen host is a `Host segfault-*` entry with
`SetEnv SECRET=...`.

## Keep the Control Connection Open

```bash
skills/segfault-advanced/scripts/segfault-keepalive-tmux segfault-primary
```

This keeps a local tmux window attached to the foreground SSH session.

## Create Only After Reuse Fails

```bash
ssh root@segfault.net | tee transcript.txt
```

Handle the interactive free-tier flow: password, 30 second wait, keypress, and
the printed key/config/SECRET block. If the prompt asks whether to show the
SECRET, answer yes and keep the full transcript.

Then save it under the shared naming rule:

```bash
skills/segfault-advanced/scripts/segfault-bootstrap \
  --from-transcript transcript.txt \
  segfault-primary
```

## Verify the Saved Host

```bash
ssh segfault-primary 'hostname; cat /config/self/limits; mkdir -p /sec/work /sec/bin /sec/logs /sec/tmp /sec/run; ls -la /sec'
```

Do not start real work until reconnect proves that `SECRET` returns to the same
server.
