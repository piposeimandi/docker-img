#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$ROOT_DIR/dockerhub.sh"

if [[ $# -lt 2 ]]; then
    printf 'Uso: bash backup_dockerhub_images.sh <release-id> <imagen:tag> [...]\n' >&2
    exit 2
fi

release_id="$1"
shift

if [[ ! "$release_id" =~ ^[0-9]{8}-[0-9]{6}-[0-9]+$ ]]; then
    printf 'Error: el release-id debe tener el formato YYYYMMDD-HHMMSS-PID.\n' >&2
    exit 2
fi

for command_name in curl grep tail sed docker; do
    if ! command -v "$command_name" >/dev/null 2>&1; then
        printf 'Error: se necesita %s para crear los resguardos.\n' "$command_name" >&2
        exit 1
    fi
done

for image in "$@"; do
    repository="${image%:*}"
    source_tag="${image##*:}"
    backup_ref="$repository:rollback-$release_id-$source_tag"
    digest="$(dockerhub_digest "$image")"

    if dockerhub_tag_exists "$backup_ref"; then
        printf 'Error: la etiqueta de resguardo ya existe; no se sobrescribirá: %s\n' "$backup_ref" >&2
        exit 1
    else
        status=$?
        if [[ "$status" -ne 1 ]]; then
            exit "$status"
        fi
    fi

    printf 'Resguardando %s (%s) en %s...\n' "$image" "$digest" "$backup_ref"
    docker pull "$image@$digest"
    image_id="$(docker image inspect --format '{{.Id}}' "$image@$digest")"
    docker image tag "$image_id" "$backup_ref"
    docker push "$backup_ref"
    docker pull "$backup_ref" >/dev/null
    printf 'Resguardo verificado en Docker Hub: %s\n' "$backup_ref"
done
