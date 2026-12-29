FROM busybox:musl
ARG TARGETARCH
COPY dist/undermind-linux-${TARGETARCH} /usr/local/bin/undermind
ENV PATH=/usr/local/bin:/bin
WORKDIR /app
COPY examples/shell/Procfile .
RUN mkdir www && echo 'hello from undermind' >www/index.html
USER nobody
HEALTHCHECK --interval=10s --start-period=10s --start-interval=1s CMD ["undermind", "status"]
ENTRYPOINT ["undermind", "start", "--cron", "cleanup=0 3 * * *"]
