# Exposing a Local Service with cloudflared on Segfault

`cloudflared` is the better choice when reverse port is too temporary or too raw.

On Segfault, the most beginner-friendly use is:

- run a local service on `127.0.0.1`
- let `cloudflared` publish it through an HTTPS URL

The Segfault FAQ explicitly documents this pattern.

## 1. When to choose cloudflared

Use `cloudflared` when you need:

- an HTTPS URL instead of raw `IP:PORT`
- something easier to open in a browser
- a quick way to share a dashboard, file browser, or static site

Use reverse port instead when:

- you only need a temporary raw TCP endpoint
- you are fine with `http://IP:PORT`

## 2. Basic model

Your service runs only inside Segfault, usually bound to localhost:

```text
127.0.0.1:8080
```

`cloudflared` then creates a public HTTPS tunnel to that local service.

## 3. The exact FAQ pattern

The FAQ shows this pattern:

```bash
cd /onion
(python -m http.server --bind 127.0.0.1 8080 &>/dev/null &)
cloudflared tunnel --url http://localhost:8080 --no-autoupdate
```

This creates a temporary public URL such as a `trycloudflare.com` address.

For beginners, I recommend a clearer version with logs visible:

```bash
cd /sec/work/share
python -m http.server --bind 127.0.0.1 8080
```

In a second `tmux` window:

```bash
cloudflared tunnel --url http://127.0.0.1:8080 --no-autoupdate
```

## 4. Parameter explanation

### `python -m http.server --bind 127.0.0.1 8080`

- `python -m http.server`: start Python's built-in HTTP server
- `--bind 127.0.0.1`: only listen on local loopback, not on all interfaces
- `8080`: local port used by your service

Why `127.0.0.1` is a good default:

- only local processes on your Segfault server can reach it directly
- public exposure is then controlled by `cloudflared`

### `cloudflared tunnel --url http://127.0.0.1:8080 --no-autoupdate`

- `cloudflared`: Cloudflare tunnel client
- `tunnel`: use tunnel mode
- `--url http://127.0.0.1:8080`: forward public traffic to this local service
- `--no-autoupdate`: disable automatic self-update behavior during this run

In plain language:

- take an incoming public HTTPS request
- send it to my local server at `127.0.0.1:8080`

## 5. Why Segfault users should run this in `tmux`

The FAQ explicitly notes that you may want to start the tunnel inside `tmux` so it stays connected after you exit SSH.

Recommended pattern:

```bash
tmux new -s cloudflared
cloudflared tunnel --url http://127.0.0.1:8080 --no-autoupdate
```

Detach with:

```text
Ctrl-b d
```

## 6. Step-by-step beginner workflow

### Step 1: prepare a share directory

```bash
mkdir -p /sec/work/share
cd /sec/work/share
```

### Step 2: put something there

```bash
printf '<h1>Hello from Segfault</h1>\n' > index.html
```

### Step 3: start the local web server

```bash
tmux new -s local-http
cd /sec/work/share
python -m http.server --bind 127.0.0.1 8080
```

Detach from that session.

### Step 4: start the public tunnel

```bash
tmux new -s cloudflared
cloudflared tunnel --url http://127.0.0.1:8080 --no-autoupdate
```

Watch the output carefully. `cloudflared` will print the public URL.

### Step 5: test from your workstation

Open the shown HTTPS URL in your browser.

## 7. Two-process architecture: why it helps

Keep the local web service and `cloudflared` in separate `tmux` sessions or windows.

Why this is better:

- easier to restart only the failing part
- easier to inspect logs
- easier to swap the local service for a different one later

## 8. Replacing the example service

Once you understand the pattern, the local service can be:

- a static file server
- a local file browser you control
- a documentation site
- a personal dashboard
- a development preview you are testing on your own

The rule stays the same:

1. run the service locally
2. note its local port
3. point `cloudflared --url` at that port

## 9. Verifying the local side before blaming the tunnel

Before debugging `cloudflared`, first verify your local app works:

```bash
curl http://127.0.0.1:8080
```

If this fails on the Segfault server itself, `cloudflared` is not the first problem.

Then verify the listening socket:

```bash
ss -lntp | grep 8080
```

## 10. Common beginner mistakes

### Mistake 1: wrong local port

Symptom:

- public URL exists, but returns errors

Cause:

- your app is not actually listening on the same port passed to `--url`

### Mistake 2: app is not running anymore

Symptom:

- tunnel stays up, but backend returns failure

Cause:

- local service died

Fix:

- reattach to the `tmux` session running the local service

### Mistake 3: expecting the URL to stay forever

If you are using the quick temporary style, the public URL is not meant to be a permanent production endpoint.

## 11. Optional advanced pattern: named tunnel you control

If you own a Cloudflare account and zone, you can go beyond the temporary quick tunnel model and use a named tunnel with your own hostname.

On Segfault, the practical difference is:

- quick tunnel: fastest, temporary, printed URL
- named tunnel: more setup, but better long-term control

Because Segfault does not provide `systemd` for your personal service management, the simplest named-tunnel runtime on Segfault is still:

```bash
tmux new -s cloudflared-named
cloudflared tunnel run --token YOUR_TUNNEL_TOKEN
```

Parameter explanation:

- `run`: run an existing named tunnel
- `--token YOUR_TUNNEL_TOKEN`: authenticate this client to Cloudflare using the tunnel token you created in your own Cloudflare account

Beginner advice:

- start with quick tunnel first
- move to named tunnels only after you understand the two-process pattern

## 12. Good operational habits

- keep the content directory under `/sec`
- keep `cloudflared` in `tmux`
- save logs in `/sec/logs`
- test the local URL first, then the public URL
- document which local port each service uses

## 13. Minimal quick-share checklist

1. `cd /sec/work/share`
2. start local app on `127.0.0.1:8080`
3. start `cloudflared tunnel --url http://127.0.0.1:8080 --no-autoupdate`
4. copy the printed HTTPS URL
5. reattach via `tmux` if you need to debug later

## 14. References

- Segfault FAQ, permanent reverse tunnel section: <https://www.thc.org/segfault/faq/>
- Cloudflare Tunnel docs: <https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/>
