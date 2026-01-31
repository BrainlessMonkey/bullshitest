# DEV_DOC — Inception

## Prerequisites (host VM)
- Debian minimal VM (no GUI required)
- Docker Engine
- Docker Compose v2 (`docker compose`)

## Repository layout
- `Makefile` at root
- `srcs/docker-compose.yml`
- `srcs/.env`
- `srcs/requirements/<service>/Dockerfile`
- `srcs/requirements/<service>/conf/`
- `srcs/requirements/<service>/tools/`

## Build and run
- `make` builds and launches the stack
- `make down` stops it
- `make clean` removes containers/images created by the compose project
- `make fclean` also removes persisted data in `/home/<login>/data`

## Useful commands
- `docker compose -f srcs/docker-compose.yml --env-file srcs/.env ps`
- `docker compose -f srcs/docker-compose.yml --env-file srcs/.env logs -f`
- `docker compose -f srcs/docker-compose.yml --env-file srcs/.env exec nginx nginx -t`
- `docker compose -f srcs/docker-compose.yml --env-file srcs/.env exec mariadb mariadb -u<user> -p <db>`

## Persistence
Data is stored on the host under:
- `/home/<login>/data/mariadb`
- `/home/<login>/data/wordpress`

## PID 1 note
Entrypoints use `exec` to replace PID 1 with the service process.
No infinite loops (`tail -f`, `sleep infinity`, `while true`) are used.
