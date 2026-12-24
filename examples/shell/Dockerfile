FROM scratch AS binary-amd64
COPY dist/undermind-linux-x86_64 /undermind

FROM scratch AS binary-arm64
COPY dist/undermind-linux-arm64 /undermind

FROM binary-${TARGETARCH} AS binary

FROM busybox:musl
COPY --from=binary /undermind /usr/local/bin/undermind
ENV PATH=/usr/local/bin:/bin
WORKDIR /app
COPY examples/shell/Procfile .
RUN mkdir www && echo 'hello from undermind' >www/index.html
USER nobody
HEALTHCHECK --interval=10s --start-period=10s --start-interval=1s CMD ["undermind", "status"]
ENTRYPOINT ["undermind", "start", "--cron", "cleanup=0 3 * * *"]
