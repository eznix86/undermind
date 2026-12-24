#!/bin/bash
source "$SUITE/lib/linux.sh"

create 'web: /bin/sh server.sh | cat' -- start
printf '%s\n' 'trap "sleep 2; echo finished cleanly >&2; exit 0" TERM' 'echo up >&2' \
  'while :; do sleep 0.1; done' >"$APP/server.sh"
docker start "$C" >/dev/null
wait_log "$(said web.1 up)"
timed stop_box
assert_between_ms 2000 4000 "docker stop"
assert_log "$(said web.1 'finished cleanly')"
assert_exit 0
