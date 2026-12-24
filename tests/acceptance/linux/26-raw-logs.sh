#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: echo hello; echo oops >&2; exec sleep 100' -- --log raw
wait_log '^hello$'
wait_log '^oops$'
logs
assert_eq "$(cat "$WORK/out")" hello "raw stdout"
grep -qx oops "$WORK/err" || fail "raw stderr lacks the unprefixed line"
