#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: true
worker: exec sleep 100' --
assert_exit 1 5
for hint in --cron --before --can-die; do
  assert_log "^undermind +\\|.*$hint"
done
