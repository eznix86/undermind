#!/bin/bash
source "$SUITE/lib/linux.sh"

IMAGE=direct
boot "$(cat "$SUITE/fixtures/direct.Procfile")" -e 'GREETING=hello world' -- --can-die show,assign
assert_exit 0
for line in '\[single \$GREETING\]' '\[double hello world\]' '\[x y\]' '\[unset:\]'; do
  assert_log "$(said show.1 "$line\$")"
done
assert_eq "$(count_log "$(said show.1 '\[hello world\]$')")" 2 "unsplit expansions"
assert_log "$(said assign.1 'debug$')"
