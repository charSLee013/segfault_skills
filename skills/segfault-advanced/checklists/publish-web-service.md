# Checklist: Publish a Local Web Service

Use this when a program is already listening on Segfault and you want to make it reachable from outside.

Choose the publishing mode first:

- temporary raw TCP exposure -> reverse port
- temporary or nicer HTTPS browser URL -> `cloudflared`

## Option A: Reverse port

1. Request a public reverse port:
   ```bash
   curl sf/port
   ```
2. Read the assigned values:
   ```bash
   cat /config/self/reverse_ip
   cat /config/self/reverse_port
   ```
3. Start your local service on the **same** port:
   ```bash
   PORT="$(cat /config/self/reverse_port)"
   python -m http.server "${PORT}"
   ```
4. Verify the service is listening:
   ```bash
   ss -lntp | grep "$(cat /config/self/reverse_port)"
   ```

## Option B: `cloudflared`

1. Start the local service on localhost, for example:
   ```bash
   mkdir -p /sec/work/share
   cd /sec/work/share
   python -m http.server --bind 127.0.0.1 8080
   ```
2. In another `tmux` window or session:
   ```bash
   cloudflared tunnel --url http://127.0.0.1:8080 --no-autoupdate
   ```
3. Copy the HTTPS URL printed by `cloudflared`.
4. Verify locally before blaming the tunnel:
   ```bash
   curl http://127.0.0.1:8080
   ss -lntp | grep 8080
   ```

## Common mistakes

- starting the reverse-port service on the wrong port
- exposing the wrong directory with `python -m http.server`
- forgetting to run the service or tunnel inside `tmux`
