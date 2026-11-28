# searx on E2B

E2B sandboxes need no card (a one-time $100 credit on the free plan) and give each port a public link. A paused sandbox is
kept with no time limit and wakes on the next request to its link, so searx costs credit only while it answers.

Measured 2026-11-29: a paused sandbox answered its first search in about 1 second. From E2B's network:
- Brave gives good results until it rate-limits. After about 25 searches in a few minutes, SearXNG suspended it for an hour.
- Bing answers with off-topic pages.
- Startpage gave broken `http:///go/v1/` links, so it is off.
- Google, DuckDuckGo and Mojeek refuse E2B's network.


SearXNG's own image is Void Linux, which E2B templates do not support, so `e2b/Dockerfile` builds the same SearXNG
commit on Debian with the same `settings.yml` and `flisk_gate.py`.

## Build the template (once, and after a change)

```bash
bunx @e2b/cli auth login
bunx @e2b/cli template create flisk-searx -d e2b/Dockerfile --cpu-count 1 --memory-mb 1024 -c /usr/local/searxng/e2b-start.sh --ready-cmd "wget -qO- http://127.0.0.1:8080/healthz"
```

E2B starts the server while it builds the template and snapshots it running. No secret goes into the template: the
gate refuses every request but `/healthz` until the token file exists.

## Start the sandbox

```bash
umask 077; openssl rand -hex 24 > token
bun add e2b && SEARX_TOKEN_FILE=token bun e2b/start.mjs
```

It prints the sandbox id and its `https://8080-<id>.<domain>` address. Then point search.flisk.si at it:
- Put that address in `SEARXNG_URL` in search's `wrangler.toml`.
- Run `bunx wrangler@4 secret put SEARXNG_TOKEN < token`.
- Deploy search.

Keep the sandbox paused, not killed. Killing it changes the address.
