#!/usr/bin/env bash
set -euo pipefail
trap 'printf "start.sh failed at line %s\n" "$LINENO" >&2' ERR

fail() {
    printf 'Error: %s\n' "$1" >&2
    exit 1
}

# Resolve paths relative to this script, even when called from another directory.
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
config="$root/.env"
if [[ ! -e "$config" ]]; then
    config="$root/.env.example"
    printf 'Using non-secret settings from .env.example\n'
fi
[[ -f "$config" && -r "$config" ]] || fail "Cannot read configuration."

# Treat configuration as data. Never execute lines from .env.
network=''
volume=''
db_container=''
db_name=''
db_user=''
while IFS= read -r line || [[ -n "$line" ]]; do
    line=${line%$'\r'}
    case "$line" in
        DOCKER_NETWORK=*) network=${line#*=} ;;
        DB_VOLUME=*) volume=${line#*=} ;;
        DB_CONTAINER=*) db_container=${line#*=} ;;
        POSTGRES_DB=*) db_name=${line#*=} ;;
        POSTGRES_USER=*) db_user=${line#*=} ;;
        POSTGRES_PASSWORD=?*) fail "Keep passwords out of project files." ;;
    esac
done < "$config"
unset line

name_pattern='^[a-zA-Z0-9][a-zA-Z0-9_.-]+$'
[[ "$network" =~ $name_pattern ]] || fail "Missing or invalid DOCKER_NETWORK."
[[ "$volume" =~ $name_pattern ]] || fail "Missing or invalid DB_VOLUME."
[[ "$db_container" =~ $name_pattern ]] || fail "Missing or invalid DB_CONTAINER."
identifier='^[a-z_][a-z0-9_]{0,62}$'
[[ "$db_name" =~ $identifier ]] || fail "Missing or invalid POSTGRES_DB."
[[ "$db_user" =~ $identifier ]] || fail "Missing or invalid POSTGRES_USER."

command -v docker >/dev/null || fail "Docker CLI is missing."
docker info >/dev/null 2>&1 || fail "Cannot reach Docker. Check Docker Desktop."

# Reuse only resources created for this project.
label='sis.project=student-information-system'
if ! docker network inspect "$network" >/dev/null 2>&1; then
    docker network create --driver bridge --label "$label" "$network" >/dev/null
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
if docker container inspect "$db_container" >/dev/null 2>&1; then
    owner=$(docker inspect -f '{{index .Config.Labels "sis.project"}}' "$db_container")
    [[ "$owner" == student-information-system ]] || fail "Container name already in use."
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
    docker run -d --name "$db_container" --label "$label" \
        --network "$network" \
        --mount "type=volume,src=$volume,dst=/var/lib/postgresql" \
        --mount "type=bind,src=$secret,dst=/run/secrets/sis_password,readonly" \
        -e POSTGRES_PASSWORD_FILE=/run/secrets/sis_password \
        -e POSTGRES_DB="$db_name" -e POSTGRES_USER="$db_user" \
        postgres:latest >/dev/null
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
