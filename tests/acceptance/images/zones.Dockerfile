FROM debian:trixie-slim AS tzdata
RUN mkdir /usr/share/zoneinfo/Test && ln -s ../Asia/Kolkata /usr/share/zoneinfo/Test/Linked

FROM undermind-accept-shell
COPY --from=tzdata /usr/share/zoneinfo /usr/share/zoneinfo
