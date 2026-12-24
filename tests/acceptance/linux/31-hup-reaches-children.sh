#!/bin/bash
source "$SUITE/lib/linux.sh"

procfile='web: trap "echo got-hup" HUP; echo up; while :; do sleep 0.1; done
worker: trap "echo got-hup" HUP; echo up; while :; do sleep 0.1; done'
boot "$procfile" --
wait_log '\| up$' 10 2
docker kill -s HUP "$C" >/dev/null
wait_log "$(said web.1 got-hup)"
wait_log "$(said worker.1 got-hup)"
assert_eq "$(state)" running "state after SIGHUP"
