#!/bin/bash
source "$SUITE/lib/linux.sh"

IMAGE=direct
boot 'web: /bin/true && /bin/false' --
assert_exit 2 5
assert_log '&&'

IMAGE=shell
boot 'web: cat log > out' -- --shell none
assert_exit 2 5
assert_log '>'

create 'web: echo a && echo b' -- check --shell none
docker start "$C" >/dev/null
assert_exit 2 5
assert_log '&&'
