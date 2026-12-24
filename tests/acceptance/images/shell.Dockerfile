FROM busybox:musl AS busybox
RUN mkdir /rootfs && cp -a /bin /tmp /rootfs

FROM scratch
COPY --from=busybox /rootfs /
COPY undermind /usr/local/bin/undermind
ENV PATH=/usr/local/bin:/bin
WORKDIR /app
ENTRYPOINT ["/usr/local/bin/undermind"]
