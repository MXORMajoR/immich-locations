ARG BASE_IMAGE
FROM ${BASE_IMAGE}

ARG PG_MAJOR=17
ARG VECTORCHORD_VERSION=0.4.3
ARG TARGETARCH
ARG DEBIAN_FRONTEND=noninteractive

USER root

RUN mkdir -p /etc/postgresql-common && echo "create_main_cluster = false" > /etc/postgresql-common/createcluster.conf

RUN apt-get update && \
  apt-get install -y --no-install-recommends ca-certificates curl gnupg && \
  apt-get update && \
  if ! grep -rqs "apt.postgresql.org" /etc/apt/sources.list /etc/apt/sources.list.d; then \
    install -d /usr/share/postgresql-common/pgdg && \
    curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc && \
    . /etc/os-release && \
    echo "deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.asc] https://apt.postgresql.org/pub/repos/apt ${VERSION_CODENAME}-pgdg main" > /etc/apt/sources.list.d/pgdg.list && \
    apt-get update; \
  fi && \
  apt-get install -y --no-install-recommends \
    postgresql-${PG_MAJOR} \
    postgresql-${PG_MAJOR}-pgvector \
    valkey-server \
    supervisor \
    gosu \
    procps && \
  curl -fsSL -o /tmp/vchord.deb "https://github.com/tensorchord/VectorChord/releases/download/${VECTORCHORD_VERSION}/postgresql-${PG_MAJOR}-vchord_${VECTORCHORD_VERSION}-1_${TARGETARCH}.deb" && \
  apt-get install -y /tmp/vchord.deb && \
  rm -f /tmp/vchord.deb && \
  rm -rf /var/lib/apt/lists/*

ENV PG_MAJOR=${PG_MAJOR}

COPY supervisord.conf /etc/immige/supervisord.conf
COPY entrypoint.sh /usr/local/bin/immige-entrypoint.sh
COPY run-server.sh /usr/local/bin/immige-run-server.sh
RUN chmod +x /usr/local/bin/immige-entrypoint.sh /usr/local/bin/immige-run-server.sh

VOLUME /data
VOLUME /config
EXPOSE 2283

ENTRYPOINT ["tini", "--", "/usr/local/bin/immige-entrypoint.sh"]
CMD []
