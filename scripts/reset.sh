#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ -f .env ]]; then
    # shellcheck disable=SC1091
    source .env
fi

NETWORK_NAME=${NETWORK_NAME:-sis-network}
VOLUME_NAME=${VOLUME_NAME:-sis-data}
POSTGRES_CONTAINER=${POSTGRES_CONTAINER:-sis-postgres}
APP_CONTAINER=${APP_CONTAINER:-sis-app}

echo "WARNING: This will delete the database volume and all stored data."
read -r -p "Are you sure? Type YES to continue: " confirmation

if [[ "$confirmation" != "YES" ]]; then
    echo "Reset cancelled."
    exit 0
fi

docker rm -f "$APP_CONTAINER" "$POSTGRES_CONTAINER" >/dev/null 2>&1 || true

docker network rm "$NETWORK_NAME" >/dev/null 2>&1 || true

docker volume rm "$VOLUME_NAME" >/dev/null 2>&1 || true

echo "Reset completed. Containers, network and volume removed."
