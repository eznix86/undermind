#!/bin/bash
source "$SUITE/lib/linux.sh"

boot_after 'httpd -p 3001 && exec undermind start --scale web=2' \
  'worker: echo port $PORT; echo web2 $UNDERMIND_PORT_WEB_2; exec sleep 100
web: echo port $PORT; exec sleep 100
mailer: echo port $PORT; exec sleep 100'
wait_log '\| port [0-9]+$' 10 4
wait_log "$(said worker.1 'web2 ')"
assert_eq "$(logged_values web.1 port)" 3000 "port of web.1"
assert_eq "$(logged_values web.2 port)" 3002 "port of web.2"
assert_eq "$(logged_values worker.1 port)" 3003 "port of worker.1"
assert_eq "$(logged_values mailer.1 port)" 3004 "port of mailer.1"
assert_eq "$(logged_values worker.1 web2)" 3002 "UNDERMIND_PORT_WEB_2"
um restart web.2
wait_log "$(said web.2 'port ')" 10 2
assert_eq "$(logged_values web.2 port | tail -n 1)" 3002 "port of web.2 after restart"
