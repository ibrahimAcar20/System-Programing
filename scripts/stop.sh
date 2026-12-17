#!/usr/bin/env bash
set -euo pipefail
trap 'printf "stop.sh failed at line %s\n" "$LINENO" >&2' ERR

# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

app_state=$(container_state "$app_container")
db_state=$(container_state "$db_container")
stop_container() {
    case "$2" in
        missing|exited|created) printf '%s: %s\n' "$1" "$2" ;;
        running) docker stop -t 30 "$1" ;;
        *) fail "Unexpected state for $1: $2" ;;
    esac
}
stop_container "$app_container" "$app_state"
stop_container "$db_container" "$db_state"
