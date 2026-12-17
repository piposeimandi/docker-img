# Repositorio de Dockerfiles y Scripts de Construcción

Este repositorio contiene Dockerfiles y scripts de shell (SH) para construir y subir imágenes de Docker a Docker Hub.

## Propósito

El objetivo de este repositorio es proporcionar una colección de Dockerfiles y scripts que simplifiquen el proceso de creación y publicación de imágenes de Docker. Esto permite una gestión eficiente de las imágenes utilizadas en nuestros proyectos.

## Contenido

El repositorio está organizado directorios,  Ejemplo:

* **`nombre_directorio_1/`**: Contiene el Dockerfile y scripts relacionados para la imagen `nombre_imagen_1`.
* **`nombre_directorio_2/`**: Contiene el Dockerfile y scripts relacionados para la imagen `nombre_imagen_2`.
* **`nombre_directorio_3/`**: Contiene el Dockerfile y scripts relacionados para la imagen `nombre_imagen_3`.
* **`scripts/`**: Contiene scripts de shell reutilizables para construir y subir imágenes.

## Estructura de Directorios

Cada directorio de imagen contiene los siguientes archivos:

* **`Dockerfile`**: El archivo Dockerfile para construir la imagen.
* **`build.sh`**: Un script de shell para construir la imagen.
* **`push.sh`**: Un script de shell para subir la imagen a Docker Hub.
* **`README.md`**: (Opcional) Un archivo README.md específico para la imagen.

## Scripts de Shell

Los scripts de shell en el directorio `scripts/` proporcionan funciones reutilizables para construir y subir imágenes. Estos scripts pueden ser utilizados por los scripts `build.sh` y `push.sh` en los directorios de imágenes.

## Cómo Utilizar

1. Clona este repositorio:

   ```bash
   git clone [https://github.com/tu_nombre_de_usuario/tu_repositorio.git](https://github.com/tu_nombre_de_usuario/tu_repositorio.git)
   ```
2. Navega al directorio de la imagen que deseas construir:

   ```bash
   cd nombre_directorio_1
   ```
3. Ejecuta el script `build.sh` para construir la imagen:

   ```bash
   ./build.sh
   ```
4. Ejecuta el script `push.sh` para subir la imagen a Docker Hub:

   ```bash
   ./push.sh
   ```

### Preparar el ticket de actualización

Antes de publicar imágenes, ejecuta desde la raíz del repositorio:

   ```bash
   bash prepare_ticket.sh
   ```

Para comprobar si las imágenes de Docker Hub incorporan la versión actual de PHP
de sus imágenes base oficiales, ejecuta desde la raíz:

   ```bash
   bash check_php_updates.sh
   ```

El script descarga las imágenes y compara la versión exacta de PHP en las cuatro
imágenes propias con `php:8.2-apache` o `php:8.4-apache`, según corresponda.
También consulta la última serie oficial (`php:apache`) y la imagen externa PHP
8.3; esta última no se modifica ni se publica. Termina con error si detecta
diferencias o no puede verificar alguna imagen. La comprobación no construye ni
publica imágenes.

El script genera un archivo en
`docs/tickets/ticket-update-docker-images-<fecha>.html` con el texto del ticket
y las etiquetas de resguardo previstas. El HTML se puede
copiar en el editor de texto enriquecido de GLPI. También se puede indicar otra
ruta de salida, por ejemplo:

   ```bash
   bash prepare_ticket.sh C:/Users/usuario/Desktop/ticket.html
   ```

### Publicación completa con resguardos

Desde la raíz, ejecuta:

   ```bash
   bash release.sh
   ```

El flujo solicita confirmación y luego construye y prueba las imágenes de API
Laravel/SQL Server y PHP con Composer. Si todas las pruebas pasan, genera el
HTML del ticket con las etiquetas de resguardo previstas, crea y verifica etiquetas
`rollback-<release-id>-<tag>` para las cuatro imágenes propias, y finalmente
publica las imágenes nuevas. Si falla una compilación, una prueba o un
resguardo, el flujo se detiene antes de publicar imágenes nuevas. La imagen
externa PHP 8.3 no se construye, respalda ni publica mediante este flujo.

Se requiere iniciar sesión en Docker Hub con permisos de publicación antes de
ejecutarlo (`docker login`). Para una ejecución no interactiva se requiere
confirmación explícita: `CONFIRM_RELEASE=1 bash release.sh`.

Para revertir una aplicación, configura su contenedor con la etiqueta
`rollback-<release-id>-<tag>` indicada en el ticket. Conserva esas etiquetas en
Docker Hub; puedes configurar el patrón `rollback-.*` como inmutable para
evitar sobrescrituras accidentales.

Los scripts `push.sh` también crean y verifican resguardos antes de publicar
sus imágenes si se ejecutan por separado. La imagen externa
`nucleoelectrica/apache8.3-mssql-composer:latest` no forma parte del resguardo
ni de la publicación automática porque no está bajo el control de este
repositorio.

Para aplicar un rollback con Docker Compose, configura el servicio para usar la
etiqueta de resguardo que figura en el ticket y ejecuta:

   ```bash
   docker compose pull
   docker compose up -d
   ```

### Comprobar las imágenes de Laravel con SQL Server

Después de construir las imágenes en `api_laravel_sqlsrv`, ejecuta:

   ```bash
   bash test.sh
   ```

El script comprueba las etiquetas `latest` (PHP 8.4) y `8.2`, incluidas las
extensiones `sqlsrv` y `pdo_sqlsrv`, el driver PDO, Composer y la configuración
de Apache. Si una comprobación falla, el script termina con error.

La imagen externa `nucleoelectrica/apache8.3-mssql-composer:latest` se prueba
por separado con `bash test_external.sh` desde la raíz del repositorio. Este
script la actualiza desde Docker Hub y comprueba PHP 8.3, `sqlsrv`, `pdo_sqlsrv`,
Composer y Apache.

Para las imágenes de `php_composer`, ejecuta `bash build.sh` y luego `bash test.sh`
desde ese directorio. La prueba valida las versiones de PHP, las extensiones
`bcmath` y `gd` (incluidos JPEG y FreeType), Composer y la configuración de Apache.
Ambos scripts muestran un resumen final y esperan Enter si se ejecutan en una
terminal interactiva.

## Contribución

Las contribuciones son bienvenidas. Si deseas agregar una nueva imagen o script, sigue estos pasos:

1. Crea un nuevo directorio para tu imagen.
2. Agrega el `Dockerfile` y los scripts necesarios.
3. Actualiza este `README.md` con la información de tu nueva imagen.
4. Envía un pull request.

## Licencia

Este repositorio se distribuye bajo la licencia [MIT](LICENSE).

## Contacto

Si tienes alguna pregunta o sugerencia, no dudes en contactarme en [bajosega@gmail.com](mailto:bajosega@gmail.com).
