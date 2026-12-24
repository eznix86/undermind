#!/bin/bash
source "$SUITE/lib/macos.sh"

base=$(free_port_base)
occupy_port $((base + 1))
PORT=$base mac_start 'web: echo $$ >>pids; echo port $PORT; exec sleep 100' --scale web=2
wait_log '\| port [0-9]+$' 10 2
assert_eq "$(logged_values web.1 port)" "$base" "port of web.1"
assert_eq "$(logged_values web.2 port)" $((base + 2)) "port of web.2"
