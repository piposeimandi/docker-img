#!/usr/bin/env bash
set -euo pipefail

docker build -f Dockerfile8.2 -t  bajosega/php-apache-composer:8.2 .
docker build  -t  bajosega/php-apache-composer:latest .

if [[ -t 0 ]]; then
    read -r -p "Presiona Enter para continuar..." _ || true
fi
