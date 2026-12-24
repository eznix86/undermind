#!/bin/bash
source "$SUITE/lib/linux.sh"

boot_after 'mkfifo /tmp/unread && exec 3<>/tmp/unread && exec undermind start --log raw >/tmp/unread' \
  'web: exec yes a-line-that-nobody-reads'

written() { box_sh 'awk "/^wchar/ { print \$2 }" /proc/$(pidof yes)/io'; }
writer_blocked() {
  local first
  first=$(written 2>/dev/null) || return 1
  sleep 0.5
  ((first > 0)) && [[ $(written) == "$first" ]]
}

wait_for 15 "the process to block on its full log pipe" writer_blocked
um status >/dev/null || fail "status does not answer while the log reader is blocked"
timed stop_box
assert_between_ms 0 3000 "docker stop"
assert_exit 0
