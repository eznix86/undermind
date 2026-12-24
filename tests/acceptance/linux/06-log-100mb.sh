#!/bin/bash
source "$SUITE/lib/linux.sh"

create 'a: exec /bin/sh /app/lines.sh a
b: exec /bin/sh /app/lines.sh b' --log-driver none -- start --can-die a,b
cat >"$APP/lines.sh" <<'SCRIPT'
exec awk -v name="$1" 'BEGIN { pad = sprintf("%087d", 0); for (i = 1; i <= 1000000; i++) printf "%s %09d %s\n", name, i, pad }'
SCRIPT

whole_and_ordered() {
  perl -e '
    my %seen = (a => 0, b => 0);
    while (<STDIN>) {
      /^([ab])\.1 +\| \1 (\d{9}) 0{87}\n\z/ or die "broken line $.: ", substr($_, 0, 200), "\n";
      $2 == ++$seen{$1} or die "$1: expected line $seen{$1}, got $2\n";
    }
    for (qw(a b)) { $seen{$_} == 1000000 or die "$_: $seen{$_} of 1000000 lines arrived\n" }'
}

docker start -a "$C" 2>"$WORK/err" | whole_and_ordered || fail "output of the two processes is damaged"
assert_exit 0
