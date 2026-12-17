#!/usr/bin/env bash
set -euo pipefail
trap 'printf "reset.sh failed at line %s\n" "$LINENO" >&2' ERR

# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

# Recreate containers only. Never remove the database volume or password.
[[ $# == 1 && ${1:-} == --recreate ]] || fail "Use --recreate to replace both containers. Container-local changes will be lost."
secret="$HOME/.config/sis/$volume.password"
[[ -f "$secret" && -s "$secret" && ! -L "$secret" ]] || fail "Invalid database password file."
[[ $(docker network inspect -f '{{.Driver}} {{index .Labels "sis.project"}}' "$network") == "bridge ${label#*=}" ]] ||
    fail "Unexpected network driver or owner."
[[ $(docker volume inspect -f '{{index .Labels "sis.project"}}' "$volume") == "${label#*=}" ]] || fail "Unexpected volume owner."
# A second SIS installation can have the same project label. Validate both
# containers before stopping either and remove only the IDs we inspected.
ids=()
for name in "$app_container" "$db_container"; do
    state=$(container_state "$name")
    [[ "$state" != missing ]] || continue
    id=$(docker container inspect -f '{{.Id}}' "$name")
    networks=$(docker inspect -f '{{range $n, $v := .NetworkSettings.Networks}}{{println $n}}{{end}}' "$id")
    [[ "$networks" == "$network" ]] || fail "Wrong network for $name."
    mount=$(docker inspect -f '{{range .Mounts}}{{if and (eq .Destination "/run/secrets/sis_password") (not .RW)}}{{.Source}}{{end}}{{end}}' "$id")
    [[ "$mount" == "$secret" || "$mount" == "/host_mnt$secret" ]] || fail "Wrong password mount for $name."
    mounted=$(docker inspect -f '{{range .Mounts}}{{if eq .Destination "/var/lib/postgresql"}}{{.Name}}{{end}}{{end}}' "$id")
    if [[ "$name" == "$db_container" ]]; then
        [[ "$mounted" == "$volume" ]] || fail "Database volume mismatch."
    else
        [[ -z "$mounted" ]] || fail "Application name points to a database."
    fi
    ids+=("$id")
done
if (( ${#ids[@]} )); then
    "$root/scripts/stop.sh"
    docker rm "${ids[@]}"
fi
exec "$root/scripts/start.sh"
