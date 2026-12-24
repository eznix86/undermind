FROM debian:trixie-slim

ARG BLOOD_VERSION=0.0.20

RUN dpkg --add-architecture amd64 \
 && dpkg --add-architecture arm64 \
 && apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl git clang lld llvm libclang-rt-dev libc6-dev \
      musl-dev:amd64 musl-dev:arm64 \
 && rm -rf /var/lib/apt/lists/*

RUN curl -fsSLo /tmp/install.sh "https://raw.githubusercontent.com/anomalyco/blood/v${BLOOD_VERSION}/tools/install/install.sh" \
 && sh /tmp/install.sh --version "${BLOOD_VERSION}" \
 && rm /tmp/install.sh

ENV PATH="/root/.blood/bin:${PATH}"
WORKDIR /src
