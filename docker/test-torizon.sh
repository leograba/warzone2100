#!/usr/bin/env bash
set -euo pipefail

compose=(docker compose --project-name "warzone-smoke-$$"
    -f docker-compose.yml -f docker/torizon-headless.yml)
cleanup() {
    "${compose[@]}" logs --no-color || true
    "${compose[@]}" down --volumes || true
}
trap cleanup EXIT

"${compose[@]}" up --detach --no-build --wait --wait-timeout 90
for attempt in {1..60}; do
    logs=$("${compose[@]}" logs --no-color warzone2100)
    if [[ "$logs" == *"Entering main loop"* ]] &&
        [[ -n "$("${compose[@]}" ps --status running -q warzone2100)" ]]; then
        exit 0
    fi
    if [[ -z "$("${compose[@]}" ps --status running -q warzone2100)" ]]; then
        break
    fi
    sleep 2
done
echo "Warzone 2100 did not reach its main loop." >&2
exit 1
