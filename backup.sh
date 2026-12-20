#!/bin/sh
# Ficha 6, passos C.7 e C.8: dump da base de dados e cópia do wp-content.
# Correr na pasta do repositório, com os contentores em execução.
set -e
. ./.env
mkdir -p db
docker exec wp-mysql mysqldump -uroot -p"$MYSQL_ROOT_PASSWORD" \
  --single-transaction --set-gtid-purged=OFF "$MYSQL_DATABASE" > db/backup.sql
echo "db/backup.sql criado ($(wc -l < db/backup.sql) linhas)"
docker cp wp-wordpress:/var/www/html/wp-content/. ./wp-content
echo "wp-content copiado"
