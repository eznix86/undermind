#!/bin/bash
source "$SUITE/lib/macos.sh"

mac_start 'web: echo $$ >>pids; echo up; exec sleep 100
worker: echo $$ >>pids; echo up; exec sleep 100'
wait_log '\| up$' 10 2
stop() {
  kill -TERM "$UM_PID"
  assert_exit 0 5
}
timed stop
assert_between_ms 0 999 "the stop"
[[ ! -e s ]] || fail "the control socket was not removed"
