# MusicDock cloud image (Render / any container host).
# Build:  docker build -t musicdock .
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    MUSICDOCK_HOME=/data/state \
    MUSICDOCK_MUSIC_DIR=/data/music \
    MUSICDOCK_HOST=0.0.0.0

WORKDIR /app

# Only backend + web assets are needed at runtime (Win32-only deps are skipped on Linux).
COPY pyproject.toml README.md LICENSE ./
COPY musicdock ./musicdock
COPY web ./web

RUN pip install --no-cache-dir . \
    && useradd --create-home --uid 1000 md \
    && mkdir -p /data/state /data/music \
    && chown -R md:md /data /app

USER md
VOLUME ["/data"]
EXPOSE 8765

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD python -c "import urllib.request,sys; sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:'+__import__('os').environ.get('PORT','8765')+'/api/health',timeout=5).status==200 else 1)" || exit 1

# Render injects $PORT; fall back to 8765 locally.
CMD sh -c 'exec musicdock serve --host 0.0.0.0 --port "${PORT:-8765}" --no-open'
