# Upload and Run a Node Task

## Local Prep

Keep source local, then upload the task directory:

```bash
skills/segfault-advanced/scripts/segfault-deploy-run \
  segfault-primary \
  ./my-node-task \
  my-node-task \
  'npm ci && npm start'
```

The helper uploads to `/sec/work/my-node-task` and starts remote `tmux` with logs
at `/sec/logs/my-node-task.log`.

## Manual Equivalent

```bash
rsync -az ./my-node-task/ segfault-primary:/sec/work/my-node-task/
ssh segfault-primary 'tmux new-session -d -s my-node-task "cd /sec/work/my-node-task && npm ci && npm start 2>&1 | tee -a /sec/logs/my-node-task.log"'
```

## Verify

```bash
ssh segfault-primary 'tmux ls; tail -n 80 /sec/logs/my-node-task.log'
```

Keep dependencies, source, outputs, and logs under `/sec/work` or `/sec/logs`.
