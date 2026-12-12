#!/usr/bin/env bash
set -Eeuo pipefail

cd "$(dirname "$0")/.."

if [[ ! -f .env ]]; then
  echo "Error: .env file not found. Copy .env.example to .env and configure it." >&2
  exit 1
fi

set -a
# shellcheck disable=SC1091
source .env
set +a

NETWORK_NAME=${NETWORK_NAME:-sis-network}
VOLUME_NAME=${VOLUME_NAME:-sis-data}
POSTGRES_CONTAINER=${POSTGRES_CONTAINER:-sis-postgres}
APP_CONTAINER=${APP_CONTAINER:-sis-app}
APP_IMAGE=${APP_IMAGE:-sis-project-app:latest}
POSTGRES_HOST=${POSTGRES_HOST:-$POSTGRES_CONTAINER}
POSTGRES_PORT=${POSTGRES_PORT:-5432}

: "${POSTGRES_USER:?POSTGRES_USER is required}"
: "${POSTGRES_PASSWORD:?POSTGRES_PASSWORD is required}"
: "${POSTGRES_DB:?POSTGRES_DB is required}"

on_error() {
  echo "Error: start.sh failed at line $1." >&2
}
trap 'on_error "$LINENO"' ERR

echo "[1/6] Checking Docker network..."
if ! docker network inspect "$NETWORK_NAME" >/dev/null 2>&1; then
  docker network create "$NETWORK_NAME" >/dev/null
fi

echo "[2/6] Checking Docker volume..."
if ! docker volume inspect "$VOLUME_NAME" >/dev/null 2>&1; then
  docker volume create "$VOLUME_NAME" >/dev/null
fi

echo "[3/6] Checking PostgreSQL container..."
if docker container inspect "$POSTGRES_CONTAINER" >/dev/null 2>&1; then
  if [[ "$(docker inspect -f '{{.State.Running}}' "$POSTGRES_CONTAINER")" != "true" ]]; then
    docker start "$POSTGRES_CONTAINER" >/dev/null
  fi
  if ! docker inspect -f '{{json .NetworkSettings.Networks}}' "$POSTGRES_CONTAINER" | grep -q "\"$NETWORK_NAME\""; then
    docker network connect "$NETWORK_NAME" "$POSTGRES_CONTAINER"
  fi
else
  docker run -d \
    --name "$POSTGRES_CONTAINER" \
    --network "$NETWORK_NAME" \
    -e POSTGRES_USER="$POSTGRES_USER" \
    -e POSTGRES_PASSWORD="$POSTGRES_PASSWORD" \
    -e POSTGRES_DB="$POSTGRES_DB" \
    -v "$VOLUME_NAME":/var/lib/postgresql/data \
    postgres:16-alpine >/dev/null
fi

echo "[4/6] Waiting for PostgreSQL..."
ready=false
for _ in {1..30}; do
  if docker exec "$POSTGRES_CONTAINER" pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB" >/dev/null 2>&1; then
    ready=true
    break
  fi
  sleep 2
done

if [[ "$ready" != "true" ]]; then
  echo "Error: PostgreSQL did not become ready within 60 seconds." >&2
  exit 1
fi
echo "PostgreSQL is ready."

echo "[5/6] Building application image..."
docker build -t "$APP_IMAGE" .

echo "[6/6] Starting application container..."
if docker container inspect "$APP_CONTAINER" >/dev/null 2>&1; then
  docker rm -f "$APP_CONTAINER" >/dev/null
fi

docker run -d \
  --name "$APP_CONTAINER" \
  --network "$NETWORK_NAME" \
  -e POSTGRES_HOST="$POSTGRES_HOST" \
  -e POSTGRES_PORT="$POSTGRES_PORT" \
  -e POSTGRES_USER="$POSTGRES_USER" \
  -e POSTGRES_PASSWORD="$POSTGRES_PASSWORD" \
  -e POSTGRES_DB="$POSTGRES_DB" \
  "$APP_IMAGE" sleep infinity >/dev/null

echo "SIS is ready. Use: docker exec $APP_CONTAINER ./build/sis --help"
