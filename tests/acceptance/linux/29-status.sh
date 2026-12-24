#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: echo up; exec sleep 100
migrate: echo migrating; while [ ! -e /tmp/go ]; do sleep 0.1; done' -- --before migrate
wait_log "$(said migrate migrating)"
assert_fails um status >/dev/null
assert_fails um status --socket /tmp/nothing-listens.sock >/dev/null
in_box touch /tmp/go
wait_log "$(said web.1 up)"
wait_for 5 "a healthy status" um status
