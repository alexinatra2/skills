# Local development domains: research and decision record

## Scope and method

The question: give each local development process a stable `*.localhost` name
without letting the app own a public hostname or port, while keeping an existing
Nginx installation, supporting concurrent processes, and leaving no runtime
state in the Nix store.

The evaluation inspected source, not only README claims:

- `dotns/nsl` v0.2.1, commit `a1711132e398a55fefeb08f75414dba0ddf77d7b`
  (2026-07-16). Built and exercised on a NixOS host.
- `vercel-labs/portless`, current `main` (2026-11-23).
- Nginx 1.30.6: tested `.localhost` wildcard matching, Host forwarding, and the
  reverse-proxy hop through nsl.
- The existing host configuration's `packages/nsl` derivation and its
  `stale-routes.patch` were treated as the reference implementation.

## Recommendation

Use **nsl** as the process-scoped registrar and loopback proxy, and keep the
existing **Nginx** as the only owner of :80/:443.

```
browser -> Nginx :80/:443 -> nsl 127.0.0.1:3355 -> app 127.0.0.1:<allocated>
```

One declarative Nginx vhost with `server_name .localhost` serves every app.
Applications are launched with `nsl run --name <name> -- <command>`. Routes live
in `~/.nsl/routes.json` only while the owning process lives.

Why this fits the constraints:

- nsl's listener defaults to `127.0.0.1:3355`; it does not compete with Nginx.
- `[proxy].listen` and `[proxy].display` let an external reverse proxy own the
  public URL while nsl keeps routing by Host.
- A single static Rust binary is straightforward to pin and package on NixOS.
- The host already has a working derivation and a hardening patch; no custom
  proxy or process manager is needed.
- Automatic and explicit app ports exist, and unknown apps can consume
  `NSL_PORT` rather than relying on guessed environment variables.

## nsl: verified behavior

Source map:

| File | Behavior |
|---|---|
| `crates/nsl/src/run/mod.rs` | Spawns `sh -c <cmd>`, exports `PORT`, `HOST=127.0.0.1`, `NSL_URL`, `NSL=1`, registers route before readiness, removes route on exit/signals |
| `crates/nsl/src/run/framework.rs` | Random free port in range, framework flag injection, `NSL_PORT` substitution, TCP readiness |
| `crates/nsl/src/routes.rs` | `routes.json`, lock directory, hostname+path conflict check, PID owner metadata, stale PID filtering |
| `crates/nsl/src/proxy/server.rs` | HTTP/1.1 and HTTP/2, loopback bind, 2 s route poll, TLS demux |
| `crates/nsl/src/proxy/handler.rs` | Host+longest-path routing, Host preservation, X-Forwarded-* only if absent, WebSocket dispatch |
| `crates/nsl/src/certs/*` | Local CA, wildcard `*.localhost` server cert, per-host SNI certs, trust install |
| `crates/nsl/src/config/mod.rs` | Config layering `/etc/nsl`, `~/.nsl`, project `nsl.toml`, env, flags |

Verified on the test host:

- `nsl run --name vaultwarden -- ...` allocated 25303 and served
  `http://vaultwarden.localhost:13355`.
- A second concurrent run (`grafana`) coexisted on a different port.
- A duplicate name returned
  `route conflict: "vaultwarden.localhost/" is already registered by PID ...`.
- SIGTERM removed the route and stopped the child; the URL then returned the nsl
  404 page.
- SIGKILL left both a route and, in one test, the child process alive. Killing
  the child left the route in `routes.json`; the running proxy kept returning
  502 until the route file was rewritten. This is the defect the local patch
  fixes.
- Nginx `.localhost` matched `vaultwarden.localhost`, `a.b.localhost`, and
  `localhost`, but not `evil.com`. Proxying Nginx -> nsl preserved Host and the
  app saw `X-Forwarded-Host=vaultwarden.localhost`.
- Streaming chunks passed through nsl and Nginx with `proxy_buffering off`.
- `nsl route foo_bar 12345` accepted an underscore; only `..` was rejected.
  Explicit names therefore need independent validation.
- `nsl trust` on NixOS generated the CA but failed with
  `unsupported Linux distribution; cannot auto-install CA` because it expects
  `/usr/local/share/ca-certificates` and `update-ca-certificates`.
- Upstream tests build under `rustPlatform.buildRustPackage` only when `git` is
  available to the worktree-discovery tests.

### Upstream limitations

- Route cache only reloads when `routes.json` mtime changes. A dead route in the
  cache is not dropped until a write, so it can serve 502 indefinitely.
- Stale detection checks PID liveness, not process start time; a recycled PID
  could resurrect a stale route.
- `save_routes` truncates the live file; the daemon reads without the writer
  lock, so a reader can see partial JSON.
- No prune command; static routes (`pid 0`) never expire.
- Route propagation can take up to 2 s.
- Readiness is a TCP connect; on timeout it logs and continues, so a URL can be
  printed for an app that never bound.
- Port selection binds then releases; a race can take the port before the child.
- Explicit names are weakly validated.
- IPv4 loopback only by default.
- No authentication on the proxy; any local process can request any registered
  hostname.

### Local hardening patch

The host's `packages/nsl/stale-routes.patch` addresses the important lifecycle
defects:

1. Reload `routes.json` every 2 s instead of only on mtime change, so dead routes
   leave the in-memory cache.
2. Compare the recorded process start time on Linux, preventing PID reuse from
   keeping a route alive.
3. Write to a temporary file and `rename` into place, so readers never observe a
   truncated table.

Prefer a build with this patch. Without it, document the 502/stale behavior and
use `nsl reload` or `nsl route NAME --remove` during cleanup.

## Alternatives

### portless (vercel-labs)

Most mature and active option: ~13k stars, commits in November 2026, extensive
docs, `prune`, `doctor`, MCP, aliases, Docker Compose integration. It records
process groups and has better orphan cleanup than nsl.

It was not chosen as the default because:

- Node.js 24 runtime and a larger dependency surface.
- Defaults to HTTPS on :443 and may ask for `sudo`; that conflicts with an
  existing Nginx owner. `--no-tls -p 3355` works, but the default is the wrong
  shape for this host.
- No documented equivalent of nsl's `[proxy.display]` for printing clean URLs
  behind an external reverse proxy; `get`/`list` print the proxy port.
- Packaging/pinning a Node CLI is more work than a single Rust binary on NixOS.

Use it if nsl is abandoned or if its prune/doctor/MCP features become more
important than the small footprint.

### Full reverse proxies (Caddy, Traefik, Nginx Proxy Manager)

Excellent HTTP proxies, but none provides process-scoped registration for an
arbitrary command. Traefik's file provider or Docker labels require a separate
registrar; Caddy's admin API would need a custom process manager. These add a
second configuration system without solving the lifecycle problem.

### Per-app Nginx configuration

Works, but every app needs a port, a vhost, and a reload. It violates the
requirement to avoid per-app Nginx edits and creates port collisions under
concurrency.

### `/etc/hosts` + manual proxy

Deterministic and dependency-free, but manual cleanup, no port allocation, no
process ownership, and imperative edits conflict with NixOS's declarative
`networking.hosts`.

### Public wildcard DNS (`nip.io`, `sslip.io`, `lvh.me`)

Leaks internal hostnames to a third party, depends on the internet, and is not
localhost-only. Reject for local development.

### mkcert

Solves local certificate trust, not routing or process lifecycle. It can be an
optional companion for Nginx TLS, not a replacement.

### puma-dev, hotel, localias, dinghy

Platform- or stack-specific, with their own app definitions and lifecycle
models. They do not fit an arbitrary command plus an existing Nginx on NixOS.

## Nginx findings

- `server_name .localhost;` is valid Nginx wildcard shorthand and matched
  `foo.localhost`, `a.b.localhost`, and `localhost` in 1.30.6.
- Nginx's default `proxy_set_header Host $proxy_host` would send
  `127.0.0.1:3355`; nsl needs the original host, so explicitly send
  `Host $host`.
- WebSockets require HTTP/1.1 plus `Upgrade`/`Connection`; NixOS
  `proxyWebsockets = true` generates them.
- `recommendedProxySettings` sets Host and X-Forwarded-*; nsl preserves those
  values instead of overwriting them.
- A wildcard vhost on a public listener is reachable by anyone who can send
  `Host: name.localhost`; add `allow 127.0.0.1; allow ::1; deny all;` or bind
  Nginx to loopback when it is dedicated to dev.
- NixOS's default `virtualHosts.localhost` still owns exact `localhost`; the
  `.localhost` vhost handles subdomains. That is acceptable.

## TLS findings

- `.localhost` cannot use public ACME. A local CA is required.
- nsl's HTTPS path mints a `localhost`/`*.localhost` cert and per-host certs on
  SNI, and `nsl trust` installs the CA on mainstream distros.
- On NixOS, `nsl trust` fails. Browser trust must be manual, or a NixOS-managed
  local CA must be provided outside the Nix store.
- If Nginx terminates TLS, it needs a `*.localhost` certificate. Keep the key
  out of the Nix store and import the CA into each browser.
- Terminating TLS twice on loopback adds no security. Pick one terminator.

## Assumptions and unresolved issues

- Upstream nsl is assumed at v0.2.1 with the local hardening patch. Re-check the
  patch when bumping.
- `.localhost` resolution is assumed via glibc/systemd; verify with
  `getent hosts`. NixOS `/etc/hosts` is declarative, so avoid `nsl hosts sync`.
- One user runs the proxy per port. Multi-user hosts need distinct ports or a
  deliberate shared-proxy design.
- Nginx is already installed and is the intended :80/:443 owner. If not, add one
  later rather than letting nsl take privileged ports.
- No macOS or Windows guidance; this is Linux/NixOS focused.
- No claim that arbitrary apps honor `PORT`. Unknown apps need `NSL_PORT`, an
  explicit `--port`, or their own configuration.
- nsl is not in nixpkgs at the pinned revision; the derivation is maintained
  locally from source.
- The exact behavior of future nsl releases may differ; re-read the source
  before changing the architecture.
