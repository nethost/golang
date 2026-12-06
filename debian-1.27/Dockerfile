ARG GOLANG_VERSION=1.27.4
FROM golang:${GOLANG_VERSION}-trixie@sha256:0265811751813d84b20ece57dc7af6c2f9832595c5e8dc3d138f05aca9f9bf28 AS upstream

FROM nethost/debian:13-slim@sha256:a9a90a1cd627c1878ba8d98638d545fd28533d1fe3301d1acd4277e7171d91ff AS runtime
LABEL maintainer="hi@billgo.me" \
      org.opencontainers.image.source="https://github.com/nethost/golang"

ENV GOPATH=/go \
    GOTOOLCHAIN=local
ENV PATH=${GOPATH}/bin:/usr/local/go/bin:${PATH}

RUN set -eu; \
    set -- ca-certificates git pkg-config; \
    if [ "$(dpkg --print-architecture)" = arm64 ]; then \
        set -- "$@" binutils-gold; \
    fi; \
    apt-get update; \
    apt-get install -y --no-install-recommends "$@"; \
    rm -rf /var/lib/apt/lists/*; \
    install -d -m 1777 "$GOPATH" "$GOPATH/bin" "$GOPATH/src"

COPY --from=upstream /usr/local/go/ /usr/local/go/
ARG GOLANG_VERSION
ENV GOLANG_VERSION=${GOLANG_VERSION}
WORKDIR ${GOPATH}
RUN test "$(go env GOVERSION)" = "go${GOLANG_VERSION}"
