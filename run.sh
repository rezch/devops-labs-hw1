#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

docker rm -f kryuzban-01-web kryuzban-01-db 2>/dev/null || true
docker build --build-arg VERSION=2.0 -t kryuzban-01/probe:2.0 .
docker volume create kryuzban-01-data

gateway=$(docker network inspect bridge -f '{{(index .IPAM.Config 0).Gateway}}')
docker run -d --name kryuzban-01-db \
  -e POSTGRES_PASSWORD=lab -e POSTGRES_DB=lab \
  -p "$gateway:8005:5432" \
  -v kryuzban-01-data:/var/lib/postgresql/data postgres:16-alpine

docker run -d --name kryuzban-01-web -p 127.0.0.1:8003:5001 \
  --add-host host.docker.internal:host-gateway \
  -e DATABASE_URL=postgresql://postgres:lab@host.docker.internal:8005/lab \
  kryuzban-01/probe:2.0

SECONDS=0
until curl -fs -m 3 http://127.0.0.1:8003/notes; do
  if (( SECONDS >= 60 )); then
    echo "База не ответила за минуту" >&2
    exit 1
  fi
  sleep 2
done
