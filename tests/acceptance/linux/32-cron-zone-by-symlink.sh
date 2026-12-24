#!/bin/bash
source "$SUITE/lib/linux.sh"

IMAGE=zones
procfile='web: exec sleep 200
cleanup: echo ran-in-zone'
avoid_minute_boundary 5
# Kolkata is 5:30 ahead of UTC, so these hours never match if the zone is read as UTC.
hour=$((10#$(TZ=Asia/Kolkata date +%H)))
boot "$procfile" -- --cron "cleanup=* $hour,$(((hour + 1) % 24)) * * *" --cron-tz Test/Linked
linked=$C
boot "$procfile" -- --cron 'cleanup=0 3 * * *' --cron-tz Test/Missing
assert_exit 2 5
assert_log 'Test/Missing'
C=$linked
wait_log "$(said cleanup ran-in-zone)" 65
