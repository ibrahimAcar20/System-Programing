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
    printf 'Using network and volume names from .env.example\n'
fi
[[ -f "$config" && -r "$config" ]] || fail "Cannot read configuration."

# Treat configuration as data. Never execute lines from .env.
network=''
volume=''
while IFS= read -r line || [[ -n "$line" ]]; do
    line=${line%$'\r'}
    case "$line" in
        DOCKER_NETWORK=*) network=${line#*=} ;;
        DB_VOLUME=*) volume=${line#*=} ;;
    esac
done < "$config"
unset line

name_pattern='^[a-zA-Z0-9][a-zA-Z0-9_.-]+$'
[[ "$network" =~ $name_pattern ]] || fail "Missing or invalid DOCKER_NETWORK."
[[ "$volume" =~ $name_pattern ]] || fail "Missing or invalid DB_VOLUME."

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
