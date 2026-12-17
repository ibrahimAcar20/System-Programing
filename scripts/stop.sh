#!/usr/bin/env bash
set -euo pipefail
trap 'printf "stop.sh failed at line %s\n" "$LINENO" >&2' ERR

# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

secret="$HOME/.config/sis/$volume.password"
net_id=''
if docker network inspect "$network" >/dev/null 2>&1; then
    net_id=$(docker network inspect -f '{{.Id}}' "$network")
    [[ $(docker network inspect -f '{{.Name}} {{.Driver}} {{index .Labels "sis.project"}}' "$net_id") == "$network bridge ${label#*=}" ]] ||
        fail "Unexpected network name, driver or owner."
fi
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
    [[ -n "$net_id" && -s "$secret" && ! -L "$secret" ]] || fail "Check network and password file."
    docker stop -t 30 "${ids[@]}"
    docker rm "${ids[@]}"
fi
if [[ -n "$net_id" ]]; then
    docker network rm "$net_id"
fi
