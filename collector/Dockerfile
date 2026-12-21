FROM alpine:3.20

RUN apk add --no-cache bash coreutils gawk procps

WORKDIR /app
COPY collector/collect.sh /app/collector/collect.sh
COPY config/thresholds.env /app/config/thresholds.env
RUN chmod +x /app/collector/collect.sh

CMD ["/bin/bash", "/app/collector/collect.sh"]