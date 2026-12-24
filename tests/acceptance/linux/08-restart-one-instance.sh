#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: echo pid $$; exec sleep 100
worker: echo pid $$; exec sleep 100' -- --scale worker=2
wait_log '\| pid [0-9]+$' 10 3
web=$(logged_values web.1 pid)
first=$(logged_values worker.1 pid)
second=$(logged_values worker.2 pid)
um restart worker.2
wait_log "$(said worker.2 'pid ')" 10 2
assert_eq "$(count_log "$(said web.1 'pid ')")" 1 "starts of web.1"
assert_eq "$(count_log "$(said worker.1 'pid ')")" 1 "starts of worker.1"
alive "$web" || fail "web.1 stopped"
alive "$first" || fail "worker.1 stopped"
wait_for 5 "the old worker.2 to be gone" gone "$second"
assert_eq "$(state)" running "state after the restart"
