\
    ENV_FILE := srcs/.env
    COMPOSE := docker compose -f srcs/docker-compose.yml --env-file $(ENV_FILE)

    LOGIN := $(shell sed -n 's/^LOGIN=//p' $(ENV_FILE))
    DATA_DIR := /home/$(LOGIN)/data
    WP_DATA := $(DATA_DIR)/wordpress
    DB_DATA := $(DATA_DIR)/mariadb

    SECRET_DIR := secrets
    DB_ROOT_SECRET := $(SECRET_DIR)/db_root_password.txt
    DB_USER_SECRET := $(SECRET_DIR)/db_password.txt
    WP_ADMIN_SECRET := $(SECRET_DIR)/wp_admin_password.txt
    WP_USER_SECRET := $(SECRET_DIR)/wp_user_password.txt

    .PHONY: all up down clean fclean re secrets dirs

    all: up

    up: dirs secrets
    	$(COMPOSE) up -d --build

    down:
    	$(COMPOSE) down

    clean: down
    	$(COMPOSE) down --rmi local

    fclean: clean
    	@sudo rm -rf $(WP_DATA) $(DB_DATA)

    re: fclean all

    dirs:
    	@sudo mkdir -p $(WP_DATA) $(DB_DATA)
    	@sudo chown -R $(USER):$(USER) $(DATA_DIR)

    secrets:
    	@mkdir -p $(SECRET_DIR)
    	@test -f $(DB_ROOT_SECRET) || (tr -dc 'A-Za-z0-9' </dev/urandom | head -c 32 > $(DB_ROOT_SECRET))
    	@test -f $(DB_USER_SECRET) || (tr -dc 'A-Za-z0-9' </dev/urandom | head -c 32 > $(DB_USER_SECRET))
    	@test -f $(WP_ADMIN_SECRET) || (tr -dc 'A-Za-z0-9' </dev/urandom | head -c 32 > $(WP_ADMIN_SECRET))
    	@test -f $(WP_USER_SECRET) || (tr -dc 'A-Za-z0-9' </dev/urandom | head -c 32 > $(WP_USER_SECRET))
    	@chmod 600 $(SECRET_DIR)/*.txt
