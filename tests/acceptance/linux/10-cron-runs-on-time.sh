#!/bin/bash
source "$SUITE/lib/linux.sh"

procfile='web: echo up; exec sleep 200
cleanup: echo ran at $(date +%S); exit 5'
avoid_minute_boundary 10
boot "$procfile" -- --cron 'cleanup=* * * * *'
scheduled=$C
boot "$procfile" -- --cron 'cleanup=* * * * *' --no-cron
held=$C
C=$scheduled
wait_log "$(said web.1 up)"
wait_log "$(said web.1 up)" 10 1 "$held"
sleep 1
assert_no_log "$(said cleanup '')"
wait_log "$(said cleanup 'ran at 0[0-2]$')" 65
wait_log "$(reported_exit cleanup 5)"
sleep 2
assert_eq "$(state)" running "state after the job failed"
um status >/dev/null || fail "status is unhealthy after a job failed"
assert_no_log "$(said cleanup '')" "$held"
assert_eq "$(state "$held")" running "state with --no-cron"
