# searx.flisk.si: SearXNG for search.flisk.si, behind a token.
# Pinned by digest so the entrypoint line we rewrite below cannot change under us.
FROM searxng/searxng:2026.11.28-d96f0ec9b@sha256:cf1291dbfb8f21585ebbaeb2665d5ecd10431c62cbbcf6503301f362a9c3f6db

COPY settings.yml /etc/searxng/settings.yml
COPY flisk_gate.py /usr/local/searxng/flisk_gate.py
COPY start.sh /usr/local/searxng/start.sh

# Serve the gated app instead of the bare one. The grep fails the build if upstream renames the line.
RUN sed -i 's/granian searx\.webapp:app/granian flisk_gate:app/' /usr/local/searxng/entrypoint.sh \
 && grep -q 'granian flisk_gate:app' /usr/local/searxng/entrypoint.sh \
 && chmod +x /usr/local/searxng/start.sh

ENV PYTHONPATH=/usr/local/searxng
EXPOSE 8080
ENTRYPOINT ["/usr/local/searxng/start.sh"]
