#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: echo to-out; echo to-err >&2; exec sleep 100' --
wait_log "$(said web.1 to-out)"
wait_log "$(said web.1 to-err)"
logs
grep -q 'to-out' "$WORK/out" || fail "stdout line is not on stdout"
grep -q 'to-err' "$WORK/err" || fail "stderr line is not on stderr"
! grep -q 'to-err' "$WORK/out" || fail "stderr line leaked to stdout"
! grep -q 'to-out' "$WORK/err" || fail "stdout line leaked to stderr"
