#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
[ -f .env ] && source .env
APP_IMAGE=${APP_IMAGE:-sis-project-app:latest}
docker push "$APP_IMAGE"
echo "push.sh done: $APP_IMAGE pushed to Docker Hub."
