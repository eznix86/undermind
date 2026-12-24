#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: echo port $PORT; exec sleep 100
worker: echo port $PORT; exec sleep 100' -e UNDERMIND_PORT_WEB=3000 -e UNDERMIND_PORT_WORKER=3001 -- --scale web=2
wait_log '\| port [0-9]+$' 10 3
assert_eq "$(logged_values web.1 port)" 3000 "port of web.1"
assert_eq "$(logged_values web.2 port)" 3002 "port of web.2"
assert_eq "$(logged_values worker.1 port)" 3001 "port of worker.1"
