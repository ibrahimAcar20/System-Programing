#!/usr/bin/env bash
set -euo pipefail
trap 'printf "start.sh failed at line %s\n" "$LINENO" >&2' ERR

# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

# Track IDs returned by create, never remove an existing resource by name.
# Keep persistent storage and its credential even when initialization fails.
new_app=''
new_db=''
new_network=''
cleanup_failed_start() {
    local result=$?
    trap - EXIT
    if (( result != 0 )); then
        for id in "$new_app" "$new_db"; do
            [[ -n "$id" ]] || continue
            docker stop -t 30 "$id" >/dev/null || true
            docker rm "$id" >/dev/null || printf 'Could not remove %s\n' "$id" >&2
        done
        if [[ -n "$new_network" ]]; then
            docker network rm "$new_network" >/dev/null || printf 'Could not remove network %s\n' "$new_network" >&2
        fi
    fi
    exit "$result"
}
trap cleanup_failed_start EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

app_state=$(container_state "$app_container")
db_state=$(container_state "$db_container")
if ! docker image inspect sis-dev:local >/dev/null 2>&1; then
    docker build --target development -t sis-dev:local "$root"
fi
if ! docker network inspect "$network" >/dev/null 2>&1; then
    new_network=$(docker network create --driver bridge --label "$label" "$network")
fi
network_info=$(docker network inspect -f '{{.Name}} {{.Driver}} {{index .Labels "sis.project"}}' "$network")
[[ "$network_info" == "$network bridge student-information-system" ]] ||
    fail "Network name conflict or incompatible driver."

if ! docker volume inspect "$volume" >/dev/null 2>&1; then
    docker volume create --driver local --label "$label" "$volume" >/dev/null
fi
volume_info=$(docker volume inspect -f '{{.Driver}} {{index .Labels "sis.project"}}' "$volume")
[[ "$volume_info" == "local student-information-system" ]] ||
    fail "Volume name conflict or incompatible driver."

printf 'SIS infrastructure ready: network=%s volume=%s\n' "$network" "$volume"

# Keep a stable, per-volume password outside the repository.
secret_dir="$HOME/.config/sis"
secret="$secret_dir/$volume.password"
if [[ "$db_state" != missing ]]; then
    data_mount=$(docker inspect -f '{{range .Mounts}}{{if eq .Destination "/var/lib/postgresql"}}{{.Name}}{{end}}{{end}}' "$db_container")
    key_mount=$(docker inspect -f '{{range .Mounts}}{{if and (eq .Destination "/run/secrets/sis_password") (not .RW)}}{{.Source}}{{end}}{{end}}' "$db_container")
    # Docker Desktop can prefix macOS bind paths with /host_mnt.
    [[ "$data_mount" == "$volume" && ( "$key_mount" == "$secret" || "$key_mount" == "/host_mnt$secret" ) ]] ||
        fail "Database mounts do not match the configuration."
    networks=$(docker inspect -f '{{range $name, $settings := .NetworkSettings.Networks}}{{println $name}}{{end}}' "$db_container")
    [[ "$networks" == "$network" ]] || fail "Database network does not match the configuration."
    [[ -f "$secret" && -s "$secret" && ! -L "$secret" ]] || fail "Restore the database password file before starting."
    if [[ $(docker inspect -f '{{.State.Running}}' "$db_container") != true ]]; then
        docker start "$db_container" >/dev/null
    fi
else
    umask 077
    mkdir -p "$secret_dir"
    if [[ ! -e "$secret" ]]; then
        (set -C; openssl rand -hex 32 > "$secret")
    fi
    [[ -f "$secret" && -s "$secret" && ! -L "$secret" ]] || fail "Invalid password file."
    new_db=$(docker create --name "$db_container" --label "$label" \
        --network "$network" \
        --mount "type=volume,src=$volume,dst=/var/lib/postgresql" \
        --mount "type=bind,src=$secret,dst=/run/secrets/sis_password,readonly" \
        -e POSTGRES_PASSWORD_FILE=/run/secrets/sis_password \
        -e POSTGRES_DB="$db_name" -e POSTGRES_USER="$db_user" \
        postgres:latest)
    docker start "$new_db" >/dev/null
fi

# TCP avoids the temporary Unix socket used during first-time initialization.
deadline=$((SECONDS + 60))
until docker exec "$db_container" pg_isready -q -h 127.0.0.1 -U "$db_user" -d "$db_name" -t 2; do
    (( SECONDS < deadline )) || fail "PostgreSQL readiness timed out."
    sleep 1
done

# pg_isready alone does not verify the login or the target database.
docker exec -e PGUSER="$db_user" -e PGDATABASE="$db_name" "$db_container" sh -ec '
    PGPASSWORD=$(cat /run/secrets/sis_password)
    export PGPASSWORD
    PGCONNECT_TIMEOUT=5 psql -X -w -h 127.0.0.1 -c "SELECT 1" >/dev/null
'
printf 'PostgreSQL ready: %s on %s\n' "$db_container" "$network"

# Keep the development environment available for docker exec until the CLI is built.
if [[ "$app_state" == missing ]]; then
    new_app=$(docker create --init --name "$app_container" --label "$label" --network "$network" \
        --mount "type=bind,src=$secret,dst=/run/secrets/sis_password,readonly" \
        -e PGHOST="$db_container" -e PGDATABASE="$db_name" -e PGUSER="$db_user" \
        -e PGCONNECT_TIMEOUT=5 sis-dev:local sleep infinity)
    docker start "$new_app" >/dev/null
else
    app_network=$(docker inspect -f '{{range $name, $settings := .NetworkSettings.Networks}}{{println $name}}{{end}}' "$app_container")
    [[ "$app_network" == "$network" ]] || fail "Unexpected application network."
    [[ "$app_state" == running ]] || docker start "$app_container" >/dev/null
fi
docker exec "$app_container" sh -ec '
    test "$PGHOST" = "$1" && test "$PGDATABASE" = "$2" && test "$PGUSER" = "$3" || exit 1
    test -s /run/secrets/sis_password
' sh "$db_container" "$db_name" "$db_user"
printf 'Development container ready: %s\n' "$app_container"

"$root/scripts/sis.sh" build
"$root/scripts/sis.sh" init
