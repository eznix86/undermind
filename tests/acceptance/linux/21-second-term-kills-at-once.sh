#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: trap "echo got-term" TERM; echo up; while :; do sleep 0.1; done' -- --grace 60
wait_log "$(said web.1 up)"
docker kill -s TERM "$C" >/dev/null
wait_log "$(said web.1 got-term)"
again() {
  docker kill -s TERM "$C" >/dev/null
  assert_exit 137 5
}
timed again
assert_between_ms 0 2000 "the stop after the second SIGTERM"
