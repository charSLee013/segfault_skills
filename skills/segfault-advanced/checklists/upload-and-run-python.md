# Upload and Run a Python Task

## Local Prep

Keep source local, then upload the task directory:

```bash
skills/segfault-advanced/scripts/segfault-deploy-run \
  segfault-primary \
  ./my-python-task \
  my-python-task \
  'python3 -m venv .venv && . .venv/bin/activate && pip install -r requirements.txt && python app.py'
```

The helper uploads to `/sec/work/my-python-task` and starts remote `tmux` with
logs at `/sec/logs/my-python-task.log`.

## Manual Equivalent

```bash
rsync -az ./my-python-task/ segfault-primary:/sec/work/my-python-task/
ssh segfault-primary 'tmux new-session -d -s my-python-task "cd /sec/work/my-python-task && python3 -m venv .venv && . .venv/bin/activate && pip install -r requirements.txt && python app.py 2>&1 | tee -a /sec/logs/my-python-task.log"'
```

## Verify

```bash
ssh segfault-primary 'tmux ls; tail -n 80 /sec/logs/my-python-task.log'
```

Keep virtualenvs, source, outputs, and logs under `/sec/work` or `/sec/logs`.
