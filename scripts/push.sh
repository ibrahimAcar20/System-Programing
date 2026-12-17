#!/usr/bin/env bash
set -euo pipefail
trap 'printf "push.sh failed at line %s\n" "$LINENO" >&2' ERR

# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

# A dry run builds and checks the CLI without publishing anything.
if [[ $# == 1 && $1 == --check ]]; then
    image=sis-release:check
elif [[ $# == 2 && $2 == --publish ]]; then
    [[ $1 =~ ^[a-z0-9][a-z0-9_-]*/[a-z0-9][a-z0-9_-]*:v[0-9]+\.[0-9]+(\.[0-9]+)?$ ]] ||
        fail "Expected username/repository:vX.Y or vX.Y.Z"
    image="docker.io/$1"
    "$root/scripts/sis.sh" build
    "$root/scripts/sis.sh" test
else
    fail "Usage: push.sh --check | push.sh username/repository:vX.Y --publish"
fi

docker build --target runtime -t "$image" "$root"
docker run --rm --network none "$image" --help
if [[ $image != sis-release:check ]]; then
    docker push "$image"
    if [[ "$image" == *:v1.0 ]]; then
        docker tag "$image" "${image%:*}:latest"
        docker push "${image%:*}:latest"
    fi
fi
