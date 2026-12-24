#!/bin/bash
source "$SUITE/lib/linux.sh"

boot 'web: echo up; exec sleep 100
worker: exec sleep 100
yearly: true' -- --cron "yearly=0 3 1 1 *"
wait_log "$(said web.1 up)"
sleep 1

# Nanoseconds on CPU of every thread of PID 1, then the uptime in seconds.
sample() { box_sh 'cat /proc/1/task/*/schedstat | awk "{ ns += \$1 } END { printf \"%.0f \", ns }"; cut -d" " -f1 /proc/uptime'; }

read -r cpu_before up_before <<<"$(sample)"
sleep 10
read -r cpu_after up_after <<<"$(sample)"
((cpu_before > 0)) || fail "the kernel reports no CPU time for PID 1"
awk -v cpu=$((cpu_after - cpu_before)) -v seconds="$(awk "BEGIN { print $up_after - $up_before }")" 'BEGIN {
  percent = cpu / (seconds * 1e9) * 100
  printf "idle CPU: %.3f%% of one core over %.1fs\n", percent, seconds
  exit !(seconds >= 10 && percent < 0.5)
}' || fail "idle CPU is not under 0.5% of one core"
