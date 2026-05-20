#!/bin/sh
set -eu

REPO_URL="${GIT_REPO_URL:?GIT_REPO_URL manquant}"
BRANCH="${GIT_BRANCH:-main}"
INTERVAL="${PULL_INTERVAL:-300}"
IMAGE_NAME="${IMAGE_NAME:-monitoring-server}"
REPO_DIR="/repo"
APP_DIR="${APP_DIR:-monitoring_server}"
BUILD_CONTEXT="${BUILD_CONTEXT:-$REPO_DIR/$APP_DIR}"
DOCKERFILE_PATH="${DOCKERFILE_PATH:-$BUILD_CONTEXT/Dockerfile}"

echo "==> Démarrage"
echo "    Repo       : $REPO_URL"
echo "    Branche    : $BRANCH"
echo "    Intervalle : ${INTERVAL}s"
echo "    Context    : $BUILD_CONTEXT"
echo "    Dockerfile : $DOCKERFILE_PATH"

if [ ! -d "$REPO_DIR/.git" ]; then
    echo "==> Clone initial"
    git clone --branch "$BRANCH" "$REPO_URL" "$REPO_DIR"
fi

if [ ! -f "$DOCKERFILE_PATH" ]; then
    echo "Erreur: Dockerfile introuvable à $DOCKERFILE_PATH"
    exit 1
fi

while true; do
    echo ""
    echo "==> [$(date '+%H:%M:%S')] Pull"

    BEFORE=$(git -C "$REPO_DIR" rev-parse HEAD)
    git -C "$REPO_DIR" pull --ff-only origin "$BRANCH"
    AFTER=$(git -C "$REPO_DIR" rev-parse HEAD)

    if [ "$BEFORE" != "$AFTER" ]; then
        echo "==> Nouveau commit: $AFTER"
        echo "==> Build de l'image: $IMAGE_NAME:latest"
        docker build -t "$IMAGE_NAME:latest" -f "$DOCKERFILE_PATH" "$BUILD_CONTEXT"
        echo "==> Build terminé"
    else
        echo "==> Pas de changement"
    fi

    sleep "$INTERVAL"
done
