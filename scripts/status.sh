#!/usr/bin/env bash
set -euo pipefail
trap 'printf "status.sh failed at line %s\n" "$LINENO" >&2' ERR

# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

ok=0
for name in "$db_container" "$app_container"; do
    state=$(container_state "$name")
    printf '%s: %s\n' "$name" "$state"
    [[ "$state" == running ]] || ok=1
done
if [[ "$ok" == 0 ]]; then
    docker exec "$db_container" pg_isready -h 127.0.0.1 -U "$db_user" -d "$db_name" -t 3
fi
docker network inspect -f 'network={{.Name}} driver={{.Driver}}' "$network" || ok=1
docker volume inspect -f 'volume={{.Name}} driver={{.Driver}}' "$volume" || ok=1
exit "$ok"
