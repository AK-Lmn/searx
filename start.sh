#!/bin/sh
# Refuse to start without the two secrets, then hand over to the image's own entrypoint.
set -eu
tok="${FLISK_SEARX_TOKEN:-}"
if [ "${#tok}" -lt 24 ]; then
  echo "FLISK_SEARX_TOKEN must be set (24+ characters): only search.flisk.si may call this server." >&2
  exit 1
fi
if [ -z "${SEARXNG_SECRET:-}" ]; then
  echo "SEARXNG_SECRET must be set (any long random string)." >&2
  exit 1
fi
# Hosts such as Northflank and Render pass the port in PORT.
export SEARXNG_PORT="${PORT:-8080}"
exec /usr/local/searxng/entrypoint.sh
