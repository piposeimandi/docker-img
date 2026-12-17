#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
timestamp="$(date '+%Y%m%d-%H%M%S')"
release_id="${RELEASE_ID:-$timestamp-$$}"
output="${1:-$ROOT_DIR/docs/tickets/ticket-update-docker-images-$release_id.html}"

images=(
    "bajosega/php-apache-composer:8.2"
    "bajosega/php-apache-composer:latest"
    "bajosega/php-apache-composer:8.4"
    "bajosega/api_laravel_sqlsrv:8.2"
    "bajosega/api_laravel_sqlsrv:latest"
    "nucleoelectrica/apache8.3-mssql-composer:latest"
)

descriptions=(
    "PHP con Composer 8.2"
    "PHP con Composer 8.4 (etiqueta latest usada por el script de publicación)"
    "PHP con Composer 8.4 (etiqueta explícita; verificar si algún sistema la utiliza)"
    "API Laravel con SQL Server, PHP 8.2"
    "API Laravel con SQL Server, PHP 8.4 (etiqueta latest)"
    "Imagen externa Apache 8.3, SQL Server y Composer"
)

backup_refs=()

for image in "${images[@]}"; do
    case "$image" in
        bajosega/php-apache-composer:8.2|\
        bajosega/php-apache-composer:latest|\
        bajosega/api_laravel_sqlsrv:8.2|\
        bajosega/api_laravel_sqlsrv:latest)
            repository="${image%:*}"
            source_tag="${image##*:}"
            backup_refs+=("$repository:rollback-$release_id-$source_tag")
            ;;
        bajosega/php-apache-composer:8.4)
            backup_refs+=("No se modifica con el script actual")
            ;;
        *)
            backup_refs+=("Imagen externa: resguardo a cargo de su responsable")
            ;;
    esac
done

output_dir="$(dirname -- "$output")"
mkdir -p "$output_dir"
temp_output="$output.tmp.$$"
trap 'rm -f -- "$temp_output"' EXIT

{
    cat <<EOF
<p>Actualización de las imágenes Docker utilizadas por los sistemas alojados en contenedores.</p>
<p>El motivo principal es incorporar los nuevos parches y actualizaciones de seguridad disponibles para las versiones de PHP utilizadas.</p>
<p><strong>Fecha de preparación:</strong> $(date '+%Y-%m-%d %H:%M %z')</p>
<p><strong>Imágenes a actualizar:</strong></p>
<ul>
<li>Imágenes de PHP con Composer: versiones 8.2 y 8.4.</li>
<li>Imágenes de API desarrolladas con Laravel y SQL Server: versiones 8.2 y 8.4.</li>
<li>Solicitar la actualización de <code>nucleoelectrica/apache8.3-mssql-composer:latest</code>.</li>
</ul>
<p><strong>Etiquetas de resguardo:</strong></p>
<table border="1" cellpadding="4" cellspacing="0">
<thead><tr><th>Imagen</th><th>Referencia actual</th><th>Resguardo</th></tr></thead>
<tbody>
EOF

    for index in "${!images[@]}"; do
        printf '<tr><td>%s</td><td><code>%s</code></td><td><code>%s</code></td></tr>\n' \
            "${descriptions[$index]}" "${images[$index]}" "${backup_refs[$index]}"
    done

    cat <<'EOF'
</tbody>
</table>
<p>Antes de publicar, los scripts crearán y verificarán en Docker Hub las etiquetas de resguardo indicadas para las cuatro imágenes propias que se actualizan. Si falla un resguardo, no se publicarán las imágenes nuevas. La imagen externa PHP 8.3 queda fuera de este procedimiento. Se deberá confirmar qué etiqueta utiliza cada sistema. La etiqueta <code>latest</code> de las imágenes propias corresponde a PHP 8.4. La etiqueta explícita <code>bajosega/php-apache-composer:8.4</code> existe en Docker Hub, pero no se modifica con el script actual.</p>
<p><strong>Tareas programadas:</strong></p>
<ol>
<li>Construir las imágenes Docker con las nuevas versiones y parches de PHP.</li>
<li>Ejecutar las pruebas correspondientes para verificar el funcionamiento de las aplicaciones.</li>
<li>Publicar las nuevas versiones en Docker Hub.</li>
<li>Informar a los responsables de los sistemas para que actualicen las imágenes utilizadas en sus contenedores.</li>
</ol>
<p><strong>Impacto esperado:</strong></p>
<ul>
<li>Mejora de la seguridad y estabilidad de los contenedores.</li>
<li>Incorporación de las últimas correcciones de errores y vulnerabilidades de PHP.</li>
<li>Posible actualización de las versiones de las imágenes en cada sistema.</li>
</ul>
<p><strong>Verificación por responsables de sistemas:</strong></p>
<p>Se deberá confirmar que las aplicaciones continúan funcionando correctamente luego de utilizar las imágenes actualizadas.</p>
<p>En caso de que alguna aplicación no funcione, se podrá volver a la versión anterior actualizando la referencia del contenedor a la etiqueta de resguardo indicada en la tabla. Estas etiquetas se conservan en Docker Hub como referencias separadas de <code>latest</code> y de las etiquetas de versión.</p>
EOF
} > "$temp_output"

mv -- "$temp_output" "$output"
trap - EXIT
printf 'Ticket generado: %s\n' "$output"
