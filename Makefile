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
	@echo "  addon <addon_name> Restart instance and upgrade addon"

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

addon:
	@test -n "$(word 2,$(MAKECMDGOALS))" || { echo "Usage: make addon <addon_name>"; exit 1; }
	$(DOCKER_COMPOSE) up -d
	@until $(DOCKER) exec $(CONTAINER_DB) pg_isready -U $(DB_USER) -d postgres >/dev/null 2>&1; do sleep 1; done
	$(DOCKER) exec $(CONTAINER_ODOO) odoo --db_host=$(CONTAINER_DB) -d $(WEB_DB_NAME) -r $(DB_USER) -w $(DB_PASSWORD) -u $(word 2,$(MAKECMDGOALS)) --stop-after-init
	$(DOCKER_COMPOSE) restart $(CONTAINER_ODOO)

ifneq (,$(filter addon,$(MAKECMDGOALS)))
$(word 2,$(MAKECMDGOALS)):;@:
endif

odoo db:
	@:

.PHONY: help start stop restart console psql logs odoo db addon
