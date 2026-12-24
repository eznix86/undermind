#!/bin/bash
source "$SUITE/lib/macos.sh"

base=$(free_port_base)
PORT=$base mac_start 'web: echo $$ >>pids; echo port $PORT; exec sleep 100' --scale web=2
wait_log '\| port [0-9]+$' 10 2
assert_eq "$(logged_values web.2 port)" $((base + 1)) "port of web.2"
um restart web.2
wait_log "$(said web.2 'port ')" 10 2
assert_eq "$(logged_values web.2 port | tail -n 1)" $((base + 1)) "port of web.2 after restart"
assert_eq "$(count_log "$(said web.1 'port ')")" 1 "starts of web.1"
