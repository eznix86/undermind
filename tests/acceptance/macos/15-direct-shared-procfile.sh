#!/bin/bash
source "$SUITE/lib/macos.sh"

GREETING='hello world' mac_start "$(cat "$SUITE/fixtures/direct.Procfile")" --shell none --can-die show,assign
assert_exit 0
for line in '\[single \$GREETING\]' '\[double hello world\]' '\[x y\]' '\[unset:\]'; do
  assert_log "$(said show.1 "$line\$")"
done
assert_eq "$(count_log "$(said show.1 '\[hello world\]$')")" 2 "unsplit expansions"
assert_log "$(said assign.1 'debug$')"
