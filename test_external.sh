#!/usr/bin/env bash
set -uo pipefail

image="nucleoelectrica/apache8.3-mssql-composer:latest"
image_failed=0
overall_status=0

printf 'Actualizando desde Docker Hub: %s\n' "$image"
if ! docker pull "$image"; then
    printf 'Error: no se pudo descargar %s.\n' "$image" >&2
    image_failed=1
else
    printf '\nComprobando %s (PHP 8.3)...\n' "$image"

    if ! docker run --rm -e EXPECTED_PHP_VERSION=8.3 "$image" php -r '
        $expected = getenv("EXPECTED_PHP_VERSION");
        $actual = PHP_MAJOR_VERSION . "." . PHP_MINOR_VERSION;

        printf("PHP %s (esperado: %s)\n", PHP_VERSION, $expected);
        if ($actual !== $expected) {
            fwrite(STDERR, "Error: la versión de PHP no coincide.\n");
            exit(1);
        }

        foreach (["sqlsrv", "pdo_sqlsrv"] as $extension) {
            if (!extension_loaded($extension)) {
                fwrite(STDERR, "Error: falta la extensión " . $extension . ".\n");
                exit(1);
            }
            printf("Extensión %s: OK\n", $extension);
        }

        if (!in_array("sqlsrv", PDO::getAvailableDrivers(), true)) {
            fwrite(STDERR, "Error: falta el driver PDO sqlsrv.\n");
            exit(1);
        }
        echo "Driver PDO sqlsrv: OK\n";
    '; then
        printf 'Error: falló la comprobación de PHP o de sqlsrv.\n' >&2
        image_failed=1
    fi

    if ! docker run --rm "$image" composer --version; then
        printf 'Error: Composer no funciona en %s.\n' "$image" >&2
        image_failed=1
    fi

    if ! docker run --rm "$image" apache2ctl -t; then
        printf 'Error: la configuración de Apache falló en %s.\n' "$image" >&2
        image_failed=1
    fi
fi

printf '\n================ RESUMEN ================\n'
if [[ "$image_failed" -eq 0 ]]; then
    printf '%s: OK\n' "$image"
    printf 'RESULTADO GENERAL: IMAGEN OK\n'
else
    printf '%s: ERROR\n' "$image"
    printf 'RESULTADO GENERAL: HAY ERRORES\n'
    overall_status=1
fi

if [[ -t 0 ]]; then
    read -r -p "Pulsa Enter para cerrar..." _ || true
fi

exit "$overall_status"
