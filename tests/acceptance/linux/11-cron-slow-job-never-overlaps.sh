#!/bin/bash
source "$SUITE/lib/linux.sh"

avoid_minute_boundary 10
boot 'web: exec sleep 300
cleanup: echo start; exec sleep 300' -- --cron 'cleanup=* * * * *'
wait_for 10 "the control socket" um status
um run cleanup
wait_log "$(said cleanup start)"
wait_log '^undermind +\|.*cleanup.*[Ss]kip' 65
assert_eq "$(count_log "$(said cleanup start)")" 1 "starts of the slow job"
stop_box
assert_exit 0
