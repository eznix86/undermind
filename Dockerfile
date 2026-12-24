FROM scratch
ARG TARGETARCH
COPY dist/undermind-linux-${TARGETARCH} /undermind
ENTRYPOINT ["/undermind"]
