# USER_DOC — Inception

## Services
- NGINX: HTTPS reverse proxy and static file server for WordPress (port 443 only)
- WordPress: PHP-FPM service (FastCGI on port 9000 inside the Docker network)
- MariaDB: database service (port 3306 inside the Docker network)

## Start / Stop
- Start (build + run): `make`
- Stop: `make down`
- Restart: `make re`

## Access
- Website: https://<login>.42.fr
- WordPress admin: https://<login>.42.fr/wp-admin

## Credentials
Secrets are generated locally by the Makefile (not stored in Git):
- `secrets/db_root_password.txt`
- `secrets/db_password.txt`
- `secrets/wp_admin_password.txt`
- `secrets/wp_user_password.txt`

Non-secret settings are in `srcs/.env`.

## Check services
- `docker ps`
- `docker compose -f srcs/docker-compose.yml --env-file srcs/.env logs -f`
- `docker exec -it mariadb mariadb -uroot -p`
- `docker exec -it wordpress php -v`
- `docker exec -it nginx nginx -t`
