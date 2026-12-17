#!/usr/bin/env bash
set -euo pipefail
trap 'printf "reset.sh failed at line %s\n" "$LINENO" >&2' ERR

# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

# Recreate containers only. Never remove the database volume or password.
[[ $# == 1 && ${1:-} == --recreate ]] || fail "Use --recreate to replace both containers. Container-local changes will be lost."
[[ -s "$HOME/.config/sis/$volume.password" ]] || fail "Missing database password file."
[[ $(docker volume inspect -f '{{index .Labels "sis.project"}}' "$volume") == "${label#*=}" ]] || fail "Unexpected volume owner."
if [[ $(container_state "$db_container") != missing ]]; then
    mounted=$(docker inspect -f '{{range .Mounts}}{{if eq .Destination "/var/lib/postgresql"}}{{.Name}}{{end}}{{end}}' "$db_container")
    [[ "$mounted" == "$volume" ]] || fail "Database volume mismatch."
fi
"$root/scripts/stop.sh"
for name in "$app_container" "$db_container"; do
    state=$(container_state "$name")
    [[ "$state" == missing ]] || docker rm "$name"
done
exec "$root/scripts/start.sh"
