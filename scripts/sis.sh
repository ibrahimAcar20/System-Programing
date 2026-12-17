#!/usr/bin/env bash
set -euo pipefail
trap 'printf "sis.sh failed at line %s\n" "$LINENO" >&2' ERR
# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
[[ $(container_state "$app_container") == running ]] || fail "Run ./scripts/start.sh first."

# The development container has its own filesystem. Send only tracked source types.
if [[ ${1:-} == build ]]; then
    cd "$root"
    COPYFILE_DISABLE=1 tar --no-xattrs -cf - CMakeLists.txt include/*.hpp src/*.cpp tests/*.cpp |
        docker exec -i "$app_container" sh -ec 'mkdir -p /tmp/sis-src; tar -xf - -C /tmp/sis-src'
    docker exec "$app_container" cmake -S /tmp/sis-src -B /tmp/sis-build
    docker exec "$app_container" cmake --build /tmp/sis-build -j2
    exit 0
fi
docker exec "$app_container" test -x /tmp/sis-build/sis || fail "Run ./scripts/sis.sh build first."
if [[ ${1:-} == test ]]; then
    exec docker exec "$app_container" ctest --test-dir /tmp/sis-build --output-on-failure --no-tests=error
fi
exec docker exec "$app_container" /tmp/sis-build/sis "$@"
