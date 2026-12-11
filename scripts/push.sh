#!/usr/bin/env bash
set -Eeuo pipefail

cd "$(dirname "$0")/.."

if [[ ! -f .env ]]; then
    echo "Error: .env file not found. Copy .env.example to .env first." >&2
    exit 1
fi

set -a
# shellcheck disable=SC1091
source .env
set +a

APP_IMAGE=${APP_IMAGE:-sis-project-app:latest}
IMAGE_REPOSITORY=${APP_IMAGE%:*}
LATEST_IMAGE="${IMAGE_REPOSITORY}:latest"
VERSIONED_IMAGE="${IMAGE_REPOSITORY}:v1.0"

if ! docker image inspect "$APP_IMAGE" >/dev/null 2>&1; then
    echo "Error: Image not found: $APP_IMAGE" >&2
    echo "Build the image with ./scripts/start.sh before pushing." >&2
    exit 1
fi

docker tag "$APP_IMAGE" "$LATEST_IMAGE"
docker tag "$APP_IMAGE" "$VERSIONED_IMAGE"

echo "Pushing ${LATEST_IMAGE}..."
docker push "$LATEST_IMAGE"

echo "Pushing ${VERSIONED_IMAGE}..."
docker push "$VERSIONED_IMAGE"

echo "Docker Hub images pushed successfully."
