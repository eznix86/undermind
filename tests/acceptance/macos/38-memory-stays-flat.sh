#!/bin/bash
source "$SUITE/lib/macos.sh"

ROUNDS=150
NODE_MARGIN=20
KB_MARGIN=8

# The Blood runtime caches freed blocks behind encoded links, which leaks(1) reports as leaks.
BLOOD_RT_NOCACHE=1 mac_start 'web: echo $$ >>pids; while :; do echo tick; sleep 0.1; done
ok: echo ran
bad: echo ran; exit 3' --no-port --cron 'ok=0 0 1 1 *' --cron 'bad=0 0 1 1 *'

settled() {
  local table
  table=$(um status) || return 1
  grep -Eq '^ok +exited 0 ' <<<"$table" && grep -Eq '^bad +exited 3 ' <<<"$table"
}

accepted_ok=0
accepted_bad=0
restarts=0
round() {
  um run ok 2>>refused && accepted_ok=$((accepted_ok + 1))
  um run bad 2>>refused && accepted_bad=$((accepted_bad + 1))
  um status >/dev/null || fail "status failed during the load"
  assert_fails um run nope 2>>refused
}
restart_web() {
  um restart web || fail "restart web was refused"
  restarts=$((restarts + 1))
  wait_log '^undermind +\| web\.1 started' 10 $((restarts + 1))
}

measure() {
  local report
  report=$(leaks "$UM_PID" 2>&1) || true
  NODES=$(sed -nE 's/^Process [0-9]+: ([0-9]+) nodes malloced.*/\1/p' <<<"$report")
  KB=$(sed -nE 's/^Process [0-9]+: [0-9]+ nodes malloced for ([0-9]+) KB.*/\1/p' <<<"$report")
  LEAKS=$(sed -nE 's/^Process [0-9]+: ([0-9]+) leaks? for.*/\1/p' <<<"$report")
  [[ -n $NODES && -n $KB && -n $LEAKS ]] || fail "leaks could not inspect undermind: $report"
}

wait_log '^undermind +\| web\.1 started'
wait_log "$(said web.1 tick)"
round
restart_web
wait_for 10 "both jobs to end" settled
measure
nodes_before=$NODES
kb_before=$KB

for ((i = 1; i <= ROUNDS; i++)); do
  round
  ((i % 10)) || restart_web
done
wait_for 10 "both jobs to end" settled
measure

for job in ok bad; do
  accepted=accepted_$job
  ((${!accepted} >= ROUNDS * 2 / 3)) || fail "only ${!accepted} of $ROUNDS runs of $job were accepted"
  wait_log "^undermind +\\| $job started" 10 "${!accepted}"
done
grown="nodes $nodes_before -> $NODES, $kb_before -> $KB KB"
echo "$grown, leaks $LEAKS, runs ok=$accepted_ok bad=$accepted_bad, restarts $restarts"
((LEAKS == 0)) || fail "$LEAKS leaks after the load: $grown"
((NODES - nodes_before <= NODE_MARGIN)) ||
  fail "memory grew by more than $NODE_MARGIN nodes over $ROUNDS rounds: $grown"
((KB - kb_before <= KB_MARGIN)) ||
  fail "memory grew by more than $KB_MARGIN KB over $ROUNDS rounds: $grown"
