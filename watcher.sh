#!/bin/sh
set -eu

IMAGE_REF="${IMAGE_REF:?IMAGE_REF manquant}"
CONTAINER_NAME="${CONTAINER_NAME:-monitoring-server}"
HOST_PORT="${HOST_PORT:-8000}"
CONTAINER_PORT="${CONTAINER_PORT:-8000}"
INTERVAL="${PULL_INTERVAL:-300}"
DEFAULT_REGISTRY_HOST=${IMAGE_REF%%/*}
case "$DEFAULT_REGISTRY_HOST" in
    *.*|*:*|localhost) : ;;
    *) DEFAULT_REGISTRY_HOST="" ;;
esac
REGISTRY_HOST="${REGISTRY_HOST:-$DEFAULT_REGISTRY_HOST}"

if [ -n "${REGISTRY_USERNAME:-}" ] && [ -n "${REGISTRY_PASSWORD:-}" ]; then
    if [ -n "$REGISTRY_HOST" ]; then
        echo "==> Connexion au registre $REGISTRY_HOST"
        printf '%s\n' "$REGISTRY_PASSWORD" | docker login "$REGISTRY_HOST" -u "$REGISTRY_USERNAME" --password-stdin
    else
        echo "==> REGISTRY_HOST absent, login ignoré"
    fi
fi

image_id() {
    docker image inspect --format '{{.Id}}' "$IMAGE_REF" 2>/dev/null || true
}

recreate_container() {
    echo "==> Redémarrage de $CONTAINER_NAME"
    docker rm -f "$CONTAINER_NAME" >/dev/null 2>&1 || true
    docker run -d \
        --name "$CONTAINER_NAME" \
        --restart unless-stopped \
        -p "$HOST_PORT:$CONTAINER_PORT" \
        "$IMAGE_REF"
}

echo "==> Démarrage"
echo "    Image      : $IMAGE_REF"
echo "    Conteneur  : $CONTAINER_NAME"
echo "    Port hôte  : $HOST_PORT"
echo "    Port cont. : $CONTAINER_PORT"
echo "    Intervalle : ${INTERVAL}s"

BEFORE=$(image_id)
docker pull "$IMAGE_REF"
AFTER=$(image_id)

if [ -z "$BEFORE" ] || [ "$BEFORE" != "$AFTER" ] || ! docker container inspect "$CONTAINER_NAME" >/dev/null 2>&1; then
    recreate_container
else
    echo "==> Image inchangée, conteneur déjà à jour"
fi

while true; do
    echo ""
    echo "==> [$(date '+%H:%M:%S')] Pull"

    BEFORE=$(image_id)
    docker pull "$IMAGE_REF"
    AFTER=$(image_id)

    if [ "$BEFORE" != "$AFTER" ]; then
        echo "==> Nouvelle image détectée"
        recreate_container
    elif ! docker container inspect "$CONTAINER_NAME" >/dev/null 2>&1; then
        echo "==> Conteneur absent, recréation"
        recreate_container
    else
        echo "==> Pas de changement"
    fi

    sleep "$INTERVAL"
done
