# Long-Running Task Survival Checklist

## Before Starting

```bash
skills/segfault-advanced/scripts/list-segfault-hosts
ssh segfault-primary 'cat /config/self/limits'
skills/segfault-advanced/scripts/segfault-keepalive-tmux segfault-primary
```

Keep one local tmux session attached to SSH while the free-tier server is in use.

## Remote Layout

```bash
ssh segfault-primary 'mkdir -p /sec/work/my-task /sec/logs /sec/run'
```

Put scripts and outputs under `/sec/work/my-task`. Put logs under
`/sec/logs/my-task.log`.

## Start the Task

```bash
ssh segfault-primary \
  'tmux new-session -d -s my-task "cd /sec/work/my-task && ./run.sh 2>&1 | tee -a /sec/logs/my-task.log"'
```

## Observe with One Loop

```bash
while true; do
  ssh segfault-primary 'date; tmux ls; tail -n 40 /sec/logs/my-task.log'
  sleep 60
done
```

Avoid parallel SSH/SFTP watchdogs on the free tier.

## Recover

```bash
ssh segfault-primary 'tmux attach -t my-task'
rsync -az segfault-primary:/sec/work/my-task/results/ ./results/
```

Remember: remote `tmux` survives ordinary SSH disconnects, but it does not
survive container destruction. Durable proof must be in `/sec/work` or
`/sec/logs`.
