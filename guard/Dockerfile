FROM debian:bookworm-slim


RUN apt-get update \
    && apt-get install -y --no-install-recommends iproute2 procps \
    && rm -rf /var/lib/apt/lists/*


RUN useradd -r -u 1001 guard

WORKDIR /app
COPY guard.sh files.list whitelist.txt ./guard/
COPY sample/ ./guard/sample/


RUN sed -i 's/\r$//' guard/guard.sh guard/files.list guard/whitelist.txt guard/sample/*.sh \
    && chmod +x guard/guard.sh guard/sample/*.sh


ENV DATA_DIR=/data \
    BASE_DIR=/data/baseline



USER guard
CMD ["./guard/guard.sh"]
