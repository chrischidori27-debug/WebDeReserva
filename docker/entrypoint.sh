#!/bin/sh
set -e
cd /var/www/html

# Apache debe escuchar en el puerto que asigna la plataforma.
PORT="${PORT:-80}"
sed -i "s/^Listen .*/Listen ${PORT}/" /etc/apache2/ports.conf
sed -i "s/<VirtualHost \*:[0-9]*>/<VirtualHost *:${PORT}>/" /etc/apache2/sites-available/000-default.conf

# Render expone la URL publica del servicio: se usa si no definiste APP_URL a mano.
export APP_URL="${APP_URL:-$RENDER_EXTERNAL_URL}"

# Variables imprescindibles: falla con un mensaje claro en lugar de un error 500 confuso.
for var in APP_KEY APP_URL SUPABASE_URL SUPABASE_PUBLISHABLE_KEY; do
    eval "valor=\${$var}"
    if [ -z "$valor" ]; then
        echo "ERROR: falta la variable de entorno $var. Configurala en el panel del host." >&2
        exit 1
    fi
done

mkdir -p storage/framework/sessions storage/framework/views storage/framework/cache/data storage/logs

php artisan package:discover --ansi

# Caches de produccion (leen las variables de entorno reales del contenedor).
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Permisos al final: Apache (www-data) debe poder escribir sesiones, logs y vistas.
chown -R www-data:www-data storage bootstrap/cache

exec apache2-foreground
