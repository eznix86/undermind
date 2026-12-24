#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: echo web-ran; exec sleep 100
migrate: exit 4' -- --before migrate
assert_exit 4 5
assert_no_log 'web-ran$'
