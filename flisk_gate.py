"""Only search.flisk.si may use this SearXNG: every request needs `Authorization: Bearer $FLISK_SEARX_TOKEN`.

/healthz stays open so the host can check the service. Everything else without the token gets a 401, so the
server is not an open search proxy that strangers (or bots) could burn and get blocked.
"""
import hmac
import os

from searx.webapp import app as searx_app

TOKEN = os.environ.get('FLISK_SEARX_TOKEN', '').encode()
OPEN = {'/healthz'}


def _denied(start_response):
    body = b'{"error":"unauthorized"}'
    start_response('401 Unauthorized', [('Content-Type', 'application/json'), ('Content-Length', str(len(body))), ('WWW-Authenticate', 'Bearer')])
    return [body]


def allowed(environ):
    if environ.get('PATH_INFO', '') in OPEN:
        return True
    given = environ.get('HTTP_AUTHORIZATION', '')
    if not TOKEN or not given.startswith('Bearer '):
        return False
    return hmac.compare_digest(given[7:].strip().encode(), TOKEN)


def app(environ, start_response):
    if not allowed(environ):
        return _denied(start_response)
    return searx_app(environ, start_response)
