#!/bin/bash
source "$SUITE/lib/linux.sh"

procfile='web: echo started; exec sleep 100
worker: echo started; exec sleep 100'

refused() {
  assert_exit 1 5
  assert_no_log '\| started$'
}

boot_after 'httpd -p 9000 && exec undermind start' "$procfile" -e UNDERMIND_PORT_WEB=9000
refused
assert_log 'web\.1.*9000|9000.*web\.1'
assert_log 'in use'

boot "$procfile" -e UNDERMIND_PORT_WEB=9000 -e UNDERMIND_PORT_WORKER=9000 --
refused
assert_log 'web\.1.*worker\.1|worker\.1.*web\.1'
assert_log '9000'
