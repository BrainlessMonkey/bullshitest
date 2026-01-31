#!/bin/sh
set -eu

: "${MYSQL_DATABASE:?Missing MYSQL_DATABASE}"
: "${MYSQL_USER:?Missing MYSQL_USER}"
: "${MYSQL_ROOT_PASSWORD_FILE:?Missing MYSQL_ROOT_PASSWORD_FILE}"
: "${MYSQL_PASSWORD_FILE:?Missing MYSQL_PASSWORD_FILE}"

MYSQL_ROOT_PASSWORD="$(cat "$MYSQL_ROOT_PASSWORD_FILE")"
MYSQL_PASSWORD="$(cat "$MYSQL_PASSWORD_FILE")"

if [ ! -d "/var/lib/mysql/mysql" ]; then
  echo "[mariadb] initializing database..."
  mariadb-install-db --user=mysql --datadir=/var/lib/mysql >/dev/null

  mysqld --user=mysql --skip-networking --socket=/run/mysqld/mysqld.sock &
  pid="$!"

  i=0
  while [ ! -S /run/mysqld/mysqld.sock ] && [ "$i" -lt 30 ]; do
    i=$((i+1))
    sleep 1
  done
  if [ ! -S /run/mysqld/mysqld.sock ]; then
    echo "[mariadb] init failed: socket not ready"
    kill "$pid" 2>/dev/null || true
    exit 1
  fi

  mariadb --protocol=socket -uroot -S /run/mysqld/mysqld.sock <<-EOSQL
    ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
    CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
    CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
    GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
    FLUSH PRIVILEGES;
EOSQL

  mariadb-admin --protocol=socket -uroot -p"${MYSQL_ROOT_PASSWORD}" -S /run/mysqld/mysqld.sock shutdown
  wait "$pid" 2>/dev/null || true
  echo "[mariadb] init done."
fi

exec "$@"
