# Stage 1: Build binaries
FROM golang:1.27-alpine3.24 AS builder

WORKDIR /app

RUN apk upgrade --no-cache && apk add --no-cache git gcc musl-dev linux-pam-dev gcompat

COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 go build -trimpath -ldflags "-s -w" -o /app/bin/rdpgw ./cmd/rdpgw && \
    CGO_ENABLED=1 go build -trimpath -ldflags "-s -w" -o /app/bin/rdpgw-auth ./cmd/auth

# Stage 2: Runtime image
FROM alpine:3.24 AS runner

WORKDIR /opt/rdpgw

RUN apk upgrade --no-cache && \
    apk add --no-cache linux-pam musl tzdata ca-certificates openssl curl && \
    update-ca-certificates && \
    adduser -D -u 1001 rdpgw && \
    mkdir -p /opt/rdpgw /tmp/rdpgw

COPY dev/docker/rdpgw-pam /etc/pam.d/rdpgw

COPY --from=builder /app/bin/rdpgw /opt/rdpgw/rdpgw
COPY --from=builder /app/bin/rdpgw-auth /opt/rdpgw/rdpgw-auth

COPY cmd/rdpgw/templates /opt/rdpgw/templates
COPY assets /opt/rdpgw/assets

COPY dev/docker/run.sh /opt/rdpgw/run.sh
COPY dev/docker/healthcheck.sh /opt/rdpgw/healthcheck.sh
RUN chmod +x /opt/rdpgw/run.sh /opt/rdpgw/healthcheck.sh /opt/rdpgw/rdpgw /opt/rdpgw/rdpgw-auth && \
    chown -R 1001:1001 /opt/rdpgw /tmp/rdpgw

USER 1001

EXPOSE 8101

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 CMD /bin/sh /opt/rdpgw/healthcheck.sh

ENTRYPOINT ["/bin/sh", "/opt/rdpgw/run.sh"]
