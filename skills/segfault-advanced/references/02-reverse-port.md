# Reverse Port on Segfault

Segfault's reverse port feature gives your current server one temporary public `IP:PORT` mapping. A connection made to that public address is forwarded back to the same port number on your Segfault server.

This is the fastest built-in way to expose one temporary TCP service.

Good use cases:

- temporarily sharing an HTTP server you started yourself
- receiving a webhook from a service you control
- testing that a self-owned service on Segfault can be reached from outside

This document focuses on those safe and authorized uses.

## 1. What reverse port actually does

If Segfault tells you your reverse port is:

```text
203.0.113.10:1234
```

then any TCP connection to `203.0.113.10:1234` will be forwarded to **your Segfault server on port `1234`**.

Important limitation:

- the inside port and outside port are the same in the built-in workflow described by the FAQ

## 2. How to request a reverse port

Run this inside your Segfault server:

```bash
curl sf/port
```

The FAQ says this assigns one public port to your server and that the assignment is temporary.

Typical output concept:

```text
New reverse Port is 203.0.113.10:1234
```

## 3. Where the assigned values are stored

The FAQ says you can also inspect:

```bash
cat /config/self/reverse_ip
cat /config/self/reverse_port
```

These files are useful when:

- you forgot to copy the port shown on login
- you want to script service startup
- you want to print a shareable URL automatically

## 4. Temporary nature and expectations

The FAQ explicitly warns that the public `IP:PORT` is ephemeral and may change every few days.

That means reverse port is best for:

- short-lived testing
- ad hoc sharing
- temporary callbacks

It is **not** the best choice for:

- stable public URLs
- services that must keep the same public address for a long time
- production publishing

For those cases, use `cloudflared` instead. See [03-cloudflared.md](03-cloudflared.md).

## 5. Simplest safe example: temporary HTTP share

Start a small HTTP server on the assigned port:

```bash
PORT="$(cat /config/self/reverse_port)"
IP="$(cat /config/self/reverse_ip)"

echo "Your temporary URL is: http://${IP}:${PORT}"
python -m http.server "${PORT}"
```

Parameter explanation:

- `PORT="$(cat /config/self/reverse_port)"`: read the assigned reverse port into a shell variable
- `IP="$(cat /config/self/reverse_ip)"`: read the public reverse IP into a shell variable
- `python -m http.server "${PORT}"`: start Python's built-in HTTP server on that exact port

Why the port must match:

- Segfault forwards external traffic arriving at the public reverse port to the same port number inside your server

## 6. Recommended way to run it

Run the HTTP service inside `tmux`:

```bash
tmux new -s reverse-port
PORT="$(cat /config/self/reverse_port)"
python -m http.server "${PORT}"
```

Then detach with:

```text
Ctrl-b d
```

Why this matters:

- your SSH disconnect will not kill the server
- it is easier to come back later and inspect logs

## 7. A better static-files pattern

If you only want to share a specific directory:

```bash
mkdir -p /sec/work/share
cd /sec/work/share
PORT="$(cat /config/self/reverse_port)"
python -m http.server "${PORT}"
```

This is better than starting from `/` or your whole home directory, because it limits what you expose by accident.

## 8. How to verify from the Segfault side

Before testing from outside, check that your service is listening:

```bash
ss -lntp | grep "$(cat /config/self/reverse_port)"
```

What this means:

- `ss`: socket status tool
- `-l`: show listening sockets
- `-n`: do not resolve names
- `-t`: show TCP sockets
- `-p`: show the owning process when possible

If nothing is listening on that port, the reverse port exists but has nothing to forward traffic to.

## 9. How to verify from outside

From your own workstation:

```bash
curl "http://$(ssh your-segfault-alias 'cat /config/self/reverse_ip'):$(ssh your-segfault-alias 'cat /config/self/reverse_port')"
```

Beginner alternative:

1. run `cat /config/self/reverse_ip`
2. run `cat /config/self/reverse_port`
3. manually test `http://IP:PORT` in your browser

## 10. Common failure modes

### Failure 1: connection refused

Likely causes:

- nothing is listening on that port inside Segfault
- your service bound to the wrong port

Check:

```bash
ss -lntp
```

### Failure 2: browser loads the wrong content

Likely cause:

- you started the HTTP server from the wrong directory

Fix:

- `cd` into the directory you intend to share
- restart `python -m http.server`

### Failure 3: URL changed after some time

Likely cause:

- reverse port mapping rotated

Fix:

- rerun `curl sf/port`
- recheck `/config/self/reverse_ip` and `/config/self/reverse_port`

## 11. When reverse port is the wrong tool

Use something else when:

- you need HTTPS and a nicer URL
- you want a long-lived endpoint
- you own a Cloudflare zone and want stable public names

In those cases, use `cloudflared`. See [03-cloudflared.md](03-cloudflared.md).

## 12. Recommended beginner workflow

```bash
curl sf/port
mkdir -p /sec/work/share
cd /sec/work/share
tmux new -s reverse-port
PORT="$(cat /config/self/reverse_port)"
python -m http.server "${PORT}"
```

Then, from outside:

1. read `/config/self/reverse_ip`
2. read `/config/self/reverse_port`
3. open `http://IP:PORT`

## 13. References

- Segfault FAQ, reverse port section: <https://www.thc.org/segfault/faq/>
- Segfault main page: <https://www.thc.org/segfault/>
