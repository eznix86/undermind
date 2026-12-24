# shellcheck shell=bash
set -eEuo pipefail

WORK=$(mktemp -d "${TMPDIR:-/tmp}/um-case.XXXXXX")
ERROR=0
# bash 3.2 can report 0 to the EXIT trap after `set -e` stops the script.
trap 'ERROR=$?' ERR
trap 'status=$?; set +e; ((status)) || status=$ERROR; cleanup "$status" >&2; rm -rf "$WORK"' EXIT
trap 'exit 1' INT TERM HUP

now_ms() { perl -MTime::HiRes=time -e 'printf "%.0f\n", time * 1000'; }

fail() {
  echo "$*" >&2
  exit 1
}

wait_for() {
  local limit=$1 what=$2 end
  shift 2
  end=$(($(now_ms) + limit * 1000))
  until "$@"; do
    (($(now_ms) < end)) || fail "waited ${limit}s for $what"
    sleep 0.1
  done
}

timed() {
  local began
  began=$(now_ms)
  "$@"
  ELAPSED_MS=$(($(now_ms) - began))
}

assert_eq() {
  [[ $1 == "$2" ]] || fail "$3: expected '$2', got '$1'"
}

assert_between_ms() {
  ((ELAPSED_MS >= $1 && ELAPSED_MS <= $2)) || fail "$3 took ${ELAPSED_MS}ms, expected $1 to $2"
}

assert_fails() {
  local status=0
  "$@" || status=$?
  ((status != 0 && status != 126 && status != 127)) || fail "expected a refusal from: $* (status $status)"
}

# The pattern of one text-mode line: `said web.1 'up'`.
said() { printf '^%s +\\| %s' "${1//./\\.}" "$2"; }

# The pattern of an Undermind message that names a process and its exit code.
reported_exit() { printf '^undermind +\\|.*%s.*[^0-9.]%s([^0-9]|$)' "${1//./\\.}" "$2"; }

# Keeps a cron case from starting just before a minute boundary.
avoid_minute_boundary() {
  local second
  second=$((10#$(date +%S)))
  ((second <= 60 - $1)) || sleep $((61 - second))
}
