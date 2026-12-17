#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
RELEASE_ID="$(date '+%Y%m%d-%H%M%S')-$$"
export RELEASE_ID

if ! command -v docker >/dev/null 2>&1; then
    printf 'Error: Docker no está disponible en PATH.\n' >&2
    exit 1
fi

if [[ -t 0 ]]; then
    read -r -p "Se construirán, probarán, resguardarán y publicarán las cuatro imágenes propias. ¿Continuar? [s/N] " answer
    case "$answer" in
        s|S|si|SI|sí|Sí) ;;
        *) printf 'Operación cancelada; no se realizaron cambios.\n'; exit 1 ;;
    esac
elif [[ "${CONFIRM_RELEASE:-}" != "1" ]]; then
    printf 'Error: para ejecutar sin terminal interactiva, establece CONFIRM_RELEASE=1.\n' >&2
    exit 2
fi

printf '\n[1/5] Construyendo y probando API Laravel/SQL Server...\n'
(
    cd "$ROOT_DIR/api_laravel_sqlsrv"
    bash build.sh </dev/null
    bash test.sh </dev/null
)

printf '\n[2/5] Construyendo y probando PHP con Composer...\n'
(
    cd "$ROOT_DIR/php_composer"
    bash build.sh </dev/null
    bash test.sh </dev/null
)

ticket_file="$ROOT_DIR/docs/tickets/ticket-update-docker-images-$RELEASE_ID.html"
printf '\n[3/5] Generando el ticket con las etiquetas de resguardo...\n'
bash "$ROOT_DIR/prepare_ticket.sh" "$ticket_file"

printf '\n[4/5] Creando y verificando etiquetas de resguardo...\n'
bash "$ROOT_DIR/backup_dockerhub_images.sh" "$RELEASE_ID" \
    bajosega/api_laravel_sqlsrv:latest \
    bajosega/api_laravel_sqlsrv:8.2 \
    bajosega/php-apache-composer:latest \
    bajosega/php-apache-composer:8.2

printf '\n[5/5] Publicando las cuatro imágenes probadas...\n'
docker push bajosega/api_laravel_sqlsrv:latest
docker push bajosega/api_laravel_sqlsrv:8.2
docker push bajosega/php-apache-composer:latest
docker push bajosega/php-apache-composer:8.2

printf '\nPublicación completada. Ticket: %s\n' "$ticket_file"
