#!/bin/bash
source "$SUITE/lib/macos.sh"

mac_start 'web: echo $$ >>pids; (trap "" TERM; echo up; exec sleep 30) & exec sleep 30' --grace 1
wait_log "$(said web.1 up)"
stop() {
  kill -TERM "$UM_PID"
  assert_exit 137 5
}
timed stop
assert_between_ms 1000 2500 "the stop"
assert_log 'web\.1 did not stop in time'
