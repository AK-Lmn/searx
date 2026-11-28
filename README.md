# searx

Our own web search backend for [search.flisk.si](https://search.flisk.si): [SearXNG](https://github.com/searxng/searxng) in one container, behind a token.

search.flisk.si runs on Cloudflare, and DuckDuckGo, Google and Bing block requests from Cloudflare's addresses. This server runs somewhere else, asks those engines for search.flisk.si, and answers in JSON. Without it, search.flisk.si still works, with Wikipedia, GitHub and the map only.

- **Free, no card, no API key.** It is SearXNG's own image, pinned by digest, with our `settings.yml`.
- **Not an open proxy.** Every request except `/healthz` needs `Authorization: Bearer $FLISK_SEARX_TOKEN` ([flisk_gate.py](flisk_gate.py)). JSON output only. The HTML pages are off.
- **Engines:** Google, Bing, DuckDuckGo, Brave, Mojeek, Qwant, Startpage and Wikipedia ([settings.yml](settings.yml)).

## Run it locally

```bash
docker build -t flisk-searx .
docker run --rm -p 127.0.0.1:8793:8080 -e FLISK_SEARX_TOKEN=$(openssl rand -hex 24) -e SEARXNG_SECRET=$(openssl rand -hex 24) flisk-searx
```

Then `curl -H "Authorization: Bearer <token>" "http://127.0.0.1:8793/search?q=snowworld&format=json"`. `sh test/smoke.sh` builds the image and checks the gate.

## Deploy on Northflank (free Sandbox plan)

1. Sign up at [northflank.com](https://northflank.com). The Sandbox plan says no card is needed. We have not tried it yet, so check that it really does not ask for one.
2. Create a project, then a **service** of the kind *Combined* (build and deploy) from this GitHub repo, branch `main`, build type **Dockerfile** (`/Dockerfile`).
3. Port **8080**, protocol HTTP, **public**. Northflank gives it an `https://….code.run` address.
4. Environment, as secrets:
   - `FLISK_SEARX_TOKEN`: `openssl rand -hex 24`
   - `SEARXNG_SECRET`: `openssl rand -hex 24`
5. Smallest compute plan, 1 instance. Check `https://<address>/healthz` says `OK`.

Then point search.flisk.si at it, from the search repo:

```bash
bunx wrangler@4 secret put SEARXNG_TOKEN
```

Paste the same value as `FLISK_SEARX_TOKEN`. Then set the address as the `SEARXNG_URL` var in search's `wrangler.toml` and deploy search.

The container runs on any Docker host the same way: Render, a VM, or a host started from [host.flisk.si](https://host.flisk.si). Hosts that pass the port in `PORT` are supported.

## Rules

- Never commit the token or put it in a URL. It goes only in the host's secrets and in the Worker's `SEARXNG_TOKEN` secret.
- To update SearXNG, change the tag and digest in the `Dockerfile` together, then run `sh test/smoke.sh`.

MIT licensed. SearXNG itself is AGPL-3.0 and runs unmodified from its image.
