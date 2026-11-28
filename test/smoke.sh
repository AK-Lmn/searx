#!/bin/sh
# Builds the image, starts it and checks the gate: /healthz open, no token 401, wrong token 401, right token JSON.
# Run: sh test/smoke.sh   (needs Docker). No real search is required to pass: engines may be slow or blocked in CI.
set -eu
PORT="${SMOKE_PORT:-18080}"
TOKEN="$(head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n')"
docker build -q -t flisk-searx-smoke . >/dev/null
docker rm -f flisk-searx-smoke >/dev/null 2>&1 || true
# Without a token it must refuse to start.
if docker run --rm -e SEARXNG_SECRET=x flisk-searx-smoke >/dev/null 2>&1; then echo "FAIL: started without FLISK_SEARX_TOKEN"; exit 1; fi
docker run -d --name flisk-searx-smoke -p "127.0.0.1:$PORT:8080" -e FLISK_SEARX_TOKEN="$TOKEN" -e SEARXNG_SECRET="$TOKEN-s" flisk-searx-smoke >/dev/null
trap 'docker rm -f flisk-searx-smoke >/dev/null 2>&1 || true' EXIT
i=0; until curl -sf "http://127.0.0.1:$PORT/healthz" >/dev/null; do i=$((i+1)); [ $i -gt 60 ] && { docker logs flisk-searx-smoke; echo "FAIL: not healthy"; exit 1; }; sleep 1; done
code() { curl -s -o /dev/null -w '%{http_code}' "$@"; }
check() { [ "$2" = "$3" ] && echo "ok   $1" || { echo "FAIL $1: got $2, want $3"; exit 1; }; }
check "healthz is open" "$(code "http://127.0.0.1:$PORT/healthz")" 200
check "no token is refused" "$(code "http://127.0.0.1:$PORT/search?q=test&format=json")" 401
check "wrong token is refused" "$(code -H 'Authorization: Bearer wrong' "http://127.0.0.1:$PORT/search?q=test&format=json")" 401
check "the home page is refused" "$(code "http://127.0.0.1:$PORT/")" 401
check "right token gets JSON" "$(code -H "Authorization: Bearer $TOKEN" "http://127.0.0.1:$PORT/search?q=test&format=json")" 200
check "HTML output is off" "$(code -H "Authorization: Bearer $TOKEN" "http://127.0.0.1:$PORT/search?q=test")" 403
echo "all checks passed"
