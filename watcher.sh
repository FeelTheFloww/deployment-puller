#!/bin/sh
set -eu

INTERVAL="${PULL_INTERVAL:-300}"

# ---------------------------------------------------------------------------
# Login registre optionnel (Docker Hub public = pas nécessaire)
# ---------------------------------------------------------------------------
if [ -n "${REGISTRY_USERNAME:-}" ] && [ -n "${REGISTRY_PASSWORD:-}" ] && [ -n "${REGISTRY_HOST:-}" ]; then
    echo "==> Connexion au registre ${REGISTRY_HOST}"
    printf '%s\n' "$REGISTRY_PASSWORD" | docker login "$REGISTRY_HOST" -u "$REGISTRY_USERNAME" --password-stdin
fi

# ---------------------------------------------------------------------------
# Services surveillés — chaque service est défini par trois variables :
#   SERVICE_n_IMAGE          image Docker à suivre
#   SERVICE_n_NAME           nom du conteneur
#   SERVICE_n_HOST_PORT      port exposé sur l'hôte
#   SERVICE_n_CONTAINER_PORT port dans le conteneur
#
# Ex: SERVICE_1_IMAGE=parzyval54/monitoring_server:latest
#     SERVICE_2_IMAGE=parzyval54/monitoring_dashboard:latest
# ---------------------------------------------------------------------------

image_id() {
    docker image inspect --format '{{.Id}}' "$1" 2>/dev/null || true
}

recreate_container() {
    _image="$1"
    _name="$2"
    _hport="$3"
    _cport="$4"
    echo "==> Redémarrage de $_name"
    docker rm -f "$_name" >/dev/null 2>&1 || true
    docker run -d \
        --name "$_name" \
        --restart unless-stopped \
        -p "$_hport:$_cport" \
        "$_image"
}

check_and_update() {
    _image="$1"
    _name="$2"
    _hport="$3"
    _cport="$4"

    BEFORE=$(image_id "$_image")
    docker pull "$_image"
    AFTER=$(image_id "$_image")

    if [ -z "$BEFORE" ] || [ "$BEFORE" != "$AFTER" ]; then
        echo "==> [$_name] Nouvelle image détectée"
        recreate_container "$_image" "$_name" "$_hport" "$_cport"
    elif ! docker container inspect "$_name" >/dev/null 2>&1; then
        echo "==> [$_name] Conteneur absent, recréation"
        recreate_container "$_image" "$_name" "$_hport" "$_cport"
    else
        echo "==> [$_name] Pas de changement"
    fi
}

# Collecte les indices de services définis (SERVICE_1_, SERVICE_2_, ...)
get_service_indices() {
    i=1
    while true; do
        _img=$(printenv "SERVICE_${i}_IMAGE" || true)
        if [ -z "$_img" ]; then
            break
        fi
        echo "$i"
        i=$((i + 1))
    done
}

echo "==> Démarrage — intervalle : ${INTERVAL}s"
for idx in $(get_service_indices); do
    _image=$(printenv "SERVICE_${idx}_IMAGE")
    _name=$(printenv "SERVICE_${idx}_NAME" || echo "service-${idx}")
    _hport=$(printenv "SERVICE_${idx}_HOST_PORT" || echo "800${idx}")
    _cport=$(printenv "SERVICE_${idx}_CONTAINER_PORT" || echo "$_hport")
    echo "    Service $idx : $_image → $_name ($_hport:$_cport)"
done

# Premier pull au démarrage
for idx in $(get_service_indices); do
    _image=$(printenv "SERVICE_${idx}_IMAGE")
    _name=$(printenv "SERVICE_${idx}_NAME" || echo "service-${idx}")
    _hport=$(printenv "SERVICE_${idx}_HOST_PORT" || echo "800${idx}")
    _cport=$(printenv "SERVICE_${idx}_CONTAINER_PORT" || echo "$_hport")
    check_and_update "$_image" "$_name" "$_hport" "$_cport"
done

# Boucle principale
while true; do
    echo ""
    echo "==> [$(date '+%H:%M:%S')] Pull"
    for idx in $(get_service_indices); do
        _image=$(printenv "SERVICE_${idx}_IMAGE")
        _name=$(printenv "SERVICE_${idx}_NAME" || echo "service-${idx}")
        _hport=$(printenv "SERVICE_${idx}_HOST_PORT" || echo "800${idx}")
        _cport=$(printenv "SERVICE_${idx}_CONTAINER_PORT" || echo "$_hport")
        check_and_update "$_image" "$_name" "$_hport" "$_cport"
    done
    sleep "$INTERVAL"
done
        eval "_hport=\${SERVICE_${idx}_HOST_PORT:-800${idx}}"
        eval "_cport=\${SERVICE_${idx}_CONTAINER_PORT:-$_hport}"
        check_and_update "$_image" "$_name" "$_hport" "$_cport"
    done
    sleep "$INTERVAL"
done
