#!/usr/bin/env bash
set -euo pipefail
trap 'printf "push.sh failed at line %s\n" "$LINENO" >&2' ERR

# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

# Publish only when explicitly requested, using an existing Docker Hub session.
[[ $# == 2 && $2 == --publish ]] || fail "Usage: push.sh username/repository:tag --publish"
[[ $1 =~ ^[a-z0-9][a-z0-9_-]*/[a-z0-9][a-z0-9_-]*:[A-Za-z0-9_][A-Za-z0-9_.-]{0,127}$ ]] || fail "Invalid Docker Hub image tag."
docker build -t "docker.io/$1" "$root"
docker push "docker.io/$1"
