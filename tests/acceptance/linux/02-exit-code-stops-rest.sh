#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: sleep 1; exit 3
worker: exec sleep 100' --
assert_exit 3 5
assert_log "$(reported_exit web.1 3)"
