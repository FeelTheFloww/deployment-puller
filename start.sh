#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$SCRIPT_DIR"

if [ ! -f .env ]; then
    echo "Erreur: crée d'abord .env avec cp .env.example .env"
    exit 1
fi

docker build -t repo-puller .

docker rm -f repo-puller >/dev/null 2>&1 || true

docker run -d \
  --name repo-puller \
  --restart always \
  --env-file .env \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v repo-data:/repo \
  repo-puller

echo "OK: container repo-puller lancé"