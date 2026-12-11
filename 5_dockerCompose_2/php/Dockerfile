# Imagen PHP-FPM basada en Alpine para mantenerla ligera.
FROM php:8.3-fpm-alpine

# Instala las bibliotecas de PostgreSQL y los controladores PDO necesarios.
RUN apk add --no-cache postgresql-dev \
    && docker-php-ext-install pdo pdo_pgsql pgsql