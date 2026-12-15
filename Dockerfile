# RuiC-MusicDock — container image for the FastAPI service.
#
# Build:  docker build -t ruic-musicdock .
# Run:    docker run --rm -p 8765:8765 \
#            -e MUSICDOCK_HOST=0.0.0.0 \
#            -v musicdock-data:/data ruic-musicdock
#
# The app is single-user and has no auth; bind to a trusted network only.
FROM python:3.12-slim

# Keep the image small and log-less by default.
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    # State lives in /data so it can be mounted as a volume.
    MUSICDOCK_HOME=/data/.musicdock \
    MUSICDOCK_MUSIC_DIR=/data/music \
    # 0.0.0.0 so the service is reachable outside the container's loopback.
    MUSICDOCK_HOST=0.0.0.0 \
    MUSICDOCK_PORT=8765

WORKDIR /app

# Install the project (editable) plus the runtime dependencies it declares.
COPY pyproject.toml README.md LICENSE ./
COPY musicdock ./musicdock
COPY web ./web
COPY tests ./tests
RUN pip install --no-cache-dir .

# Non-root runtime user; state dir is created at startup by the app.
RUN useradd --create-home --uid 1000 musicdock \
    && mkdir -p /data \
    && chown -R musicdock:musicdock /data /app
USER musicdock

VOLUME ["/data"]
EXPOSE 8765

# Health check wired to the app's own /api/health endpoint.
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD python -c "import urllib.request,sys; sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:8765/api/health', timeout=5).status==200 else 1)" || exit 1

# Serve without auto-opening a browser (headless container).
CMD ["musicdock", "serve", "--host", "0.0.0.0", "--port", "8765", "--no-open"]
