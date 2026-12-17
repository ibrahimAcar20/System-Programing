#!/usr/bin/env bash
set -euo pipefail
trap 'printf "reset.sh failed at line %s\n" "$LINENO" >&2' ERR

# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

case "${1:-}" in
    --recreate)
        [[ $# == 1 ]] || fail "Unexpected arguments."
        "$root/scripts/stop.sh"
        exec "$root/scripts/start.sh"
        ;;
    --purge)
        [[ $# == 2 && $2 == "$volume" ]] || fail "Confirm permanent removal with the exact configured volume name."
        # A failed listing is a Docker error, not proof of an absent volume.
        volumes=$(docker volume ls --format '{{.Name}}')
        if ! grep -Fxq -- "$volume" <<< "$volumes"; then
            printf 'Volume %s is already absent.\n' "$volume"
            exit 0
        fi
        owner=$(docker volume inspect -f '{{.Name}} {{index .Labels "sis.project"}}' "$volume")
        [[ "$owner" == "$volume ${label#*=}" ]] || fail "Unexpected volume owner."
        "$root/scripts/stop.sh"
        docker volume rm "$volume"
        ;;
    *) fail "Use --recreate to keep data or --purge VOLUME to permanently erase project data." ;;
esac
