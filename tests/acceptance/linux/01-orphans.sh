#!/bin/bash
source "$SUITE/lib/linux.sh"

procfile='web: echo up; while [ ! -e /tmp/finish ]; do sleep 0.1; done; exit 7
storm: i=0; while [ $i -lt 1000 ]; do (sleep 1 &); i=$((i+1)); done; echo stormed; exec sleep 100'
dying=
for n in $(seq 11 30); do
  procfile+=$'\n'"d$n: sleep 0.$((n % 10)); exit $n"
  dying+=d$n,
done

zombies() { box_sh "grep -l '^State:.*Z' /proc/[0-9]*/status 2>/dev/null | wc -l"; }
orphans_reaped() { (($(box_sh 'ls -d /proc/[0-9]* | wc -l') < 12)) && (($(zombies) == 0)); }

boot "$procfile" -- --can-die "${dying%,}"
wait_log "$(said storm.1 stormed)" 30
wait_for 15 "1000 orphans to be reaped" orphans_reaped
for n in $(seq 11 30); do
  wait_log "$(reported_exit "d$n" "$n")" 5
done
in_box touch /tmp/finish
assert_exit 7
