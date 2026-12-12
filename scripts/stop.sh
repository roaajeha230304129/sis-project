#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ -f .env ]]; then
    # shellcheck disable=SC1091
    source .env
fi

NETWORK_NAME=${NETWORK_NAME:-sis-network}
POSTGRES_CONTAINER=${POSTGRES_CONTAINER:-sis-postgres}
APP_CONTAINER=${APP_CONTAINER:-sis-app}

echo "Stopping application and PostgreSQL containers..."

docker rm -f "$APP_CONTAINER" "$POSTGRES_CONTAINER" >/dev/null 2>&1 || true

docker network rm "$NETWORK_NAME" >/dev/null 2>&1 || true

echo "Containers and network removed."
echo "Database volume has been preserved."
