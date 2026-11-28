# AGENTS.md

SearXNG for search.flisk.si, in one Docker image. `flisk_gate.py` wraps SearXNG's app so that every request but `/healthz` needs `Authorization: Bearer $FLISK_SEARX_TOKEN`.

- Check: `sh test/smoke.sh` (needs Docker). CI runs it.
- The `FROM` line is pinned by tag and digest, and the `Dockerfile` rewrites the image entrypoint's `granian searx.webapp:app` line. Update the tag and digest together, and keep the `grep` that fails the build if that line moves.
- Never write a token into the repo, a log, a test or a URL. The smoke test makes a random one.
- Deploys (Northflank) and secrets are the user's call: tell them what to set, do not set it.
