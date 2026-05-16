# Using WireGuard with Segfault

Segfault's WireGuard feature lets you change where your Segfault server's outbound traffic exits, or connect it to a private network you control.

For a beginner, the most important idea is this:

- reverse port and `cloudflared` help **others reach a service on Segfault**
- WireGuard changes **how Segfault itself reaches the outside world**

## 1. Two WireGuard modes on Segfault

The official Segfault WireGuard page describes two modes.

### Mode A: Server-Mode

Your own machine or host becomes the Exit Node, and Segfault sends traffic through it.

Good when:

- you have your own VPS or workstation
- you want Segfault traffic to appear from your own network
- you want Segfault to reach resources on your own private LAN

### Mode B: Client-Mode

Segfault connects out to an existing WireGuard provider or server.

Good when:

- you already have a WireGuard config from your own infrastructure or VPN provider
- you mainly want a different outbound IP

## 2. Important limitations from the official docs

The official pages note:

- only one WireGuard interface can be up at a time
- if `curl sf/net/show` says the interface is up but no data moved, the remote side may not have started correctly yet

Treat WireGuard on Segfault as a "one active tunnel at a time" feature unless future docs say otherwise.

## 3. Server-Mode: easiest way to use your own exit

This is the first mode most hands-on users should learn.

### Step 1: on Segfault, prepare the exit configuration

Run:

```bash
curl http://sf/net/up
```

The official page says this creates and activates an Exit Node configuration on your Root Server.

It prints shell commands and configuration details.

### Step 2: on your Exit Node, paste the generated output

Your Exit Node can be:

- your own VPS
- a lab server you control
- your own workstation

The Segfault page says the Exit Node can even be behind NAT or firewall.

### Step 3: verify on Segfault

Run:

```bash
curl sf/net/show
```

This lets you confirm whether the tunnel is up and whether traffic is actually flowing.

## 4. Server-Mode mental model

Think of Segfault as the workbench and your Exit Node as the network "face" shown to the outside world.

Example uses on infrastructure you control:

- web browsing from Segfault using your own outbound IP
- reaching services on your own private network
- testing egress behavior from a known network location

## 5. Client-Mode: connect Segfault to an existing WireGuard endpoint

The official page gives a Proton-style example:

```bash
curl sf/wg/up -d name=ProtonFree \
              -d PrivateKey=YOUR_PRIVATE_KEY \
              -d Address=10.2.0.2/32 \
              -d PublicKey=SERVER_PUBLIC_KEY \
              -d Endpoint=149.34.244.169:51820
```

Use your real values, not the sample values shown in their example.

## 6. Client-Mode parameter explanation

### `curl sf/wg/up`

This hits Segfault's helper endpoint that configures a WireGuard client tunnel inside your current server.

### `-d name=ProtonFree`

- `-d`: send POST form data with `curl`
- `name=...`: human-readable name for this tunnel profile

Use something meaningful, for example:

- `name=home-exit`
- `name=lab-vpn`
- `name=my-vps-wg`

### `-d PrivateKey=...`

Your local WireGuard private key for the Segfault side of the tunnel.

This is sensitive. Keep it private.

### `-d Address=10.2.0.2/32`

The address assigned to the Segfault side inside the WireGuard tunnel.

Why `/32` appears:

- many provider-generated configs assign a single-host address to the client

### `-d PublicKey=...`

The remote peer's WireGuard public key.

This is the public identity of the VPN server or your own WireGuard endpoint.

### `-d Endpoint=149.34.244.169:51820`

The network address and UDP port of the remote WireGuard endpoint.

Format:

```text
IP_OR_HOSTNAME:PORT
```

## 7. How to inspect Client-Mode

After configuring it, run:

```bash
curl sf/wg/show
```

This is the official status check for Client-Mode.

## 8. How to inspect Server-Mode

For Server-Mode, the official status check is:

```bash
curl sf/net/show
```

## 9. Good beginner verification flow

Before tunnel:

```bash
curl ipinfo.io
```

After tunnel:

```bash
curl ipinfo.io
```

If the tunnel is active, the outward identity should now reflect your chosen exit path rather than the default Segfault egress.

Use only services you are authorized to query.

## 10. Server-Mode versus Client-Mode

Choose Server-Mode when:

- you want to use **your own host** as the exit
- you need access to **your own internal LAN**
- you want maximum control

Choose Client-Mode when:

- you already have a WireGuard config from a provider or your own public server
- you want the quickest route to a different outbound path

## 11. Beginner recommendation

If you control a VPS or workstation and you want a reliable personal exit, learn Server-Mode first.

Why:

- fewer fields to type manually
- less chance of key mismatch mistakes
- more intuitive if your goal is "make Segfault go out through my machine"

## 12. Common failure modes

### Failure 1: status says up, but no traffic flows

The official tricks page says this often means:

- the remote side has not started properly yet
- or the remote tool cannot reach the Segfault server

Check:

- did you actually start the remote side
- are the keys and endpoint correct
- is the expected UDP path open

### Failure 2: wrong key pair

Symptoms:

- no traffic
- handshakes never appear

Check:

- `PrivateKey` belongs to the Segfault side
- `PublicKey` belongs to the remote peer

### Failure 3: using more than one interface expectation

Remember the official limitation:

- one interface at a time

Do not assume two concurrent active WireGuard exits will both work.

## 13. A clean Server-Mode workflow

On Segfault:

```bash
tmux new -s wireguard
curl http://sf/net/up
```

Then:

1. copy the generated output
2. run it on your own Exit Node
3. return to Segfault
4. run `curl sf/net/show`
5. test outbound identity with `curl ipinfo.io`

## 14. A clean Client-Mode workflow

On Segfault:

```bash
tmux new -s wireguard
curl sf/wg/up -d name=my-vps-wg \
              -d PrivateKey=... \
              -d Address=... \
              -d PublicKey=... \
              -d Endpoint=...
curl sf/wg/show
```

Then test your outbound identity.

## 15. What not to automate too early

Do not immediately add WireGuard startup into `rc.local` on day one.

Do this first:

1. make a manual tunnel work
2. verify traffic really flows
3. verify reconnect behavior
4. only then consider automation

## 16. References

- Segfault WireGuard page: <https://www.thc.org/segfault/wireguard/>
- Segfault WireGuard tricks page: <https://www.thc.org/segfault/wireguard/tricks.html>
