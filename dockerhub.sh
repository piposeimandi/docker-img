#!/usr/bin/env bash

dockerhub_digest() {
    local image="$1"
    local repository="${image%:*}"
    local tag="${image##*:}"
    local url="https://hub.docker.com/v2/repositories/$repository/tags/$tag"
    local response
    local digest

    if ! response="$(curl --fail --silent --show-error --location "$url")"; then
        printf 'Error: no se pudo consultar en Docker Hub %s.\n' "$image" >&2
        return 1
    fi

    digest="$(
        printf '%s' "$response" |
            grep -oE '"digest"[[:space:]]*:[[:space:]]*"sha256:[a-f0-9]{64}"' |
            tail -n 1 |
            sed -E 's/.*"(sha256:[a-f0-9]{64})".*/\1/'
    )"

    if [[ ! "$digest" =~ ^sha256:[a-f0-9]{64}$ ]]; then
        printf 'Error: Docker Hub no devolvió un digest válido para %s.\n' "$image" >&2
        return 1
    fi

    printf '%s\n' "$digest"
}

dockerhub_tag_exists() {
    local image="$1"
    local repository="${image%:*}"
    local tag="${image##*:}"
    local url="https://hub.docker.com/v2/repositories/$repository/tags/$tag"
    local status

    if ! status="$(curl --silent --show-error --output /dev/null --write-out '%{http_code}' "$url")"; then
        printf 'Error: no se pudo comprobar si existe la etiqueta %s.\n' "$image" >&2
        return 1
    fi

    case "$status" in
        200) return 0 ;;
        404) return 1 ;;
        *)
            printf 'Error: Docker Hub respondió HTTP %s al consultar %s.\n' "$status" "$image" >&2
            return 2
            ;;
    esac
}
