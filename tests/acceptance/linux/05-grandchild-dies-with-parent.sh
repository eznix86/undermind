#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: exec sleep 100
helper: sleep 300 & echo grandchild $!; sleep 1' -- --can-die helper
wait_log "$(said helper.1 'grandchild ')"
grandchild=$(logged_values helper.1 grandchild)
alive "$grandchild" || fail "the grandchild is not running while its parent is"
wait_for 5 "the grandchild to die" gone "$grandchild"
assert_eq "$(state)" running "state after the helper exited"
