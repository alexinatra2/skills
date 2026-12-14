---
name: local-dev-domains
description: Use when giving local development servers stable *.localhost names, running apps behind nsl and an existing Nginx, or debugging local-domain ports, proxy routing, WebSockets, TLS, cleanup, or NixOS integration.
---

# Local Development Domains

Give each development process a stable name while it runs:

```sh
nsl run --name vaultwarden -- vaultwarden
nsl run --name woodgrain -- cargo run
nsl run --name grafana -- npm run dev
```

Open `http://vaultwarden.localhost`, `http://woodgrain.localhost`, and
`http://grafana.localhost`. The app never needs to know its public hostname or
port.

## Use this when

- A user asks for `*.localhost`, stable dev URLs, `domain-run`, or "stop port
  hunting".
- A local app must be reachable through an existing Nginx on ports 80/443.
- A local route returns 404/502/421, loses WebSockets, redirects to the wrong
  host, or survives after the app exits.
- The host is NixOS and runtime state must stay out of the Nix store.

Do not use this for public DNS, production ingress, or public certificates.
`.localhost` is a local-only namespace (RFC 6761).

## Architecture

```
browser -> existing Nginx :80/:443
        -> nsl proxy 127.0.0.1:3355
        -> app 127.0.0.1:<allocated port>
```

- `nsl` owns process-scoped registrations. A route exists only while the owning
  process is alive.
- Nginx is the only owner of :80/:443. One wildcard `server_name .localhost`
  vhost serves every app; never one vhost per app.
- nsl state is `~/.nsl` (`routes.json`, `proxy.pid`, logs, certs). Nginx config
  is declarative. Never put routes, PIDs, logs, or CA keys in the Nix store.
- If no Nginx exists, keep nsl on loopback and add a reverse proxy later. Do not
  let nsl take over :80/:443 while another server owns them.

Read `references/research.md` before replacing nsl or changing this architecture.

## Choose the tool

**nsl** is the default: a single Rust binary, loopback proxy, per-route PID and
owner metadata, automatic or explicit app ports, Host preservation, WebSockets,
and `[proxy.display]` for URLs behind an external proxy. It is young; see
Limitations.

**portless** is the fallback if nsl becomes unmaintained or its cleanup is
insufficient: much more active, with `prune`/`doctor`/MCP, but requires Node 24
and defaults to HTTPS on :443 with `sudo`. It has no documented equivalent of
nsl's external-proxy URL display. Do not run both.

## Install nsl

On NixOS, package from source. This is the tested derivation:

```nix
{ lib, rustPlatform, fetchFromGitHub, git }:
rustPlatform.buildRustPackage {
  pname = "nsl";
  version = "0.2.1";
  src = fetchFromGitHub {
    owner = "dotns"; repo = "nsl"; tag = "v0.2.1";
    hash = "sha256-xzFTAhPiuOCvSLVC0tA5CEqiscK1LghobMbgbiUEXfg=";
  };
  cargoHash = "sha256-FgiBCsIXIQ1FukRDPpyr0s3zk/ykUHAHAzVT7oeZYmI=";
  nativeCheckInputs = [ git ];  # worktree-discovery tests invoke git

  # If the host tree already carries packages/nsl/stale-routes.patch, keep it:
  # patches = [ ./stale-routes.patch ];

  meta = {
    description = "Named .localhost URLs in front of local development servers";
    homepage = "https://github.com/dotns/nsl";
    license = lib.licenses.asl20;
    mainProgram = "nsl";
  };
}
```

Add it to `environment.systemPackages` or a user profile. Reuse an existing
local derivation; do not create a second package definition. Non-NixOS:
`npm i -g @dotns/nsl`, the release installer, or `cargo install --path .`. Avoid
`npx` for daemon workflows.

### Static configuration

Write stable settings once. Prefer `/etc/nsl/config.toml` on a single-user host,
or `~/.nsl/config.toml` per user:

```toml
[proxy]
listen = "127.0.0.1:3355"   # loopback only; never ":3355"
domains = ["localhost"]

# Clean URLs when Nginx terminates :80 in front of nsl:3355.
[proxy.display."localhost"]
https = false

[app]
port_range_start = 20000
port_range_end = 29999
ready_timeout = 30
```

NixOS can declare the static file with
`environment.etc."nsl/config.toml".text = "..."`. `NSL_LISTEN` and
`NSL_STATE_DIR` only affect the process that sees them; `nsl list`/`nsl get` in
another shell would show the wrong port. Use a config file for that reason.

## Run an app

Always pass an explicit name:

```sh
nsl run --name vaultwarden -- vaultwarden
nsl run --name woodgrain -- cargo run
nsl run --name grafana -- npm run dev
```

Name rules: one lowercase DNS label, max 63 chars:

```sh
[[ $name =~ ^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$ ]]
```

For nested names (`api.myapp`), validate every label. Reject uppercase,
underscores, spaces, `#`, `%`, leading/trailing hyphens, and nsl command words
(`run`, `start`, `route`, `get`, `list`, `status`, `trust`, `hosts`, …). Do not
derive names from untrusted input.

Optional shell ergonomics for the requested spelling; it only forwards:

```sh
domain-run() {
  local name=${1:?name required}
  shift
  [[ ${1-} == -- ]] && shift
  [[ $name =~ ^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$ ]] || {
    printf 'invalid name: %s\n' "$name" >&2
    return 2
  }
  command nsl run --name "$name" -- "$@"
}
```

### Ports

- **Automatic:** nsl picks a free port in `20000..29999`, exports `PORT` and
  `HOST=127.0.0.1`, and registers the route. Most frameworks read `PORT`.
- **Explicit:** `nsl run --name legacy --port 25001 -- ./legacy`.
- **App ignores `PORT`:** use the placeholder:
  `nsl run --name api -- ./server --listen 127.0.0.1:NSL_PORT`.
- **Proxy port:** `[proxy].listen`, not `--port`. `--port` is the app.
- Do not mix them: `nsl run --port 4000 vite --port 5173` registers 4000 while
  the app listens on 5173.

Automatic allocation is not universal. nsl injects framework flags only for
recognized CLI patterns (Vite, Astro, some `ng`/Angular invocations, React
Native, Expo, Wrangler). For anything else, read `PORT`/`HOST` in the app's own
configuration or use `NSL_PORT`. Do not claim an arbitrary app was
auto-configured without seeing it bind the assigned port.

## Nginx integration

Declarative NixOS vhost, once for all apps:

```nix
services.nginx = {
  enable = true;
  recommendedProxySettings = true;   # sets Host and X-Forwarded-* sanely

  virtualHosts."local-dev" = {
    serverName = ".localhost";       # matches localhost and *.localhost
    extraConfig = ''
      allow 127.0.0.1;
      allow ::1;
      deny all;
    '';
    locations."/" = {
      proxyPass = "http://127.0.0.1:3355";
      proxyWebsockets = true;
      extraConfig = ''
        proxy_buffering off;         # SSE and streaming responses
      '';
    };
  };
};
```

If Nginx is dedicated to local dev, also add
`listen = [ { addr = "127.0.0.1"; port = 80; } ];`. Do not add that listener
where another vhost already binds `0.0.0.0:80`; share the existing listener and
rely on `allow`/`deny`.

Imperative equivalent:

```nginx
map $http_upgrade $connection_upgrade { default upgrade; '' close; }

server {
  listen 80;
  server_name .localhost;
  allow 127.0.0.1;
  allow ::1;
  deny all;

  location / {
    proxy_pass http://127.0.0.1:3355;
    proxy_http_version 1.1;
    proxy_set_header Host $host;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection $connection_upgrade;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_buffering off;
  }
}
```

`.localhost` is an Nginx wildcard shorthand; it matched `foo.localhost`,
`a.b.localhost`, and `localhost` in 1.30.6. Test the installed version. Do not
change Nginx when adding an app; the only per-app state is the nsl route.

## Lifecycle and cleanup

- Ctrl-C, SIGINT, SIGTERM, and normal child exit remove the dynamic route. nsl
  serializes route-file writes with a lock, so concurrent registrations do not
  race; the patched build also publishes `routes.json` atomically.
- SIGKILL can leave the route and the child behind. Upstream v0.2.1 only reloads
  `routes.json` when its mtime changes, so a dead route can keep returning 502.
  The local `stale-routes.patch` reloads every 2 s, checks the recorded process
  start time (PID reuse), and writes `routes.json` with an atomic rename. Prefer
  the patched build.
- Stale dynamic routes:

  ```sh
  nsl status                 # [dead] markers, raw PIDs
  nsl reload                 # reload routes; does not stop app processes
  nsl route NAME --remove
  ```

- Static routes (`nsl route NAME PORT`, pid 0) never expire; remove them
  explicitly.
- Do not edit `routes.json` by hand or use broad `pkill -f` cleanup. Find the
  exact port, verify the process, then kill it.

A live route with the same hostname and path is rejected:

```
route conflict: "vaultwarden.localhost/" is already registered by PID 123. Use --force to override.
```

Choose another name or stop the old app. `--force` can terminate the previous
app after validating its owner metadata; it is manual recovery, never an
automatic retry.

The default proxy port is shared by all users. If two users run nsl at once, one
cannot bind 3355. Use a distinct `[proxy].listen` port per user, or run only one
proxy. Do not run a shared root-owned nsl proxy.

## HTTP behavior

- **WebSockets:** nsl upgrades them. Nginx needs HTTP/1.1, `Upgrade`, and
  `Connection` (NixOS `proxyWebsockets = true`).
- **Streaming/SSE:** set `proxy_buffering off`, or have the app send
  `X-Accel-Buffering: no`.
- **Redirects:** nsl forwards the original Host unless `--change-origin` is set.
  Keep that off unless a backend validates `Host`; it makes the app see
  `127.0.0.1:<port>` and can break absolute redirects.
- **Headers:** nsl adds `X-Forwarded-*` only when absent, so Nginx's values win.
  Pass `Host $host` (without port) and the real `X-Forwarded-Proto`.
- **Dev-server host checks:** if a tool rejects the Host with 403/421/"Blocked
  request", add the exact names to its own allowlist (`allowedDevOrigins`,
  `server.allowedHosts`, …). Do not guess an environment variable.

## TLS

Default to HTTP. Use HTTPS only for Secure cookies, Service Workers,
`crypto.subtle`, OAuth callbacks, or HTTP/2-specific behavior.

- **Nginx terminates TLS:** use a locally generated `*.localhost` certificate
  and trust its CA in the browser. ACME cannot issue `.localhost`. Keep the
  private key out of the Nix store.
- **nsl terminates TLS:** `nsl start --https` on :3355, then
  `https://name.localhost:3355`. nsl mints per-host certificates on SNI.
- **NixOS trust is manual:** `nsl trust` fails with "unsupported Linux
  distribution" because it writes `/usr/local/share/ca-certificates` and calls
  `update-ca-certificates`. Import `~/.nsl/ca.pem` into the browser, or use a
  NixOS-managed CA outside the store. Firefox and Chromium trust separately.
- Do not terminate TLS twice on loopback. If you must, enable SNI and trust or
  explicitly disable upstream verification only on loopback.

## Security

- Keep nsl on `127.0.0.1`. `:3355` is all interfaces. Do not open 3355 in the
  firewall.
- Make the app bind `127.0.0.1`, not `0.0.0.0`. nsl sets `HOST` but does not
  force the app to honor it.
- Nginx must allow only loopback clients on the `.localhost` vhost; otherwise a
  public listener that matches the Host header exposes dev apps.
- nsl forwards only to `127.0.0.1:<port>` from its route file; requests cannot
  choose an upstream. Do not add a proxy layer that forwards to a
  request-controlled host.
- Validate hostnames before `--name`; upstream accepts underscores and some
  punctuation.
- `nsl route` can expose any loopback service to every local browser process.
  Register only intended services and remove them when done.
- Keep `NSL_STATE_DIR` user-owned (`~/.nsl`), never world-writable or in the Nix
  store. The route file is trusted input to the proxy.

## Debugging

| Symptom | Check | Fix |
|---|---|---|
| nsl 404 | `nsl list`, exact name, path prefix | Register the route or fix the name |
| nsl 502 | app on the route port; `ss -ltnp` | Bind `127.0.0.1:$PORT`; fix port mismatch |
| Route stays after exit | `nsl status` shows `[dead]` | `nsl reload`; use patched nsl |
| Nginx 404/default | `curl -H 'Host: app.localhost' http://127.0.0.1:80/` | Fix `server_name`/vhost order |
| Nginx 502 | `curl -H 'Host: app.localhost' http://127.0.0.1:3355/` | Start the proxy; read `~/.nsl/proxy.log` |
| 403/421/Blocked | dev-server allowlist | Add the exact `*.localhost` name |
| WebSocket fails | Nginx Upgrade/Connection | `proxyWebsockets = true` or the map |
| Redirect to `127.0.0.1` | `--change-origin` set | Remove it; preserve Host |
| Cert warning | CA trust store | Import CA; do not run `nsl trust` on NixOS |
| First request 404 | route poll (up to 2 s) | Retry; check `nsl list` |
| Port conflict | `ss -ltnp 'sport = :3355'` | Stop the other proxy or pick another port |

```sh
nsl status
nsl list
nsl logs -n 100
nsl get app
ss -ltnp | grep -E '3355|:80|:443'
getent hosts app.localhost
curl -fsS -H 'Host: app.localhost' http://127.0.0.1:3355/
curl -fsS http://app.localhost/
```

## Verification checklist

1. `ss -ltnp` shows nsl on `127.0.0.1:3355` and Nginx on the intended
   `:80`/`:443`; no `0.0.0.0:3355`.
2. `getent hosts test.localhost` resolves to loopback.
3. `mkdir -p /tmp/site && echo ok > /tmp/site/index.html`, run
   `nsl serve --name smoke /tmp/site`, and `curl -fsS http://smoke.localhost/`
   returns `ok` through Nginx.
4. A second app (`nsl serve --name smoke2 ...`) is reachable concurrently.
5. A second registration of `smoke` fails with a route conflict.
6. Ctrl-C the `nsl serve`; after 3 s `nsl list` no longer shows `smoke`, and
   the URL returns 404.
7. SIGKILL an `nsl run`, wait 3 s, and confirm the dead route disappears
   (patched nsl) or that `nsl reload` clears it (upstream).
8. WebSocket upgrade succeeds through Nginx; SSE/streaming is not buffered.
9. A redirecting app keeps `*.localhost`, not `127.0.0.1`.
10. From another machine, `curl http://<host-ip>:3355/` fails, and a spoofed
    `Host: smoke.localhost` to Nginx is denied or returns 403, not the app.
11. Toggling nsl off and on leaves Nginx unchanged; only routes changed.

## Correct and incorrect usage

| Correct | Why |
|---|---|
| `nsl run --name vaultwarden -- vaultwarden` | Stable explicit name; nsl owns lifecycle |
| `nsl run --name api -- ./server --listen 127.0.0.1:NSL_PORT` | App gets the allocated port |
| `nsl run --name legacy --port 25001 -- ./legacy` | Explicit port when `PORT` is ignored |
| One `server_name .localhost` vhost | No per-app Nginx edits |
| `[proxy].listen = "127.0.0.1:3355"` | Loopback-only exposure |

| Incorrect | Why |
|---|---|
| `nsl run --name "$USER_INPUT" -- ...` | Hostname injection / unusable routes |
| `nsl run --name shop -- vite --port 5173` | Route port and app port disagree |
| `nsl route admin 5432` without a reason | Exposes an admin port to every local browser |
| `nsl run --name app --force ...` in a retry loop | Kills the other running app |
| `[proxy].listen = ":3355"` | LAN exposure |
| `sudo nsl start --listen :80` beside Nginx | Competing infrastructure |
| `nsl trust` on NixOS | Confirmed failure; trust must be manual |
| Per-app Nginx `location /app` blocks | Turns one wildcard vhost into config churn |

## Limitations

- nsl v0.2.1 is young (small user base, last upstream release July 2026). It is
  not in nixpkgs; package from source and pin the patch.
- Upstream has no prune command. Stale routes and orphaned children need
  `nsl reload`, `nsl route --remove`, or exact PID cleanup.
- Route propagation is up to 2 s; the first request after registration can 404.
- Explicit names are weakly validated upstream (underscores accepted).
- Automatic ports use a bind-then-release check; a race can steal the port.
  Explicit `--port` is not checked for availability.
- Readiness is a TCP connect and times out "continuing anyway"; a broken app can
  print a URL and return 502.
- IPv4 loopback only by default. An app bound only to `::1` fails readiness and
  forwarding.
- No authentication on the proxy; loopback plus Nginx `allow`/`deny` is the
  boundary.
- NixOS `nsl trust` is unsupported; HTTPS requires manual browser trust.
- One proxy per user/port. Multiple simultaneous users need distinct ports.
- `.localhost` resolution depends on the resolver; verify with `getent`. Avoid
  `nsl hosts sync` on NixOS where `/etc/hosts` is declarative.

## References

- nsl source and README: https://github.com/dotns/nsl
- nsl agent guide: https://github.com/dotns/nsl/blob/main/llms.txt
- nsl config template: https://github.com/dotns/nsl/blob/main/config.example.toml
- portless (alternative): https://github.com/vercel-labs/portless
- Nginx server names: https://nginx.org/en/docs/http/server_names.html
- Nginx WebSocket proxying: https://nginx.org/en/docs/http/websocket.html
- Nginx proxy module: https://nginx.org/en/docs/http/ngx_http_proxy_module.html
- RFC 6761, localhost: https://datatracker.ietf.org/doc/html/rfc6761#section-6.3
- NixOS Nginx options: https://search.nixos.org/options?query=services.nginx.virtualHosts
- NixOS PKI options: https://search.nixos.org/options?query=security.pki
- Vite allowed hosts: https://vite.dev/config/server-options#server-allowedhosts
- Next.js allowed dev origins: https://nextjs.org/docs/app/api-reference/config/next-config-js/allowedDevOrigins
