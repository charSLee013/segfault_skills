# Session Maintenance and Running Your Own Programs on Segfault

This document is the operational foundation for the whole Segfault doc set.

If you only read one file before doing real work on Segfault, read this one.

Why this file matters:

- it explains how to get back to the same Segfault server
- it explains why your jobs sometimes disappear after SSH disconnect
- it explains where your code and logs should live
- it explains how to upload and run your own programs correctly

If you remember only one sentence, remember this one:

> Same `SECRET` + data in `/sec` + long-running work inside `tmux` = a stable Segfault workflow.

## 1. The four layers you need to understand

Most beginner mistakes happen because these four layers get mixed together:

1. **Segfault service login**
   - entering through `ssh root@segfault.net`
   - password is usually `segfault`
2. **Server identity**
   - controlled by `SECRET`
   - decides whether you return to the same private server or create a new one
3. **Persistent storage**
   - controlled by where you save files
   - usually `/sec` for durable work
4. **Process lifetime**
   - controlled by whether your job is tied to the foreground SSH shell
   - `tmux` is the default solution

These are different concerns.

Example:

- You can reconnect to the same server but still lose a job if it was not protected by `tmux`.
- You can keep a job alive in `tmux` but still lose your code if you stored it under a non-persistent path.

## 2. What the fixed password does and does not do

When you first create a server, you usually log in like this:

```bash
ssh root@segfault.net
```

The password is:

```text
segfault
```

That password only gets you into the Segfault service.

It does **not** mean "this is my personal server forever."

Your personal server identity is tied to `SECRET`, not to the word `segfault`.

## 3. What `SECRET` actually is

The Segfault FAQ explains that every new login generates a unique `SECRET`. That `SECRET` is what lets you later return to the same private server and reattach its persistent encrypted state.

In practical terms:

- same `SECRET` -> same Segfault server identity
- no `SECRET` or wrong `SECRET` -> a new Segfault server gets created

That is why people often think "my files are gone" when what really happened is:

- they connected without the old `SECRET`
- Segfault created a new server

## 4. When and where you see the `SECRET`

The most important beginner detail is this:

- you do **not** normally type the `SECRET` during the very first login
- you usually see it on the session output when you log out

The FAQ shows the logout message pattern:

```text
Access with      : ssh -o "SetEnv SECRET=XXX..." root@NNN.segfault.net
GOODBYE          : Join us - https://thc.org/ops
```

That `Access with` line is not a suggestion. It is your recovery path back to the same server.

## 5. First-login survival workflow

If this is your first time on a new Segfault server, do this in order.

### Step 1: Log in

```bash
ssh root@segfault.net
```

### Step 2: Start `tmux` immediately

```bash
tmux new -s segfault-main
```

Why:

- from this point on, your important work is inside a reattachable terminal session

### Step 3: Create persistent directories

```bash
mkdir -p /sec/work
mkdir -p /sec/bin
mkdir -p /sec/logs
mkdir -p /sec/tmp
mkdir -p /sec/run
```

Recommended purpose:

- `/sec/work`: source code, notes, project directories
- `/sec/bin`: binaries or wrappers you want to keep
- `/sec/logs`: log files
- `/sec/tmp`: persistent scratch space
- `/sec/run`: PID files, small runtime helper files, state markers

### Step 4: Run `info`

```bash
info
```

This gives you a cleaner long-term re-entry method. More on that below.

### Step 5: Before logging out for the first time, copy the full reconnect line

When you are ready to disconnect, log out once and capture the exact `Access with` line shown by Segfault.

Save it on your own workstation in a safe local note.

Do not save only part of it.

Do not assume you will remember it.

### Step 6: Test reconnect before starting serious work

Reconnect once using that saved command and confirm:

- you land on the same server
- `/sec` still contains the directories you made
- `tmux attach -t segfault-main` works

If you have not tested reconnect, you are still in setup mode, not production mode.

## 6. Safe reconnect methods

### Method A: Use the exact reconnect command shown on logout

This is the safest and most direct method.

```bash
ssh -o "SetEnv SECRET=XXX..." root@NNN.segfault.net
```

Parameter explanation:

- `ssh`: start an SSH client session
- `-o "SetEnv SECRET=XXX..."`: send the environment variable `SECRET` to the server
- `root@NNN.segfault.net`: connect to the specific Segfault host that previously held your server

### Method B: If your SSH client does not support `SetEnv`

The FAQ documents this fallback:

```bash
SECRET=XXX ssh -o "SendEnv SECRET" root@segfault.net
```

Parameter explanation:

- `SECRET=XXX`: define the local environment variable before running SSH
- `-o "SendEnv SECRET"`: ask the client to send your local `SECRET` variable to the server
- `root@segfault.net`: connect to the Segfault entry host

### Method C: Use the alternate `secret@...` login flow

The FAQ also documents:

```bash
ssh secret@NNN.segfault.net
```

You then provide:

- password: `segfault`
- your `SECRET` when prompted

This is useful if your client handles interactive prompts better than `SetEnv`.

## 7. `info`: the better long-term login workflow

The FAQ says:

```bash
info
```

will print helper instructions that look like:

```text
:Cut & Paste these lines to your workstation's shell to retain access:
cat >~/.ssh/id_sf-NNN-segfault-net <<'__EOF__'
-----BEGIN OPENSSH PRIVATE KEY-----
...
```

After following those instructions on your workstation, the FAQ says you can then use:

```bash
ssh  your-server-name
sftp your-server-name
scp  your-server-name:stuff.tar.gz ~/
```

### Why `info` is valuable

It solves several beginner problems at once:

- you no longer have to keep pasting the long `SetEnv SECRET=...` command
- uploads and downloads become much easier
- you reduce the chance of reconnecting to the wrong place

### Recommended beginner policy

Treat `info` as the normal access method after first setup.

Treat the raw `Access with ... SECRET=...` line as your emergency backup.

## 8. What survives and what does not

Segfault behaves differently from a normal VPS.

### Persistent areas

The FAQ says data here is intended to persist:

- your home directory
- `/sec`
- `/onion`
- `/everyone`

For everyday work, the safest default is:

- use `/sec` for projects
- use `/sec` for logs
- use `/sec` for binaries you want to keep

### Non-persistent areas

The FAQ says data in places like these is session-scoped:

- `/usr`
- `/tmp`
- other system areas outside your persistent storage

That means:

- temporary package installs may disappear after logout or server restart
- temporary build outputs in `/tmp` may disappear
- local edits to system paths may disappear

### Very important consequence

Do **not** treat a successful command like this:

```bash
apt install something
```

as meaning "this tool is now permanently available forever."

The FAQ explicitly says packages installed that way may only be usable until you log out, unless you deliberately install into persistent locations such as `/sec/usr`.

## 9. Recommended persistent project layout

Here is a beginner-friendly layout for one application:

```text
/sec/work/my-app/
  src/
  scripts/
  data/
  config/
  logs/        -> or use /sec/logs/my-app/
  .venv/       -> Python example
  package.json -> Node example
  run.sh
```

A stronger multi-project layout is:

```text
/sec/work/
  app-one/
  app-two/
/sec/bin/
/sec/logs/
  app-one/
  app-two/
/sec/run/
```

Recommendation:

- keep source code and project-local tools under `/sec/work/...`
- keep reusable binaries under `/sec/bin`
- keep logs under `/sec/logs/<app-name>/`
- keep small runtime files such as PID markers under `/sec/run`

## 10. Why SSH disconnect kills jobs

The core problem is not "Segfault is broken." The problem is usually process ownership and terminal attachment.

When you SSH in, you have:

- an SSH connection from your workstation
- a remote shell attached to that connection
- processes you start from that shell

If you start a command directly in the foreground:

```bash
python app.py
```

then that command is tied to your current shell and terminal session.

If the SSH connection drops, the foreground process may receive hangup-related behavior and stop.

That is why a stable workflow needs a separation between:

- the **interaction layer**: your SSH client and live shell
- the **job layer**: the long-running process you care about

The easiest way to separate them is `tmux`.

## 11. The four common ways to run work

### Option A: Foreground in plain SSH shell

Example:

```bash
python app.py
```

Best for:

- short commands you are actively watching

Bad for:

- anything you expect to survive disconnect

### Option B: Foreground inside `tmux`

Example:

```bash
tmux new -s app
python app.py
```

Best for:

- most long-running tasks
- servers
- development processes
- anything you want to inspect later interactively

This is the default recommendation.

### Option C: Detached one-liner with `nohup`

Example:

```bash
nohup python app.py >/sec/logs/my-app/app.log 2>&1 &
```

Best for:

- simple commands that do not need interactive management

Weaknesses:

- easier to lose track of
- harder for beginners to debug
- less convenient than `tmux` if the program is noisy or crashes early

### Option D: Boot-time restart via `/sec/usr/etc/rc.local`

Best for:

- programs you already tested manually
- simple restore-on-reboot behavior

Bad for:

- first attempts
- fragile one-liners you have not validated

## 12. Default recommendation: use `tmux` first

For beginners, the best default is:

1. log in to the correct server
2. attach or create a `tmux` session
3. run your long-lived program there
4. log output to persistent files if the program matters
5. detach from `tmux`

This gives you:

- process survival across normal SSH disconnect
- an interactive console when you come back
- easier debugging than detached one-liners

## 13. Basic `tmux` workflow

Start `tmux`:

```bash
tmux new -s segfault-main
```

Common commands:

- detach from session: `Ctrl-b d`
- list/select sessions: `Ctrl-b s`
- create new window: `Ctrl-b c`
- move between windows: `Ctrl-b n` and `Ctrl-b p`
- split pane horizontally: `Ctrl-b "`
- split pane vertically: `Ctrl-b %`

Recommended window layout:

- `main`: general shell work
- `app`: your main program
- `logs`: `tail -f` views
- `net`: tunnels and network helpers
- `transfer`: uploads/downloads

### Reattach later

```bash
tmux attach -t segfault-main
```

Parameter explanation:

- `attach`: reconnect to an existing `tmux` session
- `-t segfault-main`: target the session named `segfault-main`

### Increase scrollback history

THC's cheat sheet recommends:

```bash
tmux set-option -g history-limit 65535
```

Why this helps:

- longer command output stays visible
- easier to review startup errors and logs

## 14. Logging strategy for long-running tasks

For important work, do not rely only on what is visible in the terminal right now.

Use persistent log files under `/sec/logs`.

Example:

```bash
mkdir -p /sec/logs/my-app
python app.py 2>&1 | tee -a /sec/logs/my-app/app.log
```

Parameter explanation:

- `2>&1`: merge standard error into standard output
- `tee -a`: show output on screen and append to a file

Why this pattern is good:

- you can watch the output live
- you still have a file after detach/reconnect

For simple detached jobs:

```bash
nohup python app.py >/sec/logs/my-app/app.log 2>&1 &
```

Parameter explanation:

- `nohup`: ignore hangup signal
- `>/sec/logs/my-app/app.log`: write standard output to the log file
- `2>&1`: write standard error to the same log file
- `&`: run in background

## 15. SSH keepalive: useful, but not the main protection

This is generic SSH advice, not a Segfault-specific identity mechanism.

If your local network is unstable, SSH keepalives can reduce the chance of idle disconnects.

Client-side example:

```bash
ssh -o ServerAliveInterval=30 -o ServerAliveCountMax=3 your-server-name
```

Parameter explanation:

- `ServerAliveInterval=30`: send a keepalive every 30 seconds
- `ServerAliveCountMax=3`: give up after 3 unanswered keepalives

Important:

- this helps keep the SSH connection healthy
- this does **not** replace `tmux`
- if your only protection is SSH keepalive and the network still drops, foreground jobs can still be lost

Use keepalive as comfort, not as the core design.

## 16. How to know whether a job is still running

Useful checks:

```bash
tmux ls
ps -ef | grep app.py
ss -lntp
tail -f /sec/logs/my-app/app.log
```

What each tells you:

- `tmux ls`: whether your sessions still exist
- `ps -ef | grep app.py`: whether the process is still alive
- `ss -lntp`: whether a TCP service is listening
- `tail -f`: whether the program is still producing useful logs

For a service bound to a known local port:

```bash
ss -lntp | grep 8080
```

## 17. Uploading your own code and files

There are several practical upload paths.

### Method A: `scp` with the raw `SECRET` reconnect workflow

The FAQ documents:

```bash
scp -o "SetEnv SECRET=XXX..." local-file root@NNN.segfault.net:/sec/work/
```

Use this when:

- you have not yet finished setting up `info`
- you want to upload one or two files quickly

### Method B: `scp` after using `info`

Once `info` has created a simpler alias on your workstation:

```bash
scp ./app.py your-server-name:/sec/work/my-app/
```

Use this when:

- you already set up the `info`-based SSH alias
- you want the least error-prone workflow

This is the best normal workflow for most users.

### Method C: `sftp` after using `info`

The FAQ also shows:

```bash
sftp your-server-name
```

Use this when:

- you want an interactive file transfer session
- you are uploading multiple files manually

### Method D: browser/file-browser route

The FAQ documents:

```bash
ssh -L2900:0:2900 -o "SetEnv SECRET=XXX..." root@<servername>
startfb
```

and then browse to:

```text
http://127.0.0.1:2900
```

Use this when:

- you prefer a browser-based file transfer workflow

### Secondary methods

The THC cheat sheet also includes terminal-driven transfer patterns using `tmux`, `screen`, HTTP, and `gs-netcat`. Those are useful, but they should be backup methods for most beginners, not the primary upload path.

## 18. Common upload pitfall: sending files to the wrong server

This is one of the easiest mistakes to make.

You think:

- "I uploaded my code successfully"

What actually happened:

- you connected without the original `SECRET`
- Segfault created a new server
- your upload landed on that new server

Prevention:

1. reconnect using the tested `SECRET`-aware command or `info` alias
2. check `hostname`
3. check `echo "$SF_HOSTNAME $SF_LID $SF_FQDN"`
4. confirm your existing `/sec/work/...` tree is visible before uploading more

## 19. Running your own programs correctly

The basic rule is:

- store the program under `/sec`
- run it in `tmux` unless you have a good reason not to
- log to `/sec/logs`

Below are the three most common patterns.

## 20. Scenario A: running a Python program

### Recommended layout

```text
/sec/work/my-python-app/
  app.py
  requirements.txt
  .venv/
```

### Upload code

From your workstation:

```bash
scp -r ./my-python-app your-server-name:/sec/work/
```

### Create a persistent virtual environment

On Segfault:

```bash
cd /sec/work/my-python-app
python3 -m venv .venv
. .venv/bin/activate
pip install -r requirements.txt
```

Why this is a good default:

- the virtualenv lives under `/sec`
- it survives reconnect and normal server reuse
- it does not depend on the ephemeral system Python package area in the same way that ad hoc global installs do

### Run interactively in `tmux`

```bash
tmux new -s my-python-app
cd /sec/work/my-python-app
. .venv/bin/activate
python app.py 2>&1 | tee -a /sec/logs/my-python-app/app.log
```

### Run detached if you really need it

```bash
cd /sec/work/my-python-app
. .venv/bin/activate
nohup python app.py >/sec/logs/my-python-app/app.log 2>&1 &
```

### Verify

```bash
ps -ef | grep app.py
tail -n 50 /sec/logs/my-python-app/app.log
```

If it is a server:

```bash
ss -lntp | grep 8080
```

## 21. Scenario B: running a Node application

### Recommended layout

```text
/sec/work/my-node-app/
  package.json
  package-lock.json
  node_modules/
  server.js
```

### Upload code

```bash
scp -r ./my-node-app your-server-name:/sec/work/
```

### Install dependencies in the project directory

On Segfault:

```bash
cd /sec/work/my-node-app
npm install
```

Why this matters:

- local project dependencies under the project directory are easier to keep persistent
- avoid relying on global installs in ephemeral locations unless you fully understand the consequences

### Run in `tmux`

```bash
tmux new -s my-node-app
cd /sec/work/my-node-app
node server.js 2>&1 | tee -a /sec/logs/my-node-app/app.log
```

### Verify

```bash
ps -ef | grep node
tail -n 50 /sec/logs/my-node-app/app.log
ss -lntp | grep 3000
```

## 22. Scenario C: running a single binary or compiled program

### Recommended layout

Option 1:

```text
/sec/bin/my-tool
```

Option 2:

```text
/sec/work/my-binary-app/my-tool
```

### Make it executable

```bash
chmod 755 /sec/bin/my-tool
```

### Run in `tmux`

```bash
tmux new -s my-tool
/sec/bin/my-tool 2>&1 | tee -a /sec/logs/my-tool/run.log
```

### Detached version

```bash
nohup /sec/bin/my-tool >/sec/logs/my-tool/run.log 2>&1 &
```

### Verify

```bash
ps -ef | grep my-tool
tail -n 50 /sec/logs/my-tool/run.log
```

## 23. Where to place different kinds of things

Use this table as a quick memory aid.

| Item | Recommended place | Why |
| --- | --- | --- |
| source code | `/sec/work/<project>/` | persistent and organized |
| Python venv | `/sec/work/<project>/.venv/` | survives reconnect |
| logs | `/sec/logs/<project>/` | persistent and easy to inspect |
| helper binaries | `/sec/bin/` | reusable across projects |
| runtime state files | `/sec/run/` | keeps PID or state data organized |
| temporary scratch that should survive reconnect | `/sec/tmp/` | persistent scratch |
| throwaway session-only temp files | `/tmp/` | fine if loss is acceptable |

## 24. How to stop programs safely

### If running inside `tmux`

Reattach:

```bash
tmux attach -t my-python-app
```

Then stop the program with:

- `Ctrl-C` if the app handles it properly
- or the app's own shutdown command

### If running detached

Find it:

```bash
ps -ef | grep app.py
```

Then stop by PID if needed:

```bash
kill PID
```

Use a stronger signal only if necessary and only if you understand the consequences.

## 25. `/sec/usr/etc/rc.local`: when to use it

The FAQ points to:

```text
/sec/usr/etc/rc.local
```

This file is executed on bootup.

Good use cases:

- restart a known-good wrapper script
- export a few required environment variables
- relaunch a service you already validated manually

Bad use cases:

- complex setup logic on day one
- untested chains of shell commands
- commands with no logging

### Safe wrapper-script pattern

Instead of stuffing everything directly into `rc.local`, create a project runner:

```bash
/sec/work/my-python-app/run.sh
```

Example:

```bash
#!/bin/sh
cd /sec/work/my-python-app || exit 1
. .venv/bin/activate
exec python app.py >>/sec/logs/my-python-app/app.log 2>&1
```

Then your `rc.local` can stay simple:

```bash
#!/bin/sh
/sec/work/my-python-app/run.sh &
```

Why this is better:

- easier to test manually
- easier to debug
- easier to version with your project

## 26. Manual first, automation second

Before adding anything to `rc.local`, prove manually that:

1. the program starts cleanly
2. the log path is correct
3. the program can find its config and dependencies
4. the working directory is correct
5. you know how to stop and inspect it

Only after that should you automate.

## 27. End-to-end scenario 1: first server, reconnect tomorrow

1. Log in:
   ```bash
   ssh root@segfault.net
   ```
2. Start `tmux`:
   ```bash
   tmux new -s segfault-main
   ```
3. Create persistent directories:
   ```bash
   mkdir -p /sec/work /sec/bin /sec/logs /sec/tmp /sec/run
   ```
4. Run:
   ```bash
   info
   ```
5. Log out once and copy the full `Access with ... SECRET=...` line.
6. Save that line locally.
7. Reconnect using that exact line.
8. Verify:
   ```bash
   ls /sec
   tmux attach -t segfault-main
   ```

If that works, your identity and recovery path are set up correctly.

## 28. End-to-end scenario 2: upload a Python script and keep it running

1. On your workstation:
   ```bash
   scp -r ./my-python-app your-server-name:/sec/work/
   ```
2. On Segfault:
   ```bash
   mkdir -p /sec/logs/my-python-app
   cd /sec/work/my-python-app
   python3 -m venv .venv
   . .venv/bin/activate
   pip install -r requirements.txt
   ```
3. Start a protected runtime:
   ```bash
   tmux new -s my-python-app
   cd /sec/work/my-python-app
   . .venv/bin/activate
   python app.py 2>&1 | tee -a /sec/logs/my-python-app/app.log
   ```
4. Detach with `Ctrl-b d`.
5. Disconnect SSH.
6. Reconnect later with your tested method.
7. Reattach:
   ```bash
   tmux attach -t my-python-app
   ```
8. Inspect logs if needed:
   ```bash
   tail -n 50 /sec/logs/my-python-app/app.log
   ```

## 29. End-to-end scenario 3: local web app plus tunnel later

1. Upload your app to `/sec/work/my-web-app/`.
2. Prepare logs:
   ```bash
   mkdir -p /sec/logs/my-web-app
   ```
3. Start the web app in `tmux`:
   ```bash
   tmux new -s my-web-app
   cd /sec/work/my-web-app
   python app.py 2>&1 | tee -a /sec/logs/my-web-app/app.log
   ```
4. Verify it listens locally:
   ```bash
   ss -lntp | grep 8080
   ```
5. Start the public tunnel in a second session:
   ```bash
   tmux new -s my-web-tunnel
   cloudflared tunnel --url http://127.0.0.1:8080 --no-autoupdate
   ```
6. Copy the HTTPS URL shown by `cloudflared`.
7. Later, if something looks wrong, inspect both sessions separately:
   ```bash
   tmux attach -t my-web-app
   tmux attach -t my-web-tunnel
   ```

## 30. Common beginner mistakes and recoveries

### Mistake 1: forgetting to save `SECRET`

Symptom:

- you know you had a server, but you do not know how to reconnect to it

Recovery:

- if you still have a live session, capture the reconnect line before logging out again
- if you already set up `info`, use the generated alias and key material

### Mistake 2: reconnecting without `SECRET`

Symptom:

- "my files are gone"
- different hostname
- missing old `/sec` content

Cause:

- a fresh server was created

Recovery:

- reconnect using the correct old `SECRET`

### Mistake 3: storing code outside `/sec`

Symptom:

- source tree or dependencies disappear after restart/reconnect

Recovery:

- move the project under `/sec/work/...`

### Mistake 4: starting the app in the foreground plain shell

Symptom:

- app dies after SSH disconnect

Recovery:

- rerun it inside `tmux`

### Mistake 5: using SSH keepalive as the only protection

Symptom:

- job still dies on a real disconnect

Recovery:

- protect the job with `tmux`, not just keepalive

### Mistake 6: writing logs to `/tmp`

Symptom:

- logs vanish after session turnover

Recovery:

- store logs in `/sec/logs/...`

### Mistake 7: adding broken commands to `rc.local`

Symptom:

- service does not come back after reboot
- no obvious error output

Recovery:

- move startup logic into a wrapper script
- run it manually first
- log output explicitly

### Mistake 8: assuming "process survived" means "environment survived"

Even if you return to the same server identity, not every system-level change under ephemeral locations is guaranteed to persist.

Keep the durable parts of your workflow under `/sec`.

## 31. Safe default routine for everyday use

Use this routine every time:

```bash
ssh your-server-name
tmux attach -t segfault-main || tmux new -s segfault-main
cd /sec/work
```

If you have not yet set up `info`, use your tested `SECRET`-aware reconnect command instead of `ssh your-server-name`.

Why this is a good default:

- reconnects to the same server
- reuses your old `tmux` session if present
- drops you into persistent storage

## 32. Minimal starter checklist

Do this once per new Segfault server:

1. Log in.
2. Start `tmux`.
3. Create `/sec/work`, `/sec/bin`, `/sec/logs`, `/sec/tmp`, and `/sec/run`.
4. Run `info`.
5. Capture and save the raw `Access with ... SECRET=...` line.
6. Test reconnect once.
7. Upload a tiny test file into `/sec/work`.
8. Detach and reattach to `tmux`.
9. Only then start real work.

## 33. References

- Segfault FAQ: <https://www.thc.org/segfault/faq/>
- Segfault main page: <https://www.thc.org/segfault/>
- THC cheat sheet, transfer and tmux sections: <https://github.com/hackerschoice/thc-tips-tricks-hacks-cheat-sheet>
