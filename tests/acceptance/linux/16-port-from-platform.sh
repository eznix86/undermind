#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: echo port $PORT; exec sleep 100' -e PORT=8080 -- --scale web=2
wait_log '\| port [0-9]+$' 10 2
assert_eq "$(logged_values web.1 port)" 8080 "port of web.1"
assert_eq "$(logged_values web.2 port)" 8081 "port of web.2"
status=$(um status)
[[ $status == *8080* && $status == *8081* ]] || fail "status does not show the ports: $status"
