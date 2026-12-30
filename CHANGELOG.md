# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.5.0] - 2026-12-30

Workers need no rebuild. A default worker needs a gateway from this release.

### Added
- Gateway: a domain can have a default worker, which serves every path that no other worker on the domain claims, `/` included. It receives the full path. `/<worker>/...` URLs keep working and go first; on a proxied domain the default worker comes before the origin. Domains without a default worker behave as before.
- CLI: `workrs-edge deploy` prints the warnings the control plane returns, such as a route that has no effect.

## [0.4.2] - 2026-12-30

### Fixed
- `workrs-edge tail` no longer disconnects after about two minutes. Only the CLI changes; gateways and workers need nothing.

## [0.4.1] - 2026-12-30

The SDK has a new name. Nothing changes on the edges: deployed workers keep running, and a worker built with either name runs on the same gateways.

### Changed
- SDK: `worker-sdk` is now `workrs-sdk`, and its macro crate `worker-macro` is now `workrs-macro`. The API is the same. `worker-sdk` was only published as 0.4.0 and gets no new versions, so move existing projects to the new name:
  1. In `Cargo.toml`, replace the `worker-sdk = ...` line with `workrs-sdk = "0.4.1"`.
  2. In your Rust files, replace `worker_sdk` with `workrs_sdk`, so `use worker_sdk::prelude::*;` becomes `use workrs_sdk::prelude::*;`.
- CLI: `workrs-edge init` writes `workrs-sdk = "<cli version>"` and `use workrs_sdk::prelude::*;` into new projects.

## [0.4.0] - 2026-12-29

Workers need no rebuild. Location data, complete KV listings and console output in `tail` need a gateway from this release.

Operators: this release moves to Wasmtime 52, so a gateway compiles every worker module again on its first start and deletes the compiled modules of the previous version. Going back to an older gateway compiles them again too. Update one edge at a time and run `warm_workers` after the restart, so the modules are ready before the next edge follows.

### Added
- SDK: `worker-sdk` and `worker-macro` are published on crates.io under the MIT license. `workrs-edge init` writes `worker-sdk = "<cli version>"` into new projects.
- Geo: `req.geo()` returns the visitor's country, region and city, each when known. It was always empty before. The `X-Edge-Country`, `X-Edge-Region` and `X-Edge-City` headers stay.
- CLI: `workrs-edge dev --country NL` simulates a location, optionally with `--region` and `--city`.
- KV: listing keys works past the first page. The gateway returns the keys in order with a `cursor` and `complete`, up to 1000 per page (default 100), so `list_all` in the SDK returns every key.
- CLI: KV `ttl` and `expire` work in `workrs-edge dev`.
- `workrs-edge tail` shows what a worker logs with `console_debug!`, `console_info!`, `console_warn!` and `console_error!`, for requests and scheduled runs, marked `[console]` or `[scheduled]`. One run sends at most 100 lines and 64 KB, a message is cut at 4 KB, and there is a rate limit per worker and per team; a notice says how many lines were left out. The gateway sends control characters in escaped form (`\u{1b}`), so text from a visitor cannot control your terminal, also with an older CLI; line breaks and tabs stay.
- CLI: `workrs-edge deploy --no-wait` returns without waiting for the edges.
- CLI: `delete`, `env`, `secret` and `tail` take `--domain`, with the domain in `edge.toml` as the default.
- CLI: `workrs-edge login` names the login after your computer, so you can recognise it in your list of CLI tokens. It sends the host name without its domain; choose another name with `--device-name <NAME>` or send none with `--no-device-name`.

### Changed
- CLI: `workrs-edge init` works without a login. The worker is registered on its first `deploy`. `--offline` uses no network at all.
- CLI: `workrs-edge deploy` exits with an error when the edges have not confirmed the deploy within `--timeout` (60 seconds by default). The deploy itself may still finish. Scripts that should not wait can use `--no-wait`.
- CLI: a worker name that exists on several domains is an error that asks for `--domain`; the CLI no longer picks one.
- CLI: the access token is only sent over https, except to local addresses (`localhost`, `127.0.0.1`, `::1` and `*.test`), and never to another host after a redirect.
- CLI: `workrs-edge logout` also revokes the saved token at the control plane, and says so when that fails. A token in `WORKRS_API_KEY` is never revoked.
- CLI: when the control plane refuses a token, every command shows the reason and how to sign in again.
- CLI: `tail` prints control characters in log lines in escaped form.
- SDK: the minimum Rust version is 1.85, now declared in both crates. That was already the documented minimum, but since 0.1.9 the SDK needed 1.95.
- Gateway: a certificate whose private key does not belong to it is skipped and logged when it arrives from the control plane; a wildcard or default certificate then answers for that domain, when there is one. For the edge's own `[tls]` files the gateway logs an error and starts.
- Gateway: `cache.get` reports a miss when the cache is down or slow; it returned an error. Cache, queue and webhook writes still return an error, and a write that timed out may have been executed.
- Gateway: request bodies larger than 64 KB share 256 MB of memory (`worker.request_body_budget_bytes`) until their worker has them, of which one worker gets at most half. Room is taken as bytes arrive. Without room a request gets a 503 with `Retry-After: 1`: before its body is read when its announced size does not fit, or halfway when the room runs out. The largest body stays 10 MB.
- Gateway: an upload has to arrive at 32 KB per second or faster (`worker.min_upload_bytes_per_sec`; basic 3G reaches about 48). One that falls more than 20 seconds behind gets a 408, so 10 MB can take up to about 5.5 minutes.
- Gateway: KV and cache writes in progress share 64 MB of values (`kv.write_budget_bytes`), of which one team gets at most a quarter. A write waits up to 5 seconds for room and then returns an error.
- Built with Rust 1.101.0 (was 1.100.1) and Wasmtime 52.0.1 (was 51.0.2). The Linux binaries are built on the same Debian versions as before.
- All other dependencies are at their latest compatible versions, with `jsonschema` 0.68, `maxminddb` 0.35 and `x509-parser` 0.18. `rustls-pemfile`, which is no longer maintained, is replaced by `rustls-pki-types`.

### Fixed
- KV: `%` and `_` in a list prefix match only themselves. They worked as wildcards.
- Gateway: a Valkey or MariaDB that hangs no longer blocks workers without a limit. Connecting, waiting for a pooled connection and waiting for an answer are limited by `valkey.connect_timeout_ms`, `valkey.wait_timeout_ms` and `valkey.response_timeout_ms` (1 s each), and by `kv.acquire_timeout_ms` and `kv.query_timeout_ms` (5 s each). KV, cache, queue, webhook and fetch host calls also end at the worker's own time limit. A connection with an unanswered command is closed instead of reused.
- KV: after a write, delete or TTL change that ran into a time limit, reads no longer return the old value from the cache once the database has executed it. A slow read cannot put an old value back in the cache either.
- Gateway: an edge only reports "degraded" because of errors when more than 5% of at least 20 requests in the last 5 minutes failed through the edge itself. `error_rate_5m`, and `error_rate` in the heartbeat, counted every 5xx since the start, so one site with a dead origin could keep a quiet edge degraded for hours. Errors of a customer's worker or origin no longer count there; the counts per status code still include them. `requests_per_second` covers the last minute and no longer depends on who read it before.
- CLI: `workrs-edge dev` answers a worker that loops or sleeps for more than 30 seconds with a 504, as the gateway does, and keeps running when a worker prints, panics or returns an invalid header or status.
- Docs: the installation instructions list the methods that exist: Homebrew and the release tarballs.

## [0.3.2] - 2026-12-29

A gateway release: workers need no rebuild. Operators: check `worker.pool_instances` before rolling out, see Changed.

### Fixed
- Gateway: a worker that exceeds its time limit now gets a 504. It was answered with a 500. The limit (`worker.timeout_ms`, `worker.scheduled_timeout_ms`) covers the whole run, including start-up, time spent sleeping and outbound `fetch` calls, which now end at the worker's own deadline.
- Gateway: a worker response with an invalid status, or an informational one (1xx), is sent as a 500 instead of a 200.
- Gateway: a response header with an invalid name or value is skipped and logged without its value; the rest of the response is sent. UTF-8 header values are passed on. `Transfer-Encoding` and `Content-Length` are set by the gateway, except `Content-Length` on a `HEAD` response.
- Gateway: standard output, standard error and `std::thread::sleep` in a worker are handled asynchronously.
- Gateway: a 503 with `Retry-After` when no instance is free, instead of a 500.

### Changed
- Gateway: one worker uses at most half of the gateway's instances at a time (at least one), fetch and scheduled runs together. A request that finds no instance free waits up to 500 ms and then gets a 503 with `Retry-After: 1`; when many requests are waiting already, it gets that answer at once. A scheduled run waits up to 10 s and is then skipped and logged.
- Gateway: workers that run at the same time share processor time more evenly, so a long computation has less effect on other requests and may itself take a little longer.
- Gateway: at most 1024 headers on a worker response, an outbound `fetch` and a probe. Extra response headers are dropped; a `fetch` or probe with more fails.
- Gateway: `worker.pool_instances` now sets the number of concurrent runs at any size; values above 1000 had no effect. Because one worker gets half, a value of 4 allows 2 concurrent runs per worker and 24 allows 12. Size it together with `worker.max_memory_bytes`, since every running instance can use up to that much memory. Compiled modules stay valid, so edges do not recompile after the update.
- Gateway: `worker.epoch_interval_ms` must be at least 1; a config with 0 is refused with a clear message.

## [0.3.1] - 2026-12-20

### Fixed
- **Webhooks: `env.webhook()` never worked before this release.** The gateway parsed the control plane's numeric `team.id` as a UUID, so every `env.webhook()` call failed with "Invalid team ID" since v0.1.9. The control plane now sends `teams[].uuid` (the team ULID in UUID form) and the gateway prefers it; scheduled handlers no longer swallow the error. Deploy the control plane first, then roll the gateways onto 0.3.1.
- CLI: `deploy` finds the module `build` wrote. `build` names it after the cargo artifact (`fulmo_uptime.wasm`), `deploy` looked for the worker name with dashes. Both commands share one helper and `deploy` accepts either form (also the `Cargo.toml` package name).
- CLI: `login` defaults to `https://workrs.eu` instead of the local dev host; override with `--api-url` or `WORKRS_API_URL`, which the other commands already honour.
- CLI: `workrs-edge use` keeps comments and formatting in `edge.toml` (it now edits with `toml_edit`).
- Gateway: console output of scheduled runs is logged at its real level (`info` was downgraded to debug) with `invocation="scheduled"`, so it shows up in logs and `tail`.

### Added
- CLI: `workrs-edge secret put` reads the value from piped stdin when stdin is not a terminal (`printf %s "$V" | workrs-edge secret put NAME`) and from `--value-file <path>`; one trailing newline is trimmed and the value is never echoed.
- CLI: `workrs-edge login --no-browser` prints the verification URL and code without opening a browser (also implied by `BROWSER=true|none`, no TTY or `CI`).
- Gateway: build-time `GATEWAY_VERSION` env var for version stamping, with `git describe` for dev builds when `.git` is present and the workspace version last. See `docs/gateway.md`.

### Changed
- Docs: `docs/cli.md` login section describes the device-code flow, `--api-key` and `--no-browser`; new `secret` and `use` sections.

## [0.3.0] - 2026-12-20

Rollout compatibility: `"__KEEP__"` in pushed configs, `update_binary` downloads with `?version=`, and the rollback manifest (`edge-gateway.rollback.json`) all start at 0.3.0. A gateway before 0.3.0 that receives these commands treats `"__KEEP__"` as a literal value, ignores `version` and writes no manifest, so roll edges onto 0.3.0 before relying on them. A 0.3.0 `rollback` of backups made by an older gateway (no manifest) restores every `.old` file present, as before.

### Added
- SDK and gateway: uptime probes, `worker_sdk::probe::{probe_batch, probe_batch_with_deadline}` through the host call `__host_probe_batch`: timed HTTP(S) checks with DNS, connect, TLS and TTFB timings, certificate details, the redirect chain and status and body expectations, every hop checked against the SSRF policy. Probes run only in scheduled (`#[event(scheduled)]`) invocations. The call is linked for every module, so one crate can export both handlers, but from a fetch handler it returns -6 and the SDK fails each probe with "probes are only available in scheduled (cron) handlers". `workrs-edge dev` behaves the same: only its scheduled trigger may probe.
- Gateway: `worker.max_concurrent_probes` (default 64) caps the probes in flight across the whole gateway, shared by every worker, on top of the 16 per batch. A probe waits for a slot; one that gets none before its batch deadline fails with `timeout` and "no probe slot free". The per-probe timeout starts once the slot is held, and the batch and invocation deadlines are unchanged.
- SDK: `env.edge()` returns `EdgeInfo { id, region }`, the edge running the invocation, through a new host call `__host_edge_info`. `workrs-edge dev` reports `dev`/`local`. A worker that calls it needs a gateway and `workrs-edge` from this release.
- Gateway: optional `control_plane.region` (overridable with `EDGE_REGION`), a short location code such as `ams`; `unknown` when unset.
- Gateway: `worker.scheduled_timeout_ms` (default 55 000) limits scheduled runs separately from `worker.timeout_ms`, which still applies to fetch requests. Every invocation carries a wall-clock deadline, and a probe batch ends 1 s before it, so a blocked `__host_probe_batch` call is bounded by its probe deadline instead of losing its results to the epoch interrupt.
- CLI: `[schedule] cron, timezone` in `edge.toml`. `workrs-edge deploy` validates it, then creates or replaces the worker's schedule through the control plane's schedule API (domain API key in `WORKRS_DOMAIN_API_KEY`). A manifest without `[schedule]` leaves an existing schedule alone.
- `examples/11-uptime-probe`: a minimal scheduled probe that reports per edge through a signed webhook.
- Gateway: control-plane commands for orchestrated edge rollouts. `rollback` restores what the last `update_binary` or `update_config` backed up, as recorded in the rollback manifest `<binary>.rollback.json` (`{"binary":bool,"config":bool,"config_path":"/etc/workrs/gateway.toml","version":"<.old version>"|null}`, written atomically before the swap, deleted after a successful rollback), and reports `{"restored_binary","restored_config","version"}`. `update_config` merges into an existing manifest: a listed binary backup and its version stay listed, and an already listed `gateway.toml.old` is kept as the last known good config, so `update_binary` -> `restart` -> `update_config` -> `rollback` restores both. A legacy `edge-gateway.old` without a manifest (from a pre-0.3.0 `update_binary`) is adopted the same way. Only a successful rollback or a new `update_binary` starts a fresh manifest; a rollback after a binary-only update leaves a stale `gateway.toml.old` alone. `warm_workers` forces a config pull, then downloads, compiles and link-checks every assigned module and reports `{"config_version","total","compiled","already_cached","failed":[{"hash","error"}]}`. Both accept a `null`, `{}` or missing payload.
- Gateway: `/health/detailed` reports `region`, `config_version` and `module_cache: {entries, compat_hash}` at the top level next to `version`, in the timeout response too.
- Gateway: `worker.max_fetch_response_bytes` (default 16 MiB) caps the response body a worker's `fetch` reads. A larger body, by `Content-Length` or while streaming, fails the fetch instead of being buffered whole.
### Fixed
- Gateway: scheduled workers built with the SDK never ran their handler. The gateway sent `scheduled_time` as an RFC 3339 string without `triggered_time` or the worker's bindings, so the SDK rejected the event, and it read the SDK's `{success, error}` answer as a fetch response, so every run was logged as failed. The event now carries Unix ms timestamps and the KV and queue bindings, and the answer is read in the SDK's shape.
- SDK/Gateway: `CacheBinding::get`/`get_bytes`/`get_json` could write a value over 64 KB past the SDK's fixed buffer, because `__host_cache_get` takes no capacity. The SDK now imports `__host_cache_get_v2(key, key_len, out, out_cap)`, which returns the full length and writes only when the value fits, and reads values of any size up to 25 MB. The gateway keeps the old import for workers built with an older SDK and returns -10 for a value over 64 KB instead of overflowing. A worker built with this SDK that uses the cache needs a gateway and `workrs-edge` from this release; an older gateway refuses to start it.
- SDK: `KvNamespace::get` no longer allocates and zeroes 25 MB on every call. It reads into a 16 KB buffer and retries once with the size the host reports; `__host_kv_get` now returns the full length when the value does not fit (it returned -10). Compatible both ways: older SDKs pass a 25 MB buffer, and with an older gateway the SDK falls back to one 25 MB read on -10.
- SDK/Gateway: `KvNamespace::list` and `fetch` could write past the worker's buffer (1 MB for list, 16 KB for fetch), because `__host_kv_list` and `__host_fetch` take no capacity. The SDK now imports `__host_kv_list_v2(ns, ns_len, opts, opts_len, out, out_cap)` and `__host_fetch_v2(req, req_len, out, out_cap)`, which return the full length and write only when it fits. A list is simply read again with a buffer of that size. A fetch is not sent twice: the host keeps a response that did not fit and the SDK copies it out with the new `__host_fetch_take(out, out_cap)` (-4 when nothing is kept). Lists up to 25 MB and fetch responses up to 65 MiB of JSON are read whole. That ceiling is the worst case for a body at the gateway's 16 MiB `max_fetch_response_bytes`: the body travels as a JSON number array, at most 4 bytes per body byte (`255,`), so 64 MiB + 1, plus 1 MiB for the status, the headers (hyper reads at most ~400 KiB of response head) and the envelope. The gateway and `workrs-edge dev` keep the old imports for workers built with an older SDK and return -10 instead of overflowing. A worker built with this SDK that lists keys or fetches needs a gateway and `workrs-edge` from this release; an older gateway refuses to start it.
- Gateway and CLI: `__host_env_get` with a negative capacity returns -10 instead of writing the whole value.
- CLI: `fetch` under `workrs-edge dev` failed for every SDK request: the dev runtime expected headers as a map and the body as a string, while the SDK sends pairs and bytes (as the gateway does). It now reads and answers in the gateway's shape and caps the timeout at 60 s like the gateway.
- SDK: a crate can have both `#[event(fetch)]` and `#[event(scheduled)]`. `__alloc`/`__dealloc` are exported by `worker-sdk` (default feature `alloc-exports`) instead of by each expansion, and each expansion's helpers live inside its export. The generated `__worker_fetch`/`__worker_scheduled` are `unsafe extern "C" fn` with a `# Safety` section, so clippy's `not_unsafe_ptr_arg_deref` no longer fires in worker crates.

### Changed
- Gateway: `update_config` treats any string value `"__KEEP__"` as "keep the current value" (API key, KV `database_url`, a credentialed valkey `url`), parses and validates the resolved config before writing (an invalid config, or a `__KEEP__` without a current value, writes nothing), backs up `gateway.toml.old` and writes atomically with the file's permissions kept.
- Gateway: `update_binary` downloads `/api/edge/binary?version=<version>` when the payload names one (bare URL otherwise), validates its optional config before touching anything, and aborts when the binary backup fails (it was a warning). It backs up the config too and records the old binary's version for `rollback`.
- Gateway: `update_binary` requires `checksum` (SHA-256 hex). A missing or empty checksum fails the command before anything is downloaded or written; it used to install the binary unverified.
- Gateway: the gateway records the SHA-256 of its own binary at startup. When `update_binary` finds a different binary on disk (an earlier update was installed but the gateway was not restarted into it, for example a resent command), it keeps the existing `edge-gateway.old`, its `.version` marker and a config backup that update made, because they still hold the last build that actually ran. The marker always carries the version of the running binary.
- CLI: `workrs-edge init` outside the edge-rust repository depends on the SDK from the public repository `https://gitlab.com/three_oh_eight/workrs/edge-rust` (it named `gitlab.com/workrs-eu/edge-rust`, which does not exist), at tag `v<cli version>`, or `branch = "main"` for a `-dev` build. The install script, README and Homebrew README point there too.
- Gateway: the config-changing commands (`update_config`, `update_binary`, `rotate_key`, `rollback`) write to the file passed with `--config` instead of a hard-coded `/etc/workrs/gateway.toml`.
- Rust toolchain moved from 1.99.1 to 1.100.1: `rust-toolchain.toml`, the CI lint and build jobs (`rust:1.100-slim`, `rust:1.100`) and the gateway image (`rust:1.100-bookworm`).
- Full lockfile refresh (`cargo update`), then every direct dependency raised to its newest release, majors included.
- Bumped `wasmtime` and `wasmtime-wasi` from the 36.x LTS line to 51.0.2. `wasmtime_wasi::preview1` is now `wasmtime_wasi::p1`; `Config::async_support` is gone (async is chosen per call, the gateway and `workrs-edge dev` already use `instantiate_async`/`call_async`); `wasmtime::Error` is no longer an `anyhow::Error`, so call sites convert before adding context. The pooling allocator config is unchanged. 51.0.2 includes every advisory fix the 36.x pin tracked.
- Bumped `hmac` 0.12 to 0.13, `sha2` 0.10 to 0.11 and `sha3` 0.10 to 0.12 (RustCrypto `digest` 0.11). Digest output no longer formats with `{:x}` (checksums use `hex::encode`), `new_from_slice` needs `KeyInit` in scope, and the SDK's HMAC-SHA3 functions use `SimpleHmac`, which yields the same MACs.
- Bumped `sysinfo` 0.39 to 0.40: `System::new`, `System::load_average` and `Disks::new_with_refreshed_list` return a `Result`; the health endpoint reports zeros when they fail.
- Bumped `axum-server` 0.7 to 0.9, `tower-http` 0.6 to 0.7, `toml` 0.8 to 1, `sqlx` 0.8 to 0.9, `syn` 2 to 3, `parking_lot` 0.12 to 0.13, `cron` 0.15 to 0.17, `base64` 0.22 to 0.23, `maxminddb` 0.32 to 0.34, `jsonschema` 0.56 to 0.66 and `notify` 8 to 9, with no call-site changes.
- Gateway: the TLS listener names the aws-lc-rs crypto provider explicitly (`ServerConfig::builder` is deprecated in rustls 0.23.49), as the origin proxy client already did.
- SDK: dropped the unused `chrono` and `regex` dependencies, and the wasm32 `fetch` function has its doc comment back (it was attached to an internal struct).

### Security
- Gateway and CLI: the SSRF check for worker `fetch`, webhooks, probes and `workrs-edge dev` also blocks `192.0.0.0/24` (IETF protocol assignments), `198.18.0.0/15` (benchmarking), `240.0.0.0/4` (reserved, including broadcast), `64:ff9b:1::/48` (local-use NAT64) and `2001::/32` (Teredo). Probes additionally block CGNAT, multicast and IPv6 forms embedding a blocked IPv4 address.
- Gateway: every config key added in this release (`control_plane.region`, `worker.scheduled_timeout_ms`, `worker.max_fetch_response_bytes`, `worker.max_concurrent_probes`) is optional with a default, and unknown keys are ignored, so a pushed config validates on gateways older and newer than the control plane's template.
- Gateway: the `X-Webhook-Secret` header never leaves the gateway, on any outbound webhook path, in any letter case. The queue consumer forwarded a delivery config's custom headers unchanged, so a legacy `X-Webhook-Secret` there reached the receiver in plain text, and the `env.webhook()` dispatcher stripped only the exact spelling `X-Webhook-Secret`. Both paths now share one signer (`webhooks::signing`): the secret is removed and the body signed as `X-Webhook-Signature: sha256=HMAC-SHA256(secret, "{timestamp}.{body}")` with `X-Webhook-Timestamp`. The queue consumer signs with `signing_secret`, else with the legacy header. When the gateway signs, custom `X-Webhook-Signature`/`X-Webhook-Timestamp` headers are dropped. The dispatcher's default `Content-Type` check is case-insensitive too.
- Gateway: an `env.webhook()` row in `outbound_webhooks` no longer keeps the secret once it is delivered or has finally failed; it is still stored while retries are pending, because each attempt is signed with a fresh timestamp.

## [0.2.2] - 2026-11-08

### Fixed
- Secrets set with `workrs-edge secret put` now reach the worker. `Env::secret` read only plain variables, the gateway dropped worker secrets from the control plane config, and team secrets were stored but never exposed, so a worker relying on a secret got "not found" at both scopes. `Env::secret` now resolves the worker's own secret first, then the team secret, then (for workers that kept sensitive values in plain variables) an environment variable of that name.
- SDK: `Env::secret` uses a new host call, `__host_secret_get`, and `Env::var` no longer returns secrets in `workrs-edge dev` either, matching the gateway. A worker built with this SDK needs gateway and `workrs-edge` 0.2.2 or later: an older gateway lacks the host call and refuses to start the worker. Rebuild workers that read secrets after the gateways are upgraded.
- CLI: `workrs-edge dev` serves `edge.toml` secrets through `Env::var` again for workers built with an older SDK (no `__host_secret_get` import), as 0.2.1 did; a worker built with this SDK still cannot read them through `var`. The dev secret call also refuses names over 4 KB, like the gateway.
- Gateway: `X-Edge-Region` was never set with DB-IP City Lite, the documented database, because that edition has subdivision names but no ISO codes. US states and DC now map from the name to their USPS code. An ISO code still wins when a database has one, and other countries are unchanged.

### Security
- Gateway: client-supplied `X-Edge-*`, `X-Geo-*` and `CF-IPCountry` headers no longer reach a worker, from any peer. Previously a forged `X-Edge-Country` was passed through untouched and sat ahead of the gateway's own value, so `Headers::get` in the worker SDK returned the forged one even when the geo lookup succeeded. A worker choosing behaviour by location could be steered by the visitor.
- Gateway: WAF `country` rules now use the geo lookup of the client IP on proxied hosts. They read the raw `X-Edge-Country` request header there, so the visitor chose their own country and, without the header, no country rule ever fired. The worker path gets the same resolved value. With the country unknown, no country rule matches.
- Gateway: `[security.trusted_proxies] enabled = false` now means no peer is trusted. It used to mean the opposite: the leftmost `X-Forwarded-For` value from any peer became the client address, and with it the geo lookup and the WAF's client IP. No shipped configuration sets this. If you did, and you have a proxy in front of the gateway, set `enabled = true` and list it under `addresses`.
- Gateway: the `X-Forwarded-For` chain from a trusted proxy now spans every header line. Only the first line was read, so a proxy appending its hop as a separate line left the client's forged line as the whole chain.
- Gateway: client-supplied `X-Edge-*`, `X-Geo-*` and `CF-IPCountry` headers no longer reach a proxied origin, from trusted or untrusted peers. Before, `CF-IPCountry` and `X-Geo-*` were always forwarded and `X-Edge-*` was dropped only for untrusted peers, so an origin trusting them could be steered by the visitor when the geo lookup missed or was disabled.
- Gateway: the `X-Forwarded-For` chain sent to a proxied origin now joins every header line from a trusted proxy, in order. Only the first line was used, so later hops were dropped.
- Gateway and CLI: `Debug` output of teams, workers, config responses and the `workrs-edge dev` config no longer contains secret values, only a count or the names.

## [0.2.1] - 2026-09-14

The `v0.2.0` tag pipeline failed on the CI `lint:audit` gate and published nothing: there is
no GitHub release and no Homebrew formula for 0.2.0. This tag is the first published build of
the 0.2.0 feature set (origin proxy, WAF engine, split listeners), with the audit fix, the
Rust 1.98 toolchain and the dependency refresh below on top.

### Changed
- Rust toolchain moved from 1.95.0 to 1.98.1. `rust-toolchain.toml` pins the exact version, the CI lint and build jobs use `rust:1.98-slim` and `rust:1.98`, and the gateway images build on `rust:1.98-bookworm` (`gateway/Dockerfile` was still on the stale 1.85, the workrs-network gateway builder floated on `rust:1-bookworm` and is now pinned).
- Full lockfile refresh: one `cargo update` moved every dependency to its newest semver-compatible release. This is what clears the eight advisories below; every later dependency change in this release was scoped with `cargo update -p <crate>`.
- Bumped `dirs` from 6 to 7 (CLI login config path).
- Bumped `tokio-tungstenite` from 0.29 to 0.30. No API change at the call sites (config subscriber, `tail`).
- Bumped `prometheus` from 0.13 to 0.14, which moves `protobuf` from 2.x to 3.7.2 and retires the RUSTSEC-2024-0437 ignore. The metric accessor renames (`get_name` to `name` and friends) are applied in `gateway/src/metrics.rs` and `gateway/src/health.rs`.
- Bumped `jsonschema` from 0.46 to 0.56 for the WAF API Shield validator; the code already used the `validator_for`/`Validator`/`iter_errors` API.
- Bumped `maxminddb` from 0.24 to 0.32 and migrated the geo lookup: `lookup()` now returns a result that is decoded with `decode::<geoip2::City>()`, nested structs became non-optional `Default` values, `subdivisions` is a `Vec` and `names` is a struct. Behaviour is unchanged for a missing database and an unknown IP (both yield no geo data).
- Bumped `reqwest` from 0.12 to 0.13: TLS verification now goes through `rustls-platform-verifier` (OS store on Linux, keychain on macOS), crypto provider `ring` to `aws-lc-rs`. Features are pinned explicitly (`json`, `form`, `rustls`) because 0.13 drops `rustls-tls-native-roots` and makes `form` opt-in.
- Bumped `redis` from 0.27 to 1.7 and `deadpool-redis` from 0.18 to 0.23. redis 1.x introduces default async timeouts (500 ms response, 1 s connect); both are explicitly disabled so KV, cache, webhook and dev-runtime behaviour matches 0.27. `ErrorKind::IoError` became `ErrorKind::Io`, and the `connection-manager` feature was dropped as unused.
- Removed the `wit-bindgen` dependency from the workspace and the worker SDK. It was declared for wasm32 targets but imported nowhere: workers are core WASM modules and the CLI template pins no wit-bindgen.
- Pruned `.cargo/audit.toml` to a single ignore, RUSTSEC-2023-0071 (`rsa`, Marvin timing attack, no fixed release exists). The `bytes`, `rand`, `quinn-proto`, `protobuf` and `maxminddb` ignores are gone because the refresh and the bumps patched them.
- Documented minimum Rust for user workers raised from 1.83 to 1.85 in `docs/getting-started.md`, matching the worker SDK's transitive MSRV. The workspace still declares no `rust-version`, so nothing is forced on worker crates.

### Security
All eight advisories below had accumulated on `main` and none originated in the 0.2.0 feature
work. `cargo audit` is back to 0 vulnerabilities; only maintenance warnings remain (`fxhash`,
`rustls-pemfile`).

- Bumped `wasmtime-wasi` from 36.0.10 to 36.0.15 to patch **RUSTSEC-2026-0182**: leak in the WASIp1 `fd_renumber` implementation (fixed upstream in 36.0.11).
- Bumped `wasmtime-wasi` from 36.0.10 to 36.0.15 to patch **RUSTSEC-2026-0188**: WASI hard links and renames bypassed `FilePerms` for the destination path (fixed upstream in 36.0.12).
- Bumped `wasmtime` from 36.0.10 to 36.0.15 to patch **RUSTSEC-2026-0222**: stores could mix up type indices between engines (fixed upstream in 36.0.13).
- Bumped `wasmtime` from 36.0.10 to 36.0.15 to patch **RUSTSEC-2026-0269**: filesystem sandbox escape when paths or symlinks contain trailing slashes (fixed upstream in 36.0.14).
- Bumped `h2` from 0.4.14 to 0.4.19 to patch **RUSTSEC-2026-0258**: unbounded empty DATA frames (fixed upstream in 0.4.16).
- Bumped `quinn-proto` from 0.11.14 to 0.11.18 to patch **RUSTSEC-2026-0185**: remote memory exhaustion from unbounded out-of-order stream reassembly (fixed upstream in 0.11.15).
- Bumped `crossbeam-epoch` from 0.9.18 to 0.9.21 to patch **RUSTSEC-2026-0204**: invalid pointer dereference in the `fmt::Pointer` impl for `Atomic` and `Shared` when the underlying pointer is invalid (fixed upstream in 0.9.20).
- Bumped `webbrowser` from 1.2.1 to 1.2.4 to patch **RUSTSEC-2026-0257**: Unix `BROWSER` handling allowed browser argument injection (fixed upstream in 1.2.2).

## [0.2.0] - 2026-09-14

### Added
- **Origin proxy for proxied DNS records.** A domain the control plane sends a `proxy` block for is now reverse-proxied to the customer's origin instead of 404ing when no worker slug matches: the edge terminates TLS for the hostname, runs the WAF, and streams the request and response bodies both ways. An explicit worker slug still wins; everything else reaches the origin with the full path. Includes forwarded headers (`X-Forwarded-For`/`-Proto`/`-Host`, `X-Real-IP`, `Via`, `Workrs-Ray`), hop-by-hop stripping, WebSocket passthrough, a Valkey-backed response cache honouring `Cache-Control`/`ETag` with generation-based purging (`purge_cache` edge command), 502/504 mapping with a `Workrs-Error` header, and an origin policy that refuses link-local, metadata, private and loopback addresses (`ALLOW_PRIVATE_ORIGINS=true` relaxes the last two for local development). See `docs/gateway.md`.
- Gateway `[listen]` may now be a table with separate `https` and `http` addresses; with `[proxy] http_redirect = true` (the default) the plain-HTTP socket answers 301/308 redirects to HTTPS. The legacy `listen = "0.0.0.0:8080"` string and the `--listen` flag keep working unchanged. The HTTPS listener binds at startup even before the control plane has delivered a certificate, and starts completing handshakes as soon as sync does.
- Gateway `[listen]` gained an optional `management` address (`management = "10.88.0.21:8080"`). When set, `/health`, `/metrics` and `/health/detailed` are served on that private socket only and disappear from the public 80/443 routers, so a public edge no longer exposes its metrics to the internet or 301s the control plane's polls. The control plane polls `{management_address}/health/detailed` (bearer token) and `/metrics` over WireGuard. A management address that cannot be bound is fatal at startup. Without the option nothing changes: the operational endpoints stay on the public listeners. See `docs/gateway.md`.
- CI job `build:gateway-linux-x64` builds the edge gateway for `x86_64-unknown-linux-gnu` and publishes `edge-gateway-x86_64-unknown-linux-gnu.tar.gz` plus its `.sha256` (automatic on tags, manual on `main`). `ops/build-gateway.sh <control-plane-url> [version]` does the same locally, natively on a Linux x86_64 host and through the `linux/amd64` builder image everywhere else, then uploads the binary to the control plane with `INTERNAL_API_KEY`.
- CLI `delete` command removes a worker from the control plane (`workrs-edge delete [name]`). The worker is resolved like `env`/`secret` (team from `[project].team` or `--team`, name from the positional argument or the manifest), confirmed with a yes/no prompt, and deleted via `DELETE /api/workers/{id}`. Pass `--yes`/`-y` to skip the prompt in scripts.
- CLI `kv` command group for managing team KV namespaces: `kv list` prints the team's namespaces, `kv create <name>` creates one bound to a domain (`--domain` or `[project].domain`), and `kv delete <name>` resolves the name to its UUID before deleting. Duplicate names across domains must be disambiguated with `--domain`; the 409 "still bound to a worker" response surfaces as a readable error. `kv delete` supports `--yes` to skip confirmation.
- CLI `tail` now auto-configures its Reverb WebSocket connection from the `/api/me` reverb block, so `workrs-edge tail` works with zero flags. `--ws-url` and `--ws-app-key` (and their `WORKRS_WS_URL` / `WORKRS_WS_APP_KEY` env vars) became optional overrides that win when supplied.
- **Edge WAF engine.** The gateway now evaluates the per-domain `firewall` block the control plane syncs (`gateway/src/waf/`): a structured condition matcher with the full operator set (including `in_list` and CIDR), priority ordering, `allow`/`block`/`log`/`skip` actions, enforce versus simulate mode and an open/closed `fail_mode`, plus a bundled managed ruleset (SQLi, XSS, path traversal, RCE, scanners) with sensitivity tiers. Rules run after body buffering and geo injection, before dispatch. Decisions emit Prometheus metrics and are batched to `/api/edge/waf-events`. See `docs/waf.md`.
- WAF rate limiting and sensitive-data detection. The `rate_limit` action is enforced by a per-`(rule_id, key)` token-bucket limiter (keys: `ip`, `ip_path`, `header`) that answers 429 with `Retry-After`, and bundled detectors flag credentials and PII (AWS keys, PEM private keys, JWTs, Luhn-validated card numbers, IBANs) in the request body and, when enabled, the worker response. Matched values are redacted before an event is emitted. The client IP now comes from the real socket peer, so IP, CIDR, country and ASN conditions match.
- WAF JavaScript proof-of-work challenge, self-hosted on the edge. The `challenge`/`js_challenge` action serves an interstitial that solves SHA-256 for 14, 18 or 22 leading zero bits (easy/medium/hard) and posts to `/__waf/challenge`; the gateway verifies the HMAC-signed token, its freshness and the proof, then issues a signed `__waf_clear` cookie. No third-party service and no PII leaves the edge, and the interstitial works over plain HTTP as well as HTTPS.
- WAF computed condition fields `bot_score` and `attack_score` (0 to 100). `bot_score` is an HTTP heuristic (automation or missing user agent, missing browser headers, datacenter ASN); `attack_score` accumulates weighted managed-signature hits. Each is computed at most once per request, only when a rule references it and the per-domain toggle is on, and drives the existing `log`, `challenge` and `block` actions.
- WAF API Shield: per-domain OpenAPI 3.x request validation. An uploaded spec is compiled once and every request is matched by method and templated path, then its JSON body validated against the operation schema. Violations (`unknown_path`, `method_not_allowed`, `missing_param`, `body_schema`) raise an `api_schema` event; report mode proceeds, enforce mode answers 400.

### Changed
- The gateway's and CLI's HTTP client (reqwest) now trusts the operating system's CA store (`rustls-tls-native-roots`, matching the WebSocket client) instead of the bundled webpki roots. Edges read `/etc/ssl/certs`, so a locally trusted CA (for example Laravel Valet's, for webhooks to a `*.test` site) works without code changes; the CLI on macOS uses the keychain.
- Deployment docs describe the production install as the control plane renders it: `/etc/workrs/gateway.toml` with the split listen table and a management address, `/etc/workrs/gateway.env` with `HEALTH_DETAILED_TOKEN`, and a unit ordered after `network-online.target` and `wg-quick@wg0.service`. The certbot/ACME instructions are gone (certificates come from the control plane), and `provisioning/bootstrap.sh` is marked retired: it writes a config without a `[kv]` section, which the current gateway refuses to start with.
- WAF rate limiter now bounds its memory: once the per-`(rule_id, key)` token-bucket map crosses a soft cap, fully-refilled (idle) buckets are evicted. This is lossless (a refilled bucket equals a fresh one), so high-cardinality keys (`ip`/`ip_path`) no longer grow the map unbounded until restart.
- The origin proxy now speaks HTTP/1.1 to origins. Over HTTP/2 hyper sends both `:authority` and the forwarded `Host` header, which nginx rejects as a duplicate `Host` header with a 400.
- `ops/build-gateway.sh` now supports both the `--checkout DIR` / `--ref REF` control-plane style and the positional `<control-plane-url> [version]` style, resolves the version from the tag or the binary, and refuses to upload a `0.0.0-dev` build without `--allow-dev`; the copy in workrs-network/ops is byte-identical.

### Fixed
- Gateway no longer loses the file-based fallback certificate (`[tls] cert_path`/`key_path`) when the control plane sends a certificate payload without a default certificate. The file certificate is now remembered separately and reinstated on every such sync, so handshakes without SNI keep working.
- Gateway module cache no longer serves stale pre-compiled modules. Entries now live in `/var/cache/edge-gateway/wasmtime-<tag>/`, where the tag combines a cache format version with Wasmtime's `Engine::precompile_compatibility_hash()`, so artifacts from an older engine (for example the Wasmtime 27 `.cwasm` files left behind by the 36.x upgrade) are ignored and cleaned up on startup along with legacy unversioned files. `is_cached()` now deserializes the entry instead of only checking that the file exists, and invalidates it on failure; `get_or_compile()` rejects an empty WASM slice with a typed `ModuleCacheError::MissingSource` rather than compiling nothing. Previously a stale entry made the gateway answer every request with `HTTP 500 "expected at least one module field"` until the cache directory was cleared by hand. A module that goes missing between the cache probe and execution now returns `503` with `Retry-After: 1`.
- Deploy now posts to the worker deploy routes the control plane actually exposes, and sends `kv_namespaces` and `queue_bindings` as arrays of `{id, binding_name}` / `{queue_id, binding_name}` objects matching the `DeployWorkerRequest` validation, instead of the previous map shape.

### Security
- Bump Wasmtime `36.0.9` to `36.0.10` to patch **RUSTSEC-2026-0149**: WASI `path_open(TRUNCATE)` bypassed the host `FilePerms::WRITE` restriction (CVSS 7.5, high). Same-minor patch, no API change. This was failing the CI `lint:audit` gate.

## [0.1.10] - 2026-05-20

Re-release of 0.1.9. The 0.1.9 pipeline failed in the release/publish
stage on CI bugs, so no binaries were published. This tag ships the
identical dependency set and source with the pipeline fixes in place.

### Fixed
- CI `homebrew:publish` now captures the HTTP status on the GitHub release API calls and fails with the response body instead of POSTing artifacts to a null upload URL.
- CI `lint:audit` checks the real `cargo-audit` binary path rather than `PATH`, so a populated `cargo-audit-bin` cache no longer makes `cargo install` abort with "binary already exists".

## [0.1.9] - 2026-05-19

### Security
- Bumped wasmtime from 36.0.7 to 36.0.9 to resolve RUSTSEC-2026-0114 (panic on oversized table allocation). Stays on the 36.x LTS line; `wasmtime` and `wasmtime-wasi` are kept aligned.
- Removed the unused workspace-level `rand = "0.8"` declaration (no source file in this workspace imports `rand`; the transitive 0.8 tree arrives via `sqlx-mysql`, `tungstenite`, `cap-rand`, `quinn-proto`, and `num-bigint-dig`). Documented an ignore for RUSTSEC-2026-0097 in `.cargo/audit.toml` with the reachability rationale; revisit when sqlx 0.9 and a tungstenite release on rand 0.9 land.
- Disabled HTTP redirect follow on the gateway's worker fetch client and both webhook delivery clients (`gateway/src/worker/executor.rs`, `gateway/src/webhooks/dispatcher.rs`, `gateway/src/webhooks/queue_consumer.rs`). Previously a remote endpoint could redirect to `http://127.0.0.1` / `http://169.254.169.254` and bypass the SSRF validator, which only inspected the initial URL.
- Extended `validate_webhook_url` to call the full SSRF validator (private IPs, cloud metadata endpoints, IPv6 loopback, obfuscated IP encodings, userinfo bypasses) instead of only checking the HTTPS scheme. The SSRF module moved from `gateway/src/worker/ssrf.rs` to `gateway/src/ssrf.rs` so webhook and worker paths share one implementation.
- Hardened the worker-sdk proc-macro generated `__alloc` / `__dealloc` exports so they no longer panic on zero-size or misaligned allocations (uses the Rust 1.95 `Layout::dangling_ptr` API). Replaced the nested `serde_json::to_vec(...).unwrap()` fallback in `encode_response` / `encode_scheduled_result` with a static hand-rolled JSON byte constant so a serialization failure cannot crash the worker mid-request.
- Added `X-Webhook-Id` header to every webhook delivery (`gateway/src/webhooks/dispatcher.rs`, `gateway/src/webhooks/queue_consumer.rs`). The dispatcher path derives a deterministic UUID from the DB row id so retries of the same delivery share an id, letting receivers de-duplicate. Documented the receiver validation contract (timestamp freshness window, constant-time signature compare, id-based idempotency) in `docs/webhooks.md` with a minimal Rust example.
- Bumped wasmtime from 27 to 36.0.7 to resolve RUSTSEC-2026-0096 (Cranelift aarch64 sandbox escape), RUSTSEC-2026-0088 (pooling allocator data leak), RUSTSEC-2026-0020 (WASI resource exhaustion).
- Bumped aws-lc-sys to 0.40.0 (via aws-lc-rs 1.16.3) to resolve RUSTSEC-2026-0045 (AES-CCM timing side-channel), RUSTSEC-2026-0044 (X.509 name constraints bypass via wildcard/Unicode CN), RUSTSEC-2026-0048 (CRL distribution point scope check logic error), RUSTSEC-2026-0047 (PKCS7_verify signature validation bypass), RUSTSEC-2026-0046 (PKCS7_verify certificate chain validation bypass).
- Bumped rustls-webpki to 0.103.13 to resolve RUSTSEC-2026-0104 (reachable panic in CRL parsing), RUSTSEC-2026-0098 (URI name constraints incorrectly accepted), RUSTSEC-2026-0099 (name constraints accepted for wildcard certificates), RUSTSEC-2026-0049 (CRLs not considered authoritative by distribution point due to faulty matching).
- Bumped rustls to 0.23.39 (from 0.23.36) alongside the TLS stack refresh; patch-level only, no API changes.
- Added `.cargo/audit.toml` with documented ignores for five residual advisories that cannot currently be patched on stable dependency releases (`bytes`, `maxminddb`, `protobuf`, `quinn-proto`, `rsa`). Each entry includes a justification and the reason the vulnerable code path is not reachable or not mitigated yet. CI's `lint:audit` job now blocks only on NEW vulnerabilities; maintenance warnings (unmaintained / unsound-feature / yanked) surface in job logs for release triage.

### Changed
- Bumped worker-sdk `matchit` from 0.8 to 0.9. The `Router` wrapper in `worker-sdk/src/utils/router.rs` keeps its public API source-compatible (`Match { value, params }` was already the shape we exposed).
- Bumped `sysinfo` (gateway health endpoint) from 0.32 to 0.39; the methods we touch (`System::new`, `refresh_memory`, `Disks::new_with_refreshed_list`, `Disk::mount_point`, `total_space`, `available_space`) are unchanged.
- Refreshed transitive deps via `cargo update`: chrono 0.4.43 to 0.4.44, regex 1.10 to 1.12.3, futures-util 0.3.31 to 0.3.32, tokio 1.49 to 1.52, rustls 0.23.39 to 0.23.40, uuid 1.19 to 1.23, tempfile 3.24 to 3.27, sqlx 0.8.x patch. No API-level changes; lockfile diff confined to known crate families.
- Removed the redundant inline `sqlx` declaration from `gateway/Cargo.toml`; gateway now inherits the workspace `sqlx` definition (same features, same version).
- Bumped MSRV to Rust 1.95.0. `rust-toolchain.toml` now pins an exact version (was `stable`) so local developer builds, CI, and release builds are all byte-for-byte reproducible. The CI `build:*` jobs use `rust:1.95`, and a new `lint` stage runs `cargo fmt --check`, `cargo clippy -D warnings`, and `cargo audit` on every push and merge request.
- Hoisted `sqlx = { version = "0.8", features = ["runtime-tokio", "mysql", "chrono", "uuid"] }` to `[workspace.dependencies]` in the root `Cargo.toml`; `gateway/Cargo.toml` now inherits via `sqlx = { workspace = true }`. Feature set and version are unchanged, so `Cargo.lock` is untouched.
- Split gateway `/health` into two endpoints: `/health` now returns a minimal unauthenticated liveness payload (`{"status":"ok"}`) safe for load-balancer and orchestrator probes, while the full diagnostic payload moves to `/health/detailed`. The detailed endpoint requires `Authorization: Bearer <token>` matching `health_detailed_token` (TOML) or the `HEALTH_DETAILED_TOKEN` env var; if unset, the route is not registered (returns 404).

### Added
- CLI `build --release` now auto-runs Binaryen's `wasm-opt -Oz --strip-debug --strip-producers` when the `wasm-opt` binary is on `PATH`, typically shrinking worker WASM by 50-70% for faster cold starts. If `wasm-opt` is missing, the build prints a warning with install instructions and continues. Pass `--no-wasm-opt` to skip the step.
- Add queue bindings support to CLI deploy command (edge.toml `[queue_bindings]`)
- Add 5 missing dev runtime host functions: `__host_fetch`, `__host_cache_get/put/delete`, `__host_webhook_send`
- Add SSRF validation module to edge-cli for dev runtime fetch safety
- Add cron-based worker scheduler with timezone-aware evaluation (`chrono-tz`)
- Add `execute_scheduled()` to gateway executor for `__worker_scheduled` WASM export
- Add token bucket rate limiter with per-team and per-worker buckets
- Add module cache disk tracking with LRU eviction when exceeding `max_disk_size`
- Add cache stats and rate limiter status to health endpoint

### Added (previous)
- Wire WASI preview1 into gateway linker so `wasm32-wasip1` workers can instantiate
- Implement 5 missing host functions: `__host_fetch`, `__host_cache_get/put/delete`, `__host_queue_send`
- Add gateway-side SSRF validation module with DNS resolution check for outbound fetch
- Add `queue_bindings` to Worker state and control plane config deserialization
- Add shared `reqwest::Client` on WorkerExecutor for connection-pooled outbound requests

### Fixed
- Fix deploy CLI→server field mismatch: `module_hash`→`wasm_hash`, `env`→`environment`
- Align deploy response parsing: `worker_id`→`id`, add `name`, remove `url`
- Update deployment status polling URL and response format to match new server endpoint

### Added
- Handle `rotate_key` command for zero-downtime API key rotation
- `Config::update_api_key()` to persist rotated key to TOML config on disk
- Wrap API key in `RwLock` for in-memory hot-swap during rotation

### Fixed
- Fix gateway not shutting down on restart/stop commands: server now listens for cancellation token
- Fix command poll deserialization: parse `{"commands": [...]}` wrapper instead of raw array

### Added
- `--version` flag on gateway binary (reads from `CARGO_PKG_VERSION`)
- Backup current binary before replacing during `update_binary` command

### Changed
- Upgrade gateway operational logging from debug to info level for visibility in Docker/production logs
- Send heartbeat to control plane on every sync cycle, not just on config changes
- Add error backoff to webhook dispatcher to prevent log spam when table is missing

### Added
- KV store migration (`migrations/20250101_create_kv_tables.sql`) for `kv_data` table schema

### Added
- **Health Endpoint** - Comprehensive `/health` endpoint for control plane monitoring
  - Returns JSON (default) or MessagePack (`Accept: application/msgpack`)
  - System: load average, memory usage, disk usage
  - Connectivity: MariaDB/Valkey ping latency, pool stats, control plane sync status
  - Runtime: module cache stats (memory/disk counts)
  - Metrics: requests total, requests/sec, active requests, error rate, active teams/workers
  - Health status: `healthy`, `degraded` (cache down, high error rate, stale sync, high load, disk full), `unhealthy` (DB unreachable → HTTP 503)
  - Includes edge_id, uptime, version for node identification
- **Metrics Endpoint** - Detailed `/metrics` endpoint with per-worker/per-host stats
  - Prometheus text format (default, backward compatible)
  - JSON (`Accept: application/json`) or MessagePack (`Accept: application/msgpack`)
  - Per-worker: execution count, avg latency, cold starts, errors by type
  - Per-host: request count, avg latency
  - KV operations: counts and latencies by operation type (get/put/delete/list)
  - Connection pools: MariaDB and Valkey pool size/idle stats
- **Webhook API** - Fire-and-forget webhook delivery system for workers
  - Simple SDK API: `env.webhook(url).header("X-Key", "val").send(payload)`
  - JSON helper: `env.webhook(url).send_json(&data)` with automatic Content-Type
  - Durable delivery: Valkey buffer → MariaDB persistence → HTTP delivery
  - Automatic retries with exponential backoff (0s, 1m, 5m, 30m, 2h)
  - Usage tracking with monthly tier limits (Free: 10K, Pro: 100K, Business: 1M)
  - Size limits: URL 2KB, headers 8KB, payload 1MB
- **SNI-Based Certificate Routing** - Dynamic TLS certificate selection based on Server Name Indication
  - Custom domain support with automatic certificate selection per hostname
  - Wildcard certificate matching (`*.example.com`)
  - Fallback certificate for unmatched domains
  - Certificate sync from control plane with hot-reload (no restart required)
- **Team Slug Path Routing** - Path-based routing for shared edge domains
  - Access workers via `edge-1.workrs.eu/<team-slug>/api/users`
  - Automatic path prefix stripping (worker receives `/api/users`)
  - Configurable edge domains in gateway config
- **Geolocation API** - Structured `Geo` struct with `req.geo()` access, includes `is_eu()` helper
- **Fetch API** - Make outbound HTTP requests from workers with `fetch(url, options)`
- **Cache API** - Edge cache with `env.cache()` for fast read/write caching
- **Scheduled Events** - `#[event(scheduled)]` macro for cron/scheduled job handlers
- **KV Store Trait** - `KvStore` trait for abstracting KV operations, `MockKvStore` for testing
- **Cookie Utilities**:
  - `parse_cookies()` - Parse HTTP Cookie header into key-value pairs
  - `CookieBuilder` - Build Set-Cookie headers with all attributes (Path, Domain, Max-Age, Secure, HttpOnly, SameSite)
  - `delete_cookie()` - Create a cookie that expires immediately
- **CORS Helpers**:
  - `CorsBuilder` - Configure allowed origins, methods, headers, and credentials
  - Preflight response handling for OPTIONS requests
  - Support for single origin, multiple origins, and wildcard origins
- **Form Parsing**:
  - `parse_form()` - Parse URL-encoded form data (application/x-www-form-urlencoded)
  - Support for multiple values per field, URL encoding/decoding
- **Input Validation**:
  - `is_email()`, `is_url()`, `is_uuid()` - Format validators
  - `is_alphanumeric()`, `is_identifier()`, `is_slug()` - String pattern validators
  - `validate_length()`, `validate_range()` - Range validators
  - `validate_one_of()`, `validate_with()` - Custom validation helpers
- **Rate Limiting**:
  - `RateLimiter` - Fixed window rate limiter with KV storage
  - `SlidingWindowRateLimiter` - Smoother rate limiting across window boundaries
  - `TokenBucket` - Token bucket for burst traffic handling
- **URL Routing**:
  - `Router` - Efficient trie-based URL matching with path parameters
  - `MethodRouter` - HTTP method-aware routing (GET, POST, PUT, etc.)
  - Support for wildcards (`{*path}`) and named parameters (`{id}`)
- **JWT Validation**:
  - `validate_jwt()` - Verify JWTs signed with HS256/HS384/HS512
  - `create_jwt()` - Create signed JWTs
  - Time validation (exp, nbf claims) with configurable leeway
  - Constant-time signature comparison for security
- **Utility Functions**:
  - HMAC: `hmac_sha256`, `hmac_sha384`, `hmac_sha512`, `hmac_sha256_verify`
  - Encoding: `base64_encode`, `base64_decode`, `base64_url_encode`, `base64_url_decode`
  - Encoding: `hex_encode`, `hex_decode`
  - UUID: `uuid_v4` (random), `uuid_v7` (time-sortable)
  - Security: `constant_time_compare` for timing-safe comparisons

## [0.1.8] - 2025-01-20

### Added
- **Queue Bindings** - Send events to message queues for async processing (`env.queue("analytics")`)
- **Geo Headers** - Automatic `X-Edge-Country`, `X-Edge-Region`, `X-Edge-City` headers on requests
- **SDK Utilities** - Added `regex`, `rand`, `sha2`, `chrono` crates to SDK
- **Claude Code Support** - `workrs-edge init` now optionally generates AI assistant configs

### Fixed
- KV storage now works correctly in deployed workers

## [0.1.6] - 2025-01-19

### Fixed
- Fixed Rust edition compatibility
- Removed unused imports and dead code warnings
- Applied clippy lints and code quality improvements

### Added
- Metrics collection and aggregation for gateway heartbeat

## [0.1.5] - 2025-01-19

### Added
- Initial release
- `workrs-edge` CLI with `init`, `build`, `dev`, `deploy`, `login` commands
- Worker SDK with `#[event(fetch)]` macro and KV storage bindings
- Homebrew installation (`brew install workrs-eu/tap/workrs-edge`)
- Binaries for macOS (Intel/Apple Silicon) and Linux (x64/ARM64)
