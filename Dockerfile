# Dockerfile; Debian 12; Cloady app:3000 with platform-managed SSH.
FROM debian:bookworm-slim

ENV LANG=C.UTF-8 PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash ca-certificates curl git iproute2 iputils-ping netcat-openbsd \
    openssh-client procps python3 socat tini \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /workspace /srv/health \
    && printf 'ok\n' > /srv/health/index.html

WORKDIR /workspace
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python3 -c "import urllib.request; assert urllib.request.urlopen('http://127.0.0.1:3000/', timeout=3).read() == b'ok\n'"

ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["python3", "-m", "http.server", "3000", "--bind", "0.0.0.0", "--directory", "/srv/health"]
