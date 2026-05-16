# Using GSocket from Segfault

GSocket is THC's relay-based toolkit for connecting two systems that cannot reach each other directly because of NAT or firewalls.

For beginners, the safest and most useful GSocket workflows on Segfault are:

- SSH to a self-controlled host through the relay
- SFTP between Segfault and a self-controlled host
- mount a self-controlled remote directory
- copy files with `blitz`
- create a SOCKS proxy path through a self-controlled host

This guide intentionally avoids covert or offensive usage patterns.

## 1. What GSocket is good at

The official README describes GSocket as a way for two users behind NAT or firewalls to establish a secure TCP connection through the Global Socket Relay Network.

Why it fits Segfault well:

- your other host may also be behind NAT
- you may not want to open a public listener
- you still want SSH, SFTP, or file transfer

## 2. The main tools you will see

### `gsocket`

Wraps an existing program so it becomes reachable through the relay network.

Useful beginner case:

- wrapping `sshd`

### `gs-netcat`

General-purpose relay tool for traffic forwarding, PTY, file transfer helpers, and SOCKS mode.

Useful beginner case:

- SOCKS relay through a self-controlled host

### `gs-sftp`

SFTP through the relay network.

Useful beginner case:

- file transfer between Segfault and your own machine

### `gs-mount`

Mount a directory from a self-controlled host through the relay.

### `blitz`

Copy files through the relay, implemented as a wrapper over `gs-netcat` and `rsync`.

## 3. Shared secrets: `-s` and `-k`

Most GSocket subcommands use one of these:

- `-s SECRET`
- `-k FILE`

### `-s SECRET`

Provide the shared secret directly on the command line.

Beginner example:

```bash
gs-sftp -s MySecret -l
```

### `-k FILE`

Read the shared secret from a file.

This is cleaner and safer than putting a secret in shell history.

Example:

```bash
printf '%s\n' 'MySecret' >/sec/work/gsocket.key
chmod 600 /sec/work/gsocket.key
gs-sftp -k /sec/work/gsocket.key -l
```

Parameter explanation:

- `chmod 600`: owner can read and write; others cannot

Beginner recommendation:

- use `-k` once you move beyond one-off tests

## 4. Workflow A: expose SSH from a self-controlled host

The official README gives this exact pattern.

On the host you control:

```bash
gsocket /usr/sbin/sshd
```

On the client side:

```bash
gsocket ssh root@gsocket
```

What is happening:

- `gsocket` wraps the SSH service in the relay network
- the client-side `gsocket ssh ...` connects to it through GSocket rather than direct TCP reachability

Why this is useful:

- no direct inbound public SSH listener required
- helpful when your other host is behind NAT

## 5. Workflow B: SFTP between Segfault and your own host

This is one of the best beginner workflows.

### Server side

On the host that will provide files:

```bash
gs-sftp -s MySecret -l
```

### Client side

On the other side:

```bash
gs-sftp -s MySecret
```

Now you can use SFTP over the relay.

### Important options

- `-l`: server mode
- `-s SECRET`: shared secret
- `-k FILE`: read secret from file
- `-R`: read-only server mode

### Beginner-safe pattern

If you are sharing files from your own workstation to Segfault and you only want Segfault to download, use:

```bash
gs-sftp -s MySecret -l -R
```

Why `-R` matters:

- it denies write operations
- safer when you only need read access

## 6. Workflow C: mount a remote directory

`gs-mount` is useful when you want the remote files to appear as a mounted directory.

### Server side

From the directory you want to share:

```bash
cd /path/you/want/to/share
gs-mount -s MySecret -l
```

### Client side

On Segfault or the other machine:

```bash
mkdir -p ~/gs-remote
gs-mount -s MySecret ~/gs-remote
```

Parameter explanation:

- final `~/gs-remote`: local mountpoint where the remote files will appear

Useful options:

- `-l`: server mode
- `-s SECRET`: shared secret
- `-k FILE`: read secret from file
- `-R`: read-only share

## 7. Workflow D: copy files with `blitz`

`blitz` is great when you want structured file copy rather than an interactive file browser.

### Server side

Choose the destination directory first:

```bash
mkdir -p /sec/work/blitz-recv
cd /sec/work/blitz-recv
blitz -s MySecret -l
```

### Client side

Send a file:

```bash
blitz -s MySecret ./example.txt
```

Send recursively while preserving structure:

```bash
blitz -s MySecret /path/to/project
```

Useful options:

- `-l`: server mode
- `-s SECRET`: shared secret
- `-k FILE`: secret file
- `-f FILE`: read list of source files from a file or stdin
- `-o RSOPT=...`: pass options to `rsync`

### Example: read file list from stdin

```bash
find . -name '*.md' | blitz -s MySecret -f -
```

Parameter explanation:

- `find . -name '*.md'`: produce a list of Markdown files
- `-f -`: tell `blitz` to read the file list from standard input

## 8. Workflow E: SOCKS relay through a self-controlled host

The README shows this pattern:

On the host that should act as the exit:

```bash
gs-netcat -l -S
```

On the client side:

```bash
gs-netcat -p 1080
```

Then use the client-side SOCKS proxy locally:

```bash
curl --socks4a 127.0.0.1:1080 http://example.com
```

What the flags mean here:

- `-l`: server/listening mode
- `-S`: act as a SOCKS4/4a/5 server
- `-p 1080`: use local port `1080` for the forwarding side

Important note:

- this is best used when the "exit" side is a machine you control and trust

## 9. Core `gs-netcat` options beginners should know

From the official man page:

- `-l`: server mode
- `-s SECRET`: shared secret
- `-k FILE`: secret file
- `-p PORT`: listen on or forward to the chosen port
- `-d IP`: destination IPv4 address for port forwarding
- `-S`: SOCKS4/4a/5 server mode
- `-v`: verbose output
- `-w`: client waits for the listening server to become available
- `-g`: generate a secure random password

Beginner advice:

- use `-g` to generate a strong secret
- prefer `-k FILE` over `-s SECRET` for repeated use

Example:

```bash
gs-netcat -g
```

This prints a random password you can store in a file.

## 10. Recommended secret-handling pattern

Create one file:

```bash
gs-netcat -g >/sec/work/gsocket.key
chmod 600 /sec/work/gsocket.key
```

Then reuse it:

```bash
gs-sftp -k /sec/work/gsocket.key -l
```

and:

```bash
blitz -k /sec/work/gsocket.key -l
```

This keeps your shell history cleaner and avoids hand-typing mistakes.

## 11. Run long-lived GSocket services in `tmux`

Examples:

```bash
tmux new -s gs-sftp
gs-sftp -k /sec/work/gsocket.key -l -R
```

```bash
tmux new -s blitz
cd /sec/work/blitz-recv
blitz -k /sec/work/gsocket.key -l
```

Why this helps:

- easier to inspect logs
- service survives SSH disconnect
- consistent with Segfault's general session-maintenance model

## 12. Common beginner mistakes

### Mistake 1: secrets do not match

Symptom:

- connection never forms

Fix:

- verify both sides used the same `-s` value or the same `-k` file content

### Mistake 2: wrong side is server mode

Symptom:

- both sides wait forever or both sides try to connect

Fix:

- one side uses `-l`
- the other side does not

### Mistake 3: trying the wrong tool first

If your goal is "I just need files", start with `gs-sftp` or `blitz`, not raw `gs-netcat`.

If your goal is "I need the remote directory to look mounted", start with `gs-mount`.

### Mistake 4: no controlled destination directory

With `blitz`, always `cd` into a destination directory first on the server side so you know where files land.

## 13. Which GSocket subcommand should I choose?

Use this quick selector:

- `gsocket /usr/sbin/sshd`: when you want SSH to a host through the relay
- `gs-sftp`: when you want file transfer with familiar SFTP semantics
- `gs-mount`: when you want remote files to appear as a mounted directory
- `blitz`: when you want efficient copy workflows
- `gs-netcat -l -S`: when you want a SOCKS path through a self-controlled host

## 14. Beginner starter recipes

### Recipe 1: safely share files read-only from your laptop to Segfault

On your laptop:

```bash
tmux new -s gs-sftp
cd /path/to/share
gs-sftp -s MySecret -l -R
```

On Segfault:

```bash
gs-sftp -s MySecret
```

### Recipe 2: copy build artifacts from Segfault back to your own host

On your own host:

```bash
mkdir -p ~/segfault-artifacts
cd ~/segfault-artifacts
blitz -s MySecret -l
```

On Segfault:

```bash
cd /sec/work/project/dist
blitz -s MySecret ./*
```

### Recipe 3: make your own host a controlled SOCKS exit for Segfault-side testing

On your own host:

```bash
gs-netcat -l -S
```

On the client side:

```bash
gs-netcat -p 1080
curl --socks4a 127.0.0.1:1080 http://example.com
```

## 15. References

- GSocket README: <https://github.com/hackerschoice/gsocket>
- `gs-netcat` man page: <https://hackerschoice.github.io/gs-netcat.1.html>
- `gs-sftp` man page: <https://hackerschoice.github.io/gs-sftp.1.html>
- `gs-mount` man page: <https://hackerschoice.github.io/gs-mount.1.html>
- `blitz` man page: <https://hackerschoice.github.io/blitz.1.html>
