FROM busybox:musl AS tools
RUN mkdir -p /rootfs/bin && cp -a /tmp /rootfs && cp /bin/busybox /rootfs/bin && cd /rootfs/bin \
 && for applet in cat date echo false printenv printf sleep true; do ln busybox "$applet"; done

FROM scratch
COPY --from=tools /rootfs /
COPY undermind /usr/local/bin/undermind
ENV PATH=/usr/local/bin:/bin
WORKDIR /app
ENTRYPOINT ["/usr/local/bin/undermind"]
