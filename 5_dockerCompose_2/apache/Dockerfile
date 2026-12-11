# Imagen oficial de Apache HTTP Server sobre Alpine Linux.
FROM httpd:2.4-alpine

# Habilitar módulos necesarios para redirigir PHP a PHP-FPM
# Sustituye las líneas comentadas de httpd.conf por módulos y configuración activos.
RUN sed -i \
    -e 's/^#\(LoadModule proxy_module modules\/mod_proxy.so\)/\1/' \
    -e 's/^#\(LoadModule proxy_fcgi_module modules\/mod_proxy_fcgi.so\)/\1/' \
    -e 's/^#\(Include conf\/extra\/httpd-vhosts.conf\)/\1/' \
    /usr/local/apache2/conf/httpd.conf

# Copia el VirtualHost personalizado y el contenido web dentro de la imagen.
# Copiar configuración de VirtualHost y páginas estáticas (SIN volúmenes)
COPY httpd-vhosts.conf /usr/local/apache2/conf/extra/httpd-vhosts.conf
COPY public_html/ /usr/local/apache2/htdocs/