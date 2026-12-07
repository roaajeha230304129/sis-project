#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
[ -f .env ] && source .env
echo "=== Containers ==="
docker ps -a --filter "name=sis" --format "table {{.Names}}\t{{.Status}}"
echo ""
echo "=== Network ==="
docker network inspect "${NETWORK_NAME:-sis-network}" --format '{{.Name}}: {{len .Containers}} container(s) attached' 2>/dev/null || echo "${NETWORK_NAME:-sis-network} does not exist"
echo ""
echo "=== Volume ==="
docker volume inspect "${VOLUME_NAME:-sis-data}" --format '{{.Name}}: exists' 2>/dev/null || echo "${VOLUME_NAME:-sis-data} does not exist"
echo ""
echo "=== Images ==="
docker images --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}" | head -5
