#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
[ -f .env ] && source .env

NETWORK_NAME=${NETWORK_NAME:-sis-network}
VOLUME_NAME=${VOLUME_NAME:-sis-data}
POSTGRES_CONTAINER=${POSTGRES_CONTAINER:-sis-postgres}
APP_CONTAINER=${APP_CONTAINER:-sis-app}
APP_IMAGE=${APP_IMAGE:-sis-project-app:latest}

trap 'echo "[start.sh] Error occurred!" >&2' ERR

echo "[1/6] Docker network check: $NETWORK_NAME"
docker network inspect "$NETWORK_NAME" >/dev/null 2>&1 || docker network create "$NETWORK_NAME"

echo "[2/6] Docker volume check: $VOLUME_NAME"
docker volume inspect "$VOLUME_NAME" >/dev/null 2>&1 || docker volume create "$VOLUME_NAME"

echo "[3/6] Starting PostgreSQL container..."
docker rm -f "$POSTGRES_CONTAINER" >/dev/null 2>&1 || true
docker run -d --name "$POSTGRES_CONTAINER" \
  --network "$NETWORK_NAME" \
  -e POSTGRES_USER="$POSTGRES_USER" \
  -e POSTGRES_PASSWORD="$POSTGRES_PASSWORD" \
  -e POSTGRES_DB="$POSTGRES_DB" \
  -v "$VOLUME_NAME":/var/lib/postgresql/data \
  postgres:16-alpine >/dev/null

echo "[4/6] Waiting for database readiness (pg_isready)..."
until docker exec "$POSTGRES_CONTAINER" pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB" >/dev/null 2>&1; do
  sleep 2
done
echo "    PostgreSQL is ready!"

echo "[5/6] Building C++ application image: $APP_IMAGE"
docker build -q -t "$APP_IMAGE" .

echo "[6/6] Running application container..."
exec docker run -it --rm --name "$APP_CONTAINER" \
  --network "$NETWORK_NAME" \
  -e POSTGRES_HOST="$POSTGRES_HOST" \
  -e POSTGRES_PORT="$POSTGRES_PORT" \
  -e POSTGRES_USER="$POSTGRES_USER" \
  -e POSTGRES_PASSWORD="$POSTGRES_PASSWORD" \
  -e POSTGRES_DB="$POSTGRES_DB" \
  "$APP_IMAGE"
