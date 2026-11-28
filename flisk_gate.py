"""Only search.flisk.si may use this SearXNG: every request needs `Authorization: Bearer <token>`.

The token is FLISK_SEARX_TOKEN, or the contents of the file named by FLISK_SEARX_TOKEN_FILE. The file form is for
E2B, where the server is snapshotted while the template builds and the token is written into the sandbox later: until
the file exists, every request but /healthz is refused.

/healthz stays open so the host can check the service. Everything else without the token gets a 401, so the
server is not an open search proxy that strangers (or bots) could burn and get blocked.
"""
import hmac
import os

from searx.webapp import app as searx_app

_ENV_TOKEN = os.environ.get('FLISK_SEARX_TOKEN', '').encode()
_TOKEN_FILE = os.environ.get('FLISK_SEARX_TOKEN_FILE', '')
_cached = b''


def token():
    global _cached
    if _ENV_TOKEN:
        return _ENV_TOKEN
    if not _cached and _TOKEN_FILE:
        try:
            with open(_TOKEN_FILE, 'rb') as f:
                t = f.read().strip()
            _cached = t if len(t) >= 24 else b''
        except OSError:
            pass
    return _cached


OPEN = {'/healthz'}


def _denied(start_response):
    body = b'{"error":"unauthorized"}'
    start_response('401 Unauthorized', [('Content-Type', 'application/json'), ('Content-Length', str(len(body))), ('WWW-Authenticate', 'Bearer')])
    return [body]


def allowed(environ):
    if environ.get('PATH_INFO', '') in OPEN:
        return True
    given = environ.get('HTTP_AUTHORIZATION', '')
    want = token()
    if not want or not given.startswith('Bearer '):
        return False
    return hmac.compare_digest(given[7:].strip().encode(), want)


def app(environ, start_response):
    if not allowed(environ):
        return _denied(start_response)
    return searx_app(environ, start_response)
