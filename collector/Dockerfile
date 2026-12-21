FROM alpine:3.20

RUN apk add --no-cache bash coreutils gawk procps \
    && adduser -D -u 10002 -h /app senses

WORKDIR /app

COPY --chown=senses:senses collector/collect.sh ./collector/collect.sh
COPY --chown=senses:senses config/thresholds.env ./config/thresholds.env
RUN sed -i 's/\r$//' /app/collector/collect.sh /app/config/thresholds.env \
    && chmod 0755 /app/collector/collect.sh

ENV CONFIG_FILE=/app/config/thresholds.env \
    DATA_DIR=/data \
    HISTORY_FILE=/data/history.csv \
    ALERTS_FILE=/data/alerts.log \
    EVENTS_FILE=/data/events.log \
    PREDICTION_FILE=/data/prediction.json \
    INTERVAL=5 \
    TMPDIR=/tmp

USER 10002:10002

CMD ["/app/collector/collect.sh"]