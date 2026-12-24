#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: (trap "" TERM; echo up; exec sleep 100) & exec sleep 100' -- --grace 1
wait_log "$(said web.1 up)"
timed stop_box
assert_between_ms 1000 3000 "docker stop"
assert_log 'web\.1 did not stop in time'
assert_exit 137
