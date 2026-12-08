DOCKER          = docker
DOCKER_COMPOSE  = $(DOCKER) compose
CONTAINER_ODOO  = odoo
CONTAINER_DB    = odoo-postgres

WEB_DB_NAME    ?= odoo_development
DB_USER        ?= odoo
DB_PASSWORD    ?= myodoo

help:
	@echo "Available targets"
	@echo "  start          Start the compose with daemon"
	@echo "  stop           Stop the compose"
	@echo "  restart        Restart the compose"
	@echo "  console        Odoo interactive console"
	@echo "  psql           PostgreSQL interactive shell"
	@echo "  logs odoo      Follow logs of the odoo container"
	@echo "  logs db        Follow logs of the postgresql container"

start:
	$(DOCKER_COMPOSE) up -d

stop:
	$(DOCKER_COMPOSE) down

restart:
	$(DOCKER_COMPOSE) restart

console:
	$(DOCKER) exec -it $(CONTAINER_ODOO) odoo shell --db_host=$(CONTAINER_DB) -d $(WEB_DB_NAME) -r $(DB_USER) -w $(DB_PASSWORD)

psql:
	$(DOCKER) exec -it $(CONTAINER_DB) psql -U $(DB_USER) -d $(WEB_DB_NAME)

define log_target
@if [ "$(1)" = "odoo" ]; then \
	$(DOCKER_COMPOSE) logs -f $(CONTAINER_ODOO); \
elif [ "$(1)" = "db" ]; then \
	$(DOCKER_COMPOSE) logs -f $(CONTAINER_DB); \
else \
	echo "Invalid logs target. Use 'make logs odoo' or 'make logs db'."; \
fi
endef

logs:
	$(call log_target,$(word 2,$(MAKECMDGOALS)))

odoo db:
	@:

.PHONY: help start stop restart console psql logs odoo db
