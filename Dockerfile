FROM nvidia/cuda:12.4.1-base-ubuntu22.04

# System-Abhängigkeiten für OpenCV & Grafik (Headless)
RUN apt-get update && apt-get install -y --no-install-recommends \
    libgl1 \
    libglib2.0-0 \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# UV & Python Setup
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

# Wir setzen UV_LINK_MODE auf copy, um die Hardlink-Warnung zu unterdrücken
ENV UV_LINK_MODE=copy
ENV UV_PYTHON_INSTALL_DIR=/opt/python
RUN uv python install 3.12 && chmod -R 777 /opt/python

# Standard-Cache-Pfad vorbereiten
ENV UV_CACHE_DIR=/tmp/uv-cache
RUN mkdir -p /tmp/uv-cache && chmod 777 /tmp/uv-cache

WORKDIR /app
ENTRYPOINT ["uv", "run"]
