# Подключение переменных окружения из .env
include .env
export

# Корень проекта (текущая директория)
export PROJECT_ROOT := $(shell pwd)

# Строка подключения к БД (используется во всех migrate-целях)
DB_URL = postgres://${POSTGRES_USER}:${POSTGRES_PASSWORD}@todo-postgres:5432/${POSTGRES_DB}?sslmode=disable

# ---- Управление окружением (PostgreSQL) ----

env-up:
	@test -f .env || { echo "❌ Файл .env не найден"; exit 1; }
	@docker compose up -d todo-postgres
	@echo "✅ PostgreSQL запущен"

env-down:
	@docker compose down todo-postgres
	@echo "✅ PostgreSQL остановлен"

env-cleanup:
	@read -p "⚠️  Очистить все файлы volume окружения? Опасность утери данных. [y/N] " ans; \
	if [ "$$ans" = "y" ]; then \
		docker compose down todo-postgres && \
		rm -rf out/pgdata && \
		echo "✅ Файлы volume окружения удалены."; \
	else \
		echo "❌ Очистка отменена."; \
	fi

# ---- Работа с миграциями (golang-migrate) ----

migrate-create:
	@if [ -z "$(seq)" ]; then \
		echo "❌ Отсутствует параметр 'seq'. Пример: make migrate-create seq=init"; \
		exit 1; \
	fi
	docker compose run --rm todo-postgres-migration \
		create \
		-ext sql \
		-dir /migrations \
		-seq "$(seq)"

migrate-up:
	@make migrate-action action=up

migrate-down:
	@make migrate-action action=down

# Принудительная установка версии (сброс dirty-флага)
migrate-force:
	@if [ -z "$(version)" ]; then \
		echo "❌ Укажите версию: make migrate-force version=0"; \
		exit 1; \
	fi
	@docker compose run --rm todo-postgres-migration \
		-path /migrations \
		-database "$(DB_URL)" \
		force $(version)

# Общее действие для up/down (не вызывается напрямую)
migrate-action:
	@if [ -z "$(action)" ]; then \
		echo "❌ Отсутствует параметр 'action'. Пример: make migrate-action action=up"; \
		exit 1; \
	fi
	docker compose run --rm todo-postgres-migration \
		-path /migrations \
		-database "$(DB_URL)" \
		"$(action)"

# ---- Работа с пробросам портов для postgres ----

# Пробросить порты
env-port-forward:
	@docker compose up -d port-forwarder

# Убрать проброс портов
env-port-close:
	@docker compose down port-forwarder


# ---- Вспомогательные цели ----

.PHONY: env-up env-down env-cleanup migrate-create migrate-up migrate-down migrate-force migrate-action env-port-forward env-port-close
