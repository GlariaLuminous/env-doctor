#!/bin/bash
set -euo pipefail

echo "Deploying to $NODE_ENV"
echo "Using database: $DATABASE_URL"

if [ -z "${API_KEY:-}" ]; then
  echo "WARNING: API_KEY not set"
fi

docker build -t myapp:$BUILD_TAG .
docker push myapp:$BUILD_TAG
