#!/bin/bash
source "$SUITE/lib/linux.sh"

boot_after 'undermind start & wait' 'web: echo up; exec sleep 100'
wait_log 'not running as PID 1, so orphaned processes cannot be reaped'
