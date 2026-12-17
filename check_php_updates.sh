#!/usr/bin/env bash
set -uo pipefail

if ! command -v docker >/dev/null 2>&1; then
    printf 'Error: Docker no está disponible en PATH.\n' >&2
    exit 1
fi

overall_status=0

php_version() {
    local image="$1"
    local version

    if ! docker pull "$image" >/dev/null; then
        printf 'Error: no se pudo descargar %s.\n' "$image" >&2
        return 1
    fi

    if ! version="$(docker run --rm "$image" php -r 'echo PHP_MAJOR_VERSION . "." . PHP_MINOR_VERSION . "." . PHP_RELEASE_VERSION;')"; then
        printf 'Error: no se pudo consultar la versión de PHP en %s.\n' "$image" >&2
        return 1
    fi

    if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        printf 'Error: versión de PHP no válida en %s: %s\n' "$image" "$version" >&2
        return 1
    fi

    printf '%s\n' "$version"
}

check_latest_series() {
    local latest_version
    local latest_series

    printf '\nComprobando la última serie oficial de PHP (php:apache)...\n'
    if ! latest_version="$(php_version 'php:apache')"; then
        overall_status=1
        return
    fi

    latest_series="${latest_version%.*}"
    printf '  Última serie oficial: PHP %s\n' "$latest_series"
    if [[ "$latest_series" != '8.4' ]]; then
        printf '  REVISAR: las etiquetas latest propias están configuradas para PHP 8.4; considerar la serie %s.\n' \
            "$latest_series"
        overall_status=1
    fi
}

check_image() {
    local label="$1"
    local upstream="$2"
    local image="$3"
    local expected_series="$4"
    local upstream_version
    local image_version
    local upstream_series

    printf '\n%s\n  Base oficial: %s\n  Imagen a verificar: %s\n' "$label" "$upstream" "$image"

    if ! upstream_version="$(php_version "$upstream")"; then
        overall_status=1
        return
    fi

    if ! image_version="$(php_version "$image")"; then
        overall_status=1
        return
    fi

    upstream_series="${upstream_version%.*}"
    printf '  PHP en base oficial: %s\n  PHP en imagen:       %s\n' "$upstream_version" "$image_version"

    if [[ "$upstream_series" != "$expected_series" ]]; then
        printf '  ERROR: %s apunta a PHP %s; se esperaba la serie %s.\n' \
            "$upstream" "$upstream_series" "$expected_series" >&2
        overall_status=1
    elif [[ "$image_version" == "$upstream_version" ]]; then
        printf '  OK: la imagen coincide con la versión PHP actual de su base.\n'
    else
        case "$image" in
            nucleoelectrica/*)
                printf '  ACTUALIZACIÓN DISPONIBLE: solicitar al responsable de %s que actualice a PHP %s.\n' \
                    "$image" "$upstream_version"
                ;;
            *)
                printf '  ACTUALIZACIÓN DISPONIBLE: reconstruir %s para incorporar PHP %s.\n' \
                    "$image" "$upstream_version"
                ;;
        esac
        overall_status=1
    fi
}

check_latest_series

check_image \
    'PHP con Composer 8.2' \
    'php:8.2-apache' \
    'bajosega/php-apache-composer:8.2' \
    '8.2'
check_image \
    'PHP con Composer (latest, configurada para PHP 8.4)' \
    'php:8.4-apache' \
    'bajosega/php-apache-composer:latest' \
    '8.4'
check_image \
    'API Laravel/SQL Server 8.2' \
    'php:8.2-apache' \
    'bajosega/api_laravel_sqlsrv:8.2' \
    '8.2'
check_image \
    'API Laravel/SQL Server (latest, configurada para PHP 8.4)' \
    'php:8.4-apache' \
    'bajosega/api_laravel_sqlsrv:latest' \
    '8.4'
check_image \
    'Imagen externa Apache/SQL Server/Composer 8.3 (solo consulta)' \
    'php:8.3-apache' \
    'nucleoelectrica/apache8.3-mssql-composer:latest' \
    '8.3'

printf '\n================ RESUMEN ================\n'
if [[ "$overall_status" -eq 0 ]]; then
    printf 'Todas las imágenes verificadas usan la versión PHP actual de su base oficial.\n'
else
    printf 'Hay imágenes desactualizadas o que no se pudieron verificar. Revisa los mensajes anteriores.\n'
fi

if [[ -t 0 ]]; then
    read -r -n 1 -s -p "Pulsa una tecla para cerrar..." _ || true
    printf '\n'
fi

exit "$overall_status"
