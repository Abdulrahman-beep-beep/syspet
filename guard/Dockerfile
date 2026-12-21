FROM alpine:3.21
RUN apk add --no-cache bash gawk coreutils procps iproute2 \
 && adduser -D -u 10003 -h /app guard
WORKDIR /app
COPY --chown=guard:guard guard/ ./guard/
RUN sed -i 's/\r$//' guard/guard.sh && chmod +x guard/guard.sh
USER 10003:10003
CMD ["bash","guard/guard.sh"]