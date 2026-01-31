#!/bin/sh
set -eu

: "${DOMAIN_NAME:?Missing DOMAIN_NAME}"
: "${MYSQL_DATABASE:?Missing MYSQL_DATABASE}"
: "${MYSQL_USER:?Missing MYSQL_USER}"
: "${MYSQL_PASSWORD_FILE:?Missing MYSQL_PASSWORD_FILE}"
: "${WP_TITLE:?Missing WP_TITLE}"
: "${WP_ADMIN_USER:?Missing WP_ADMIN_USER}"
: "${WP_ADMIN_EMAIL:?Missing WP_ADMIN_EMAIL}"
: "${WP_ADMIN_PASSWORD_FILE:?Missing WP_ADMIN_PASSWORD_FILE}"
: "${WP_USER:?Missing WP_USER}"
: "${WP_USER_EMAIL:?Missing WP_USER_EMAIL}"
: "${WP_USER_PASSWORD_FILE:?Missing WP_USER_PASSWORD_FILE}"

case "$(printf '%s' "$WP_ADMIN_USER" | tr '[:upper:]' '[:lower:]')" in
  *admin* ) echo "[wordpress] invalid admin username (contains 'admin')"; exit 1 ;;
esac

MYSQL_PASSWORD="$(cat "$MYSQL_PASSWORD_FILE")"
WP_ADMIN_PASSWORD="$(cat "$WP_ADMIN_PASSWORD_FILE")"
WP_USER_PASSWORD="$(cat "$WP_USER_PASSWORD_FILE")"

mkdir -p /var/www/html
chown -R www-data:www-data /var/www/html

echo "[wordpress] waiting for mariadb..."
ok=0
i=0
while [ "$i" -lt 30 ]; do
  if mysqladmin ping -h mariadb -u "$MYSQL_USER" -p"$MYSQL_PASSWORD" --silent; then
    ok=1
    break
  fi
  i=$((i+1))
  sleep 1
done
if [ "$ok" -ne 1 ]; then
  echo "[wordpress] mariadb not reachable"
  exit 1
fi

if [ ! -f /var/www/html/wp-config.php ]; then
  echo "[wordpress] installing WordPress..."
  su -s /bin/sh www-data -c "wp core download --path=/var/www/html --locale=en_US"

  su -s /bin/sh www-data -c "wp config create         --path=/var/www/html         --dbname='${MYSQL_DATABASE}'         --dbuser='${MYSQL_USER}'         --dbpass='${MYSQL_PASSWORD}'         --dbhost='mariadb:3306'         --skip-check         --extra-php <<'PHP'
define('WP_HOME', 'https://${DOMAIN_NAME}');
define('WP_SITEURL', 'https://${DOMAIN_NAME}');
define('FORCE_SSL_ADMIN', true);
if (isset(\$_SERVER['HTTP_X_FORWARDED_PROTO']) && \$_SERVER['HTTP_X_FORWARDED_PROTO'] === 'https') {
  \$_SERVER['HTTPS'] = 'on';
}
PHP"

  su -s /bin/sh www-data -c "wp core install         --path=/var/www/html         --url='https://${DOMAIN_NAME}'         --title='${WP_TITLE}'         --admin_user='${WP_ADMIN_USER}'         --admin_password='${WP_ADMIN_PASSWORD}'         --admin_email='${WP_ADMIN_EMAIL}'         --skip-email"

  su -s /bin/sh www-data -c "wp user create '${WP_USER}' '${WP_USER_EMAIL}'         --path=/var/www/html         --user_pass='${WP_USER_PASSWORD}'         --role=author"
  echo "[wordpress] install done."
fi

exec "$@"
