FROM alpine:3.21

RUN apk add --no-cache bash gawk coreutils \
    && adduser -D -u 10001 -h /app syspet

WORKDIR /app

COPY --chown=syspet:syspet run.sh prediction.sh ./
RUN chmod 0755 /app/run.sh /app/prediction.sh

ENV CONF=/config/thresholds.env \
    HIST=/data/history.csv \
    OUT=/data/prediction.json \
    TMPDIR=/tmp

USER 10001:10001
CMD ["/app/run.sh"]