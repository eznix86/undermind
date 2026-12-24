#!/bin/bash
source "$SUITE/lib/linux.sh"

IMAGE=direct
avoid_minute_boundary 5
boot 'web: sleep 200
cleanup: echo scheduled-ran' -- --cron 'cleanup=* * * * *'
! in_box /bin/sh -c true >/dev/null 2>&1 || fail "the image has a shell"
wait_log "$(said cleanup scheduled-ran)" 65
stop_box
assert_exit 0
