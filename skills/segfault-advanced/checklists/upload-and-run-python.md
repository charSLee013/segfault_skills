# Checklist: Upload and Run a Python App

Use this for a Python script or service you want to keep under persistent storage on Segfault.

## Upload

If you already configured `info`, use the simple path:

```bash
scp -r ./my-python-app your-server-name:/sec/work/
```

If not, use the full reconnect-aware form:

```bash
scp -r -o "SetEnv SECRET=XXX..." ./my-python-app root@NNN.segfault.net:/sec/work/
```

## Prepare runtime on Segfault

```bash
mkdir -p /sec/logs/my-python-app
cd /sec/work/my-python-app
python3 -m venv .venv
. .venv/bin/activate
pip install -r requirements.txt
```

## Run under `tmux`

```bash
tmux new -s my-python-app
cd /sec/work/my-python-app
. .venv/bin/activate
python app.py 2>&1 | tee -a /sec/logs/my-python-app/app.log
```

Detach:

```text
Ctrl-b d
```

## Verify later

```bash
tmux attach -t my-python-app
tail -n 50 /sec/logs/my-python-app/app.log
ps -ef | grep app.py
```

If it serves HTTP locally:

```bash
ss -lntp | grep 8080
```

## Common mistakes

- storing the virtualenv outside `/sec`
- uploading to the wrong server because `SECRET` was not preserved
- running the app directly in the plain SSH shell
