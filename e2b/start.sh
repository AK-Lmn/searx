#!/bin/sh
# Starts SearXNG behind the gate on E2B. E2B runs this while the template builds and snapshots the running server,
# so no secret can be passed here: the token arrives later as the file $FLISK_SEARX_TOKEN_FILE (see e2b/start.mjs),
# and until then every request but /healthz is refused. SEARXNG_SECRET only signs SearXNG's own cookies: a random one is fine.
set -eu
export SEARXNG_SECRET="${SEARXNG_SECRET:-$(head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n')}"
export FLISK_SEARX_TOKEN_FILE="${FLISK_SEARX_TOKEN_FILE:-/tmp/.searx-token}"
cd /usr/local/searxng
exec granian --interface wsgi --host 0.0.0.0 --port "${PORT:-8080}" --workers 1 --blocking-threads 4 flisk_gate:app
