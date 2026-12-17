#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
RELEASE_ID="$(date '+%Y%m%d-%H%M%S')-$$"
export RELEASE_ID

# Generate the ticket before creating remote backups.
bash "$ROOT_DIR/prepare_ticket.sh"

bash "$ROOT_DIR/backup_dockerhub_images.sh" "$RELEASE_ID" \
    bajosega/api_laravel_sqlsrv:latest \
    bajosega/api_laravel_sqlsrv:8.2

docker push bajosega/api_laravel_sqlsrv:latest
docker push bajosega/api_laravel_sqlsrv:8.2

if [[ -t 0 ]]; then
    read -r -p "Presiona Enter para continuar..." _ || true
fi
