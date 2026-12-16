#!/usr/bin/env bash
set -uo pipefail

results=()
overall_status=0

check_image() {
    local image="$1"
    local expected_php="$2"
    local image_failed=0

    printf '\nComprobando %s (PHP %s)...\n' "$image" "$expected_php"

    if ! docker image inspect "$image" >/dev/null 2>&1; then
        printf 'Error: no existe la imagen local %s. Ejecuta build.sh primero.\n' "$image" >&2
        results+=("$image: NO DISPONIBLE")
        overall_status=1
        return
    fi

    if ! docker run --rm -e "EXPECTED_PHP_VERSION=$expected_php" "$image" php -r '
        $expected = getenv("EXPECTED_PHP_VERSION");
        $actual = PHP_MAJOR_VERSION . "." . PHP_MINOR_VERSION;

        printf("PHP %s (esperado: %s)\n", PHP_VERSION, $expected);
        if ($actual !== $expected) {
            fwrite(STDERR, "Error: la versión de PHP no coincide.\n");
            exit(1);
        }

        foreach (["bcmath", "gd"] as $extension) {
            if (!extension_loaded($extension)) {
                fwrite(STDERR, "Error: falta la extensión " . $extension . ".\n");
                exit(1);
            }
            printf("Extensión %s: OK\n", $extension);
        }

        $gdInfo = gd_info();
        foreach (["JPEG Support", "FreeType Support"] as $feature) {
            if (empty($gdInfo[$feature])) {
                fwrite(STDERR, "Error: GD no tiene habilitado " . $feature . ".\n");
                exit(1);
            }
            printf("GD %s: OK\n", $feature);
        }
    '; then
        printf 'Error: falló la comprobación de PHP, bcmath o gd en %s.\n' "$image" >&2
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

    if [[ "$image_failed" -eq 0 ]]; then
        results+=("$image: OK")
        printf 'Resultado: %s OK\n' "$image"
    else
        results+=("$image: ERROR")
        overall_status=1
    fi
}

check_image "bajosega/php-apache-composer:latest" "8.4"
check_image "bajosega/php-apache-composer:8.2" "8.2"

printf '\n================ RESUMEN ================\n'
printf '%s\n' "${results[@]}"
if [[ "$overall_status" -eq 0 ]]; then
    printf 'RESULTADO GENERAL: TODAS LAS IMÁGENES OK\n'
else
    printf 'RESULTADO GENERAL: HAY ERRORES\n'
fi

if [[ -t 0 ]]; then
    read -r -p "Pulsa Enter para cerrar..." _ || true
fi

exit "$overall_status"
