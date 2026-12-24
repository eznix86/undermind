#!/bin/bash
source "$SUITE/lib/linux.sh"

IMAGE=health
boot 'web: sleep 100' --health-interval=1s --
healthy() { [[ $(docker inspect -f '{{.State.Health.Status}}' "$C") == healthy ]]; }
wait_for 15 "the health check to pass" healthy
