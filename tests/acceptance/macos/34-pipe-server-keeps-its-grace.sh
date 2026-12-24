#!/bin/bash
source "$SUITE/lib/macos.sh"

printf '%s\n' 'trap "sleep 2; echo finished cleanly >&2; exit 0" TERM' 'echo up >&2' \
  'while :; do sleep 0.1; done' >server.sh
mac_start 'web: echo $$ >>pids; /bin/sh server.sh | cat'
wait_log "$(said web.1 up)"
stop() {
  kill -TERM "$UM_PID"
  assert_exit 0 6
}
timed stop
assert_between_ms 2000 3500 "the stop"
assert_log "$(said web.1 'finished cleanly')"
