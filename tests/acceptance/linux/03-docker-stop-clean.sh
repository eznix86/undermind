#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: echo up; exec sleep 100
worker: echo up; exec sleep 100' --
wait_log '\| up$' 10 2
timed stop_box
assert_between_ms 0 999 "docker stop"
assert_exit 0
