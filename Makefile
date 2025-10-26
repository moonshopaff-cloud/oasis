# Variables
COMPOSE ?= docker-compose
SUPABASE ?= supabase
SUPABASE_DIR := supabase
EDGE_DIR := edge/functions
FRONTEND_DIR := frontend_flutter

.PHONY: init up down migrate seed backup restore test build-web deploy deploy-functions lint fmt

init:
	@echo ">> Checking local prerequisites and generating .env if missing"
	@./scripts/gen_env_local.sh

up:
	$(COMPOSE) up -d

down:
	$(COMPOSE) down

migrate:
	$(SUPABASE) migration up --env-file .env --project-dir $(SUPABASE_DIR)

seed:
	bash ./scripts/seed_dev.sh

backup:
	bash ./scripts/backup_db.sh

restore:
	@if [ -z "$(FILE)" ]; then \
		echo "Usage: make restore FILE=path/to/backup.sql"; \
		exit 1; \
	fi
	bash ./scripts/restore_db.sh $(FILE)

test:
	$(SUPABASE) tests run --project-dir $(SUPABASE_DIR)
	cd $(EDGE_DIR) && deno task test
	cd $(FRONTEND_DIR) && flutter test

build-web:
	cd $(FRONTEND_DIR) && flutter build web

deploy:
	@echo ">> Triggering CD pipeline (placeholder)"

deploy-functions:
	$(SUPABASE) functions deploy export_user_data delete_user_data support_ticket --project-dir $(SUPABASE_DIR)
