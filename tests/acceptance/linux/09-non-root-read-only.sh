#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: echo uid $(id -u); exec sleep 100
worker: echo pid $$; exec sleep 100
cleanup: echo cleaned' --read-only --tmpfs /tmp --user 12345:12345 -- --cron 'cleanup=0 3 * * *'
wait_log "$(said web.1 'uid 12345')"
wait_log "$(said worker.1 'pid ')"
um status >/dev/null
um run cleanup
wait_log "$(said cleanup cleaned)"
um restart worker
wait_log "$(said worker.1 'pid ')" 10 2
stop_box
assert_exit 0
