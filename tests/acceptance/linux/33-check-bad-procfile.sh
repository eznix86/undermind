#!/bin/bash
source "$SUITE/lib/linux.sh"

create '# comment
web: ./server
this line has no colon' -- check
docker start "$C" >/dev/null
assert_exit 2 5
assert_log 'line 3'

create 'web: echo started' -- check
docker start "$C" >/dev/null
assert_exit 0 5
assert_no_log "$(said web.1 started)"
