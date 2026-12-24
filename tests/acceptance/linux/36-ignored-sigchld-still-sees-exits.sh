#!/bin/bash
source "$SUITE/lib/linux.sh"

# Busybox ash and dash keep SIGCHLD for themselves, so only bash hands an ignored one down.
C=undermind-accept-$RUN_ID-$CASE_NAME
CONTAINERS+=("$C")
printf '%s\n' 'web: exit 3' >"$WORK/Procfile"
docker create --name "$C" -v "$UNDERMIND_LINUX:/usr/local/bin/undermind:ro" -v "$WORK/Procfile:/app/Procfile:ro" \
  -w /app debian:trixie-slim bash -c 'trap "" CHLD; exec undermind start' >/dev/null
docker start "$C" >/dev/null
assert_exit 3
