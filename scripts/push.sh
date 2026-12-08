#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ -f .env ]]; then
    # shellcheck disable=SC1091
    source .env
fi

APP_IMAGE=${APP_IMAGE:-sis-project-app:latest}

if ! docker image inspect "$APP_IMAGE" >/dev/null 2>&1; then
    echo "Error: Image not found: $APP_IMAGE"
    echo "Build the image before pushing."
    exit 1
fi

echo "Pushing image: $APP_IMAGE"

docker push "$APP_IMAGE"

echo "Docker Hub push completed."
