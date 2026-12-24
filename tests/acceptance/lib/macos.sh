# shellcheck shell=bash
source "$SUITE/lib/common.sh"

unset PORT
UM_PID=0
HELPERS=()
cd "$WORK"

finished() {
  local stat
  stat=$(ps -o stat= -p "$1" 2>/dev/null) || return 0
  [[ -z $stat || $stat == Z* ]]
}

cleanup() {
  local pid
  if (($1 != 0)) && [[ -e out ]]; then
    echo "--- last log lines"
    tail -n 30 out err | cut -c 1-200
  fi
  if ((UM_PID)); then
    kill -TERM "$UM_PID" 2>/dev/null
    for _ in 1 2 3 4 5 6 7 8 9 10; do
      finished "$UM_PID" && break
      sleep 0.2
    done
    kill -KILL "$UM_PID" 2>/dev/null
  fi
  if [[ -e pids ]]; then
    while read -r pid; do kill -KILL -- "-$pid" 2>/dev/null; done <pids
  fi
  for pid in ${HELPERS[@]+"${HELPERS[@]}"}; do kill "$pid" 2>/dev/null; done
}

# mac_start PROCFILE [START_FLAG...], with a socket relative to $WORK to stay under the path limit.
mac_start() {
  printf '%s\n' "$1" >Procfile
  shift
  env -i PATH="$PATH" HOME="$WORK" ${PORT:+"PORT=$PORT"} ${GREETING:+"GREETING=$GREETING"} \
    ${BLOOD_RT_NOCACHE:+"BLOOD_RT_NOCACHE=$BLOOD_RT_NOCACHE"} \
    "$UNDERMIND_MACOS" start --socket s "$@" >out 2>err &
  UM_PID=$!
}

um() { "$UNDERMIND_MACOS" "$@" --socket s; }

count_log() { cat out err | grep -Ec -- "$1" || true; }
assert_log() { (($(count_log "$1") > 0)) || fail "no log line matches: $1"; }

log_reaches() {
  local found over=false
  finished "$UM_PID" && over=true
  found=$(count_log "$1")
  ((found >= $2)) && return 0
  [[ $over == false ]] || fail "undermind exited before logging $2 of: $1"
  return 1
}

wait_log() { wait_for "${2:-10}" "${3:-1} log line(s) matching $1" log_reaches "$1" "${3:-1}"; }

logged_values() { grep -E -- "$(said "$1" "$2 ")" out | awk '{print $NF}'; }

assert_exit() {
  local status=0
  wait_for "${2:-10}" "undermind to exit" finished "$UM_PID"
  wait "$UM_PID" || status=$?
  UM_PID=0
  assert_eq "$status" "$1" "exit code of undermind"
}

free_port_base() {
  perl -MIO::Socket::INET -e '
    TRY: for (1 .. 200) {
      my $base = 20000 + int(rand(20000));
      for my $port ($base .. $base + 5) {
        for my $address ("0.0.0.0", "127.0.0.1") {
          IO::Socket::INET->new(LocalAddr => $address, LocalPort => $port, Listen => 1) or next TRY;
        }
      }
      print "$base\n";
      exit 0;
    }
    exit 1'
}

occupy_port() {
  perl -MIO::Socket::INET -e '
    my $server = IO::Socket::INET->new(LocalAddr => "0.0.0.0", LocalPort => $ARGV[0], Listen => 5) or die "bind: $!";
    $| = 1;
    print "ready\n";
    sleep 120' "$1" >listener &
  HELPERS+=("$!")
  wait_for 5 "a listener on port $1" grep -q ready listener
}
