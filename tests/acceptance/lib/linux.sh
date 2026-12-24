# shellcheck shell=bash
source "$SUITE/lib/common.sh"

IMAGE=shell
CONTAINERS=()

cleanup() {
  local name
  for name in ${CONTAINERS[@]+"${CONTAINERS[@]}"}; do
    if (($1 != 0)); then
      echo "--- $name ($(state "$name")), last log lines"
      docker logs --tail 30 "$name" 2>&1 | cut -c 1-200
    fi
    docker rm -f -v "$name" >/dev/null 2>&1
  done
}

# create PROCFILE [DOCKER_OPTION...] -- [UNDERMIND_ARGUMENT...], naming the container in $C
create() {
  local procfile=$1 options=()
  shift
  while [[ $1 != -- ]]; do
    options+=("$1")
    shift
  done
  shift
  C=undermind-accept-$RUN_ID-$CASE_NAME-${#CONTAINERS[@]}
  APP=$WORK/app${#CONTAINERS[@]}
  mkdir "$APP"
  chmod 755 "$WORK" "$APP"
  printf '%s\n' "$procfile" >"$APP/Procfile"
  CONTAINERS+=("$C")
  docker create --name "$C" -v "$APP:/app:ro" ${options[@]+"${options[@]}"} "undermind-accept-$IMAGE" "$@" >/dev/null
}

# boot PROCFILE [DOCKER_OPTION...] -- [START_FLAG...]
boot() {
  local before=()
  while [[ $1 != -- ]]; do
    before+=("$1")
    shift
  done
  shift
  create "${before[@]}" -- start "$@"
  docker start "$C" >/dev/null
}

# Starts undermind from a shell script that prepares the container, keeping it PID 1.
boot_after() {
  local script=$1 procfile=$2
  shift 2
  create "$procfile" --entrypoint /bin/sh "$@" -- -c "$script"
  docker start "$C" >/dev/null
}

state() { docker inspect -f '{{.State.Status}}' "${1:-$C}"; }
exited() { [[ $(state "${1:-$C}") == exited ]]; }

logs() { docker logs "${1:-$C}" >"$WORK/out" 2>"$WORK/err"; }

count_log() {
  logs "${2:-$C}"
  cat "$WORK/out" "$WORK/err" | grep -Ec -- "$1" || true
}

assert_log() { (($(count_log "$1" "${2:-$C}") > 0)) || fail "no log line matches: $1"; }
assert_no_log() { (($(count_log "$1" "${2:-$C}") == 0)) || fail "unwanted log line matches: $1"; }

log_reaches() {
  local found over=false
  exited "$3" && over=true
  found=$(count_log "$1" "$3")
  ((found >= $2)) && return 0
  [[ $over == false ]] || fail "$3 exited before logging $2 of: $1"
  return 1
}

# wait_log PATTERN [SECONDS] [COUNT] [CONTAINER]
wait_log() { wait_for "${2:-10}" "${3:-1} log line(s) matching $1" log_reaches "$1" "${3:-1}" "${4:-$C}"; }

# The last word of each line that `said` matches.
logged_values() {
  logs "$C"
  cat "$WORK/out" | grep -E -- "$(said "$1" "$2 ")" | awk '{print $NF}'
}

in_box() { docker exec "$C" "$@"; }
box_sh() { docker exec "$C" /bin/sh -c "$1"; }
um() { docker exec "$C" undermind "$@"; }
alive() { box_sh "kill -0 $1" 2>/dev/null; }
gone() { ! alive "$1"; }

assert_exit() {
  wait_for "${2:-10}" "$C to exit" exited
  assert_eq "$(docker inspect -f '{{.State.ExitCode}}' "$C")" "$1" "exit code of the container"
}

# The long Docker timeout makes sure that any kill comes from Undermind.
stop_box() { docker stop -t 20 "$C" >/dev/null; }
