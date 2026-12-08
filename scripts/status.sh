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

echo "========== SIS PROJECT STATUS =========="

echo
echo "Containers:"
docker ps -a \
    --filter "name=^/${POSTGRES_CONTAINER}$" \
    --filter "name=^/${APP_CONTAINER}$" \
    --format "table {{.Names}}\t{{.Status}}\t{{.Image}}"

echo
echo "Network:"
docker network inspect "$NETWORK_NAME" \
    --format '{{.Name}} exists - {{len .Containers}} container(s) attached' \
    2>/dev/null || echo "$NETWORK_NAME does not exist."

echo
echo "Volume:"
docker volume inspect "$VOLUME_NAME" \
    --format '{{.Name}} exists' \
    2>/dev/null || echo "$VOLUME_NAME does not exist."

echo
echo "Application image:"
docker image inspect "${APP_IMAGE:-sis-project-app:latest}" \
    --format '{{.RepoTags}}' \
    2>/dev/null || echo "Application image not found."

echo
echo "========================================"
