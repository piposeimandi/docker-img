#!/usr/bin/env bash
set -euo pipefail

docker build -t bajosega/api_laravel_sqlsrv:latest .
docker build -f Dockerfile8.2 -t  bajosega/api_laravel_sqlsrv:8.2 .
#docker build -f Dockerfile8.1 -t  bajosega/api_laravel_sqlsrv:8.1 .

if [[ -t 0 ]]; then
    read -r -p "Presiona Enter para continuar..." _ || true
fi