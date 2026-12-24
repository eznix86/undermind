#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: exec sleep 100
cleanup: echo job-ran; exec sleep 100' -- --cron 'cleanup=0 3 * * *' --no-cron
wait_for 10 "the control socket" um status
um run cleanup
wait_log "$(said cleanup job-ran)"
assert_fails um run cleanup >"$WORK/refusal" 2>&1
grep -qi running "$WORK/refusal" || fail "the refusal does not say the job is running: $(cat "$WORK/refusal")"
assert_eq "$(count_log "$(said cleanup job-ran)")" 1 "starts of the job"
