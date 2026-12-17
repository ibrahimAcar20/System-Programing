#!/usr/bin/env bash
set -euo pipefail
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
app_container=''
db_container=''
db_name=''
db_user=''
while IFS= read -r line || [[ -n "$line" ]]; do
    line=${line%$'\r'}
    case "$line" in
        DOCKER_NETWORK=*) network=${line#*=} ;;
        DB_VOLUME=*) volume=${line#*=} ;;
        APP_CONTAINER=*) app_container=${line#*=} ;;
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
[[ "$app_container" =~ $name_pattern && "$app_container" != "$db_container" ]] || fail "Invalid or conflicting APP_CONTAINER."
identifier='^[a-z_][a-z0-9_]{0,62}$'
[[ "$db_name" =~ $identifier ]] || fail "Missing or invalid POSTGRES_DB."
[[ "$db_user" =~ $identifier ]] || fail "Missing or invalid POSTGRES_USER."

command -v docker >/dev/null || fail "Docker CLI is missing."
docker info >/dev/null 2>&1 || fail "Cannot reach Docker. Check Docker Desktop."

# Reuse only resources created for this project.
label='sis.project=student-information-system'

# Resolve a full name before managing a container. Never act on ID prefixes.
container_state() {
    local info
    if ! info=$(docker container inspect -f '{{.Name}} {{index .Config.Labels "sis.project"}} {{.State.Status}}' "$1" 2>/dev/null); then
        docker info >/dev/null 2>&1 || fail "Docker unavailable."
        printf 'missing\n'
        return
    fi
    [[ "$info" == "/$1 ${label#*=} "* ]] || fail "Unexpected container owner or name: $1"
    printf '%s\n' "${info##* }"
}
