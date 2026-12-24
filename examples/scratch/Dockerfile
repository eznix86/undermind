FROM scratch AS binary-amd64
COPY dist/undermind-linux-x86_64 /undermind

FROM scratch AS binary-arm64
COPY dist/undermind-linux-arm64 /undermind

FROM binary-${TARGETARCH} AS binary

FROM busybox:musl AS programs
RUN mkdir -p /rootfs/bin /rootfs/app/www \
 && cp -a /tmp /rootfs \
 && cp /bin/busybox /rootfs/bin \
 && ln -s busybox /rootfs/bin/httpd \
 && ln -s busybox /rootfs/bin/date \
 && echo 'hello from undermind' >/rootfs/app/www/index.html

FROM debian:trixie-slim AS zones

FROM scratch
COPY --from=programs /rootfs /
COPY --from=zones /usr/share/zoneinfo /usr/share/zoneinfo
COPY --from=binary /undermind /usr/local/bin/undermind
ENV PATH=/usr/local/bin:/bin
WORKDIR /app
COPY examples/scratch/Procfile .
USER 65534:65534
ENTRYPOINT ["undermind", "start", "--cron", "report=0 9 * * *", "--cron-tz", "Europe/Paris"]
