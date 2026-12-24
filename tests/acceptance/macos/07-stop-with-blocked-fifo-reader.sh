#!/bin/bash
source "$SUITE/lib/macos.sh"

mkfifo unread
exec 3<>unread
printf '%s\n' 'web: echo $$ >>pids; exec perl -e '\''open my $n, ">>", "written" or die; $n->autoflush; while (1) { syswrite STDOUT, "a-line-that-nobody-reads\n"; print $n "." }'\' >Procfile
env -i PATH="$PATH" HOME="$WORK" "$UNDERMIND_MACOS" start --socket s --log raw >unread 2>err 3>&- &
UM_PID=$!

written() { wc -c <written | tr -d ' '; }
writer_blocked() {
  local first
  [[ -s written ]] || return 1
  first=$(written)
  sleep 0.5
  [[ $(written) == "$first" ]]
}

wait_for 15 "the process to block on its full log pipe" writer_blocked
cpu_centiseconds() { ps -o time= -p "$UM_PID" | awk -F '[:.]' '{ print ($1 * 60 + $2) * 100 + $3 }'; }
before=$(cpu_centiseconds)
sleep 4
spent=$(($(cpu_centiseconds) - before))
((spent < 20)) || fail "undermind used ${spent}0ms of CPU in 4s while the reader is blocked, over 5%"

answered() { perl -e 'alarm 3; exec @ARGV or die' "$UNDERMIND_MACOS" status --socket s >/dev/null; }
answered || fail "status does not answer while the log reader is blocked"
stop() {
  kill -TERM "$UM_PID"
  assert_exit 0 5
}
timed stop
assert_between_ms 0 1999 "the stop"
