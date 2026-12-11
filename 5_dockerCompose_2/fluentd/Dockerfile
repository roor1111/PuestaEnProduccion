# Imagen oficial de Fluentd con soporte para Ruby y Fluent Bit del ecosistema.
FROM fluent/fluentd:v1.17-debian-1

# Las instalaciones del sistema deben realizarse como usuario root.
USER root
# Instala herramientas temporales necesarias para compilar el plugin de Elasticsearch.
RUN buildDeps="make gcc g++ libc-dev" \
    && apt-get update \
    && apt-get install -y --no-install-recommends $buildDeps \
    # Instala el plugin que permite enviar logs desde Fluentd a Elasticsearch.
    && gem install fluent-plugin-elasticsearch --no-document \
    && gem sources --clear-all \
    # Elimina las dependencias temporales y la caché de paquetes.
    && apt-get purge -y --auto-remove -o APT::AutoRemove::RecommendsImportant=false $buildDeps \
    && rm -rf /var/lib/apt/lists/*

# Copia la configuración de entrada y salida de Fluentd.
COPY fluent.conf /fluentd/etc/fluent.conf
# Cambia a un usuario sin privilegios para ejecutar el proceso de forma segura.
USER fluent