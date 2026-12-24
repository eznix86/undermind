#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: exec sleep 100
extra: exit 3' -- --can-die extra
wait_log "$(reported_exit extra.1 3)"
sleep 1
assert_eq "$(state)" running "state after a --can-die exit"
um status >/dev/null || fail "status is unhealthy after a --can-die exit"
