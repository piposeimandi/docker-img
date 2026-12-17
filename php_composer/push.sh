#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
RELEASE_ID="$(date '+%Y%m%d-%H%M%S')-$$"
export RELEASE_ID

# Generate the ticket before creating remote backups.
bash "$ROOT_DIR/prepare_ticket.sh"

bash "$ROOT_DIR/backup_dockerhub_images.sh" "$RELEASE_ID" \
    bajosega/php-apache-composer:8.2 \
    bajosega/php-apache-composer:latest

docker push bajosega/php-apache-composer:8.2
docker push bajosega/php-apache-composer:latest

if [[ -t 0 ]]; then
    read -r -p "Presiona Enter para continuar..." _ || true
fi