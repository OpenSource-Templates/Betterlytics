FROM postgres:17.5

RUN apt-get update \
    && apt-get install -y --no-install-recommends openssl \
    && rm -rf /var/lib/apt/lists/*

COPY derive.sh /derive.sh
COPY entrypoint-wrapper.sh /entrypoint-wrapper.sh
RUN chmod +x /derive.sh /entrypoint-wrapper.sh

ENV POSTGRES_DB=dashboard \
    POSTGRES_USER=user \
    PGDATA=/var/lib/postgresql/data

EXPOSE 5432

ENTRYPOINT ["/bin/bash", "/entrypoint-wrapper.sh"]
