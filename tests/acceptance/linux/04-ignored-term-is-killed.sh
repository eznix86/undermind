#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: trap "" TERM; echo up; while :; do sleep 1; done
worker: echo up; exec sleep 100' --
wait_log '\| up$' 10 2
timed stop_box
assert_between_ms 8000 9500 "docker stop"
assert_exit 137
