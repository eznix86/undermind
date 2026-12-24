#!/bin/bash
source "$SUITE/lib/macos.sh"

mac_start 'web: sleep 1; exit 3
worker: echo $$ >>pids; exec sleep 100'
assert_exit 3 5
assert_log "$(reported_exit web.1 3)"
