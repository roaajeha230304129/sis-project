#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
[ -f .env ] && source .env
NETWORK_NAME=${NETWORK_NAME:-sis-network}
POSTGRES_CONTAINER=${POSTGRES_CONTAINER:-sis-postgres}
APP_CONTAINER=${APP_CONTAINER:-sis-app}
docker rm -f "$APP_CONTAINER" "$POSTGRES_CONTAINER" >/dev/null 2>&1 || true
docker network rm "$NETWORK_NAME" >/dev/null 2>&1 || true
echo "stop.sh done: containers and network removed (volume preserved)."
