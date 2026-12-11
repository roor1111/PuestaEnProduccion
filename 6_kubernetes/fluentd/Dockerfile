FROM fluent/fluentd:v1.17-debian-1

USER root
RUN buildDeps="make gcc g++ libc-dev" \
    && apt-get update \
    && apt-get install -y --no-install-recommends $buildDeps \
    && gem install fluent-plugin-elasticsearch --no-document \
    && gem sources --clear-all \
    && apt-get purge -y --auto-remove -o APT::AutoRemove::RecommendsImportant=false $buildDeps \
    && rm -rf /var/lib/apt/lists/*

COPY fluent.conf /fluentd/etc/fluent.conf
USER fluent