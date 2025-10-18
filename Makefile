# =========================
# Makefile - Los Robles
# =========================
# Requiere Docker Compose v2 (docker compose ...)
# .env en la raíz se carga automáticamente por Compose.

# -------- Config --------
PROJECT_NAME ?= los-robles
DOCKER ?= docker
COMPOSE := $(DOCKER) compose

BASE := docker-compose.yml
DEV  := docker-compose.dev.yml
PROD := docker-compose.prod.yml
TESTS := docker-compose.tests.yml   # override del runner de pruebas

# Para distinguir stacks en 'docker ps' y evitar colisiones:
STACK_DEV  := $(PROJECT_NAME)-dev
STACK_PROD := $(PROJECT_NAME)-prod

# Puertos internos (dentro de la red de Docker) derivados de .env existente
# - En DEV: Vite usa FRONTEND_PORT (p.ej. 5173)
# - En PROD: Nginx del frontend escucha INTERNAMENTE en 80 (aunque expongas FRONTEND_PROD_PORT hacia fuera)
FRONTEND_INTERNAL_PORT_DEV  := $(FRONTEND_PORT)
FRONTEND_INTERNAL_PORT_PROD := 80
BACKEND_INTERNAL_PORT       := $(BACKEND_PORT)

.DEFAULT_GOAL := help

# -------- Helpers --------
define _banner
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "  $(1)"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
endef

# =====================================================
# DEV
# =====================================================
.PHONY: dev-build
dev-build: ## Construye imágenes para desarrollo
	$(call _banner,"Build DEV")
	$(COMPOSE) -p $(STACK_DEV) -f $(BASE) -f $(DEV) build

.PHONY: dev-up
dev-up: ## Sube el stack de desarrollo (con build)
	$(call _banner,"Up DEV")
	$(COMPOSE) -p $(STACK_DEV) -f $(BASE) -f $(DEV) up -d --build

.PHONY: dev-down
dev-down: ## Baja el stack de desarrollo
	$(call _banner,"Down DEV")
	$(COMPOSE) -p $(STACK_DEV) -f $(BASE) -f $(DEV) down

.PHONY: dev-logs
dev-logs: ## Muestra logs de desarrollo (seguimiento)
	$(call _banner,"Logs DEV -Ctrl+C para salir-")
	$(COMPOSE) -p $(STACK_DEV) -f $(BASE) -f $(DEV) logs -f --tail=200

.PHONY: dev-ps
dev-ps: ## Lista contenedores de desarrollo
	$(COMPOSE) -p $(STACK_DEV) -f $(BASE) -f $(DEV) ps

.PHONY: dev-restart
dev-restart: ## Reinicia servicios de desarrollo (sin rebuild)
	$(call _banner,"Restart DEV")
	$(COMPOSE) -p $(STACK_DEV) -f $(BASE) -f $(DEV) restart

# =====================================================
# PROD
# =====================================================
.PHONY: prod-build
prod-build: ## Construye imágenes para producción
	$(call _banner,"Build PROD")
	$(COMPOSE) -p $(STACK_PROD) -f $(BASE) -f $(PROD) build

.PHONY: prod-up
prod-up: ## Sube el stack de producción (con build)
	$(call _banner,"Up PROD")
	$(COMPOSE) -p $(STACK_PROD) -f $(BASE) -f $(PROD) up -d --build

.PHONY: prod-down
prod-down: ## Baja el stack de producción
	$(call _banner,"Down PROD")
	$(COMPOSE) -p $(STACK_PROD) -f $(BASE) -f $(PROD) down

.PHONY: prod-logs
prod-logs: ## Muestra logs de producción (seguimiento)
	$(call _banner,"Logs PROD (Ctrl+C para salir)")
	$(COMPOSE) -p $(STACK_PROD) -f $(BASE) -f $(PROD) logs -f --tail=200

.PHONY: prod-ps
prod-ps: ## Lista contenedores de producción
	$(COMPOSE) -p $(STACK_PROD) -f $(BASE) -f $(PROD) ps

.PHONY: prod-restart
prod-restart: ## Reinicia servicios de producción (sin rebuild)
	$(call _banner,"Restart PROD")
	$(COMPOSE) -p $(STACK_PROD) -f $(BASE) -f $(PROD) restart

# =====================================================
# TESTS (Runner único: Vitest + C# + Playwright)
# =====================================================
# Compose combos con override de tests
TESTS_COMPOSE_DEV  := $(COMPOSE) -p $(STACK_DEV)  -f $(BASE) -f $(DEV)  -f $(TESTS)
TESTS_COMPOSE_PROD := $(COMPOSE) -p $(STACK_PROD) -f $(BASE) -f $(PROD) -f $(TESTS)

.PHONY: test-build
test-build: ## Construye la imagen del runner de pruebas
	$(call _banner,"Build TESTS")
	$(TESTS_COMPOSE_DEV) build tests

# --- DEV ---
.PHONY: test-all-dev-up
test-all-dev-up: ## Sube stack DEV (oracle + backend + frontend) sin el runner
	$(call _banner,"Up DEV (stack para tests)")
	$(COMPOSE) -p $(STACK_DEV) -f $(BASE) -f $(DEV) up -d --build

.PHONY: test-all-dev
test-all-dev: ## Ejecuta Vitest + Verificador C# + Playwright contra DEV
	$(call _banner,"RUN ALL TESTS (DEV)")
	FRONTEND_INTERNAL_PORT=$(FRONTEND_INTERNAL_PORT_DEV) \
	BACKEND_INTERNAL_PORT=$(BACKEND_INTERNAL_PORT) \
	$(TESTS_COMPOSE_DEV) run --rm tests

.PHONY: test-all-dev-down
test-all-dev-down: ## Baja stack DEV + runner de pruebas
	$(call _banner,"Down DEV + TESTS")
	-$(TESTS_COMPOSE_DEV) down

.PHONY: test-logs-dev
test-logs-dev: ## Logs del runner de pruebas (DEV)
	$(call _banner,"Logs TESTS (DEV) - Ctrl+C para salir")
	$(TESTS_COMPOSE_DEV) logs -f --tail=200 tests

.PHONY: test-ps-dev
test-ps-dev: ## Lista contenedores del stack DEV incluyendo el runner (si existe)
	@echo "== DEV (base) ==" ; \
	$(COMPOSE) -p $(STACK_DEV) -f $(BASE) -f $(DEV) ps || true ; \
	echo ; \
	echo "== DEV (con tests) ==" ; \
	$(TESTS_COMPOSE_DEV) ps || true

.PHONY: sh-tests-dev
sh-tests-dev: ## Shell dentro del runner (DEV)
	$(DOCKER) exec -it $$( $(TESTS_COMPOSE_DEV) ps -q tests ) bash || true

# --- PROD ---
.PHONY: test-all-prod-up
test-all-prod-up: ## Sube stack PROD (oracle + backend + frontend) sin el runner
	$(call _banner,"Up PROD (stack para tests)")
	$(COMPOSE) -p $(STACK_PROD) -f $(BASE) -f $(PROD) up -d --build

.PHONY: test-all-prod
test-all-prod: ## Ejecuta Vitest + Verificador C# + Playwright contra PROD interno
	$(call _banner,"RUN ALL TESTS (PROD)")
	FRONTEND_INTERNAL_PORT=$(FRONTEND_INTERNAL_PORT_PROD) \
	BACKEND_INTERNAL_PORT=$(BACKEND_INTERNAL_PORT) \
	$(TESTS_COMPOSE_PROD) run --rm tests

.PHONY: test-all-prod-down
test-all-prod-down: ## Baja stack PROD + runner de pruebas
	$(call _banner,"Down PROD + TESTS")
	-$(TESTS_COMPOSE_PROD) down

.PHONY: test-logs-prod
test-logs-prod: ## Logs del runner de pruebas (PROD)
	$(call _banner,"Logs TESTS (PROD) - Ctrl+C para salir")
	$(TESTS_COMPOSE_PROD) logs -f --tail=200 tests

.PHONY: test-ps-prod
test-ps-prod: ## Lista contenedores del stack PROD incluyendo el runner (si existe)
	@echo "== PROD (base) ==" ; \
	$(COMPOSE) -p $(STACK_PROD) -f $(BASE) -f $(PROD) ps || true ; \
	echo ; \
	echo "== PROD (con tests) ==" ; \
	$(TESTS_COMPOSE_PROD) ps || true

.PHONY: sh-tests-prod
sh-tests-prod: ## Shell dentro del runner (PROD)
	$(DOCKER) exec -it $$( $(TESTS_COMPOSE_PROD) ps -q tests ) bash || true

# =====================================================
# Utilidades
# =====================================================
.PHONY: ps
ps: ## Lista contenedores de DEV y PROD (base)
	@echo "== DEV ==" ; \
	$(COMPOSE) -p $(STACK_DEV) -f $(BASE) -f $(DEV) ps || true ; \
	echo ; \
	echo "== PROD ==" ; \
	$(COMPOSE) -p $(STACK_PROD) -f $(BASE) -f $(PROD) ps || true

.PHONY: ps-tests
ps-tests: ## Lista contenedores incluyendo overrides de tests (DEV y PROD)
	@echo "== DEV + TESTS ==" ; \
	$(TESTS_COMPOSE_DEV) ps || true ; \
	echo ; \
	echo "== PROD + TESTS ==" ; \
	$(TESTS_COMPOSE_PROD) ps || true

.PHONY: clean
clean: ## Elimina contenedores e imágenes de ambos stacks (NO volúmenes)
	$(call _banner,"Clean (sin volúmenes)")
	-$(COMPOSE) -p $(STACK_DEV) -f $(BASE) -f $(DEV) down --rmi local
	-$(COMPOSE) -p $(STACK_PROD) -f $(BASE) -f $(PROD) down --rmi local
	# También intentamos bajar el runner si existe
	-$(TESTS_COMPOSE_DEV) down --rmi local || true
	-$(TESTS_COMPOSE_PROD) down --rmi local || true

.PHONY: clean-volumes
clean-volumes: ## Elimina TODO incluyendo volúmenes (¡destructivo!)
	$(call _banner,"Clean con volúmenes (destructivo)")
	-$(COMPOSE) -p $(STACK_DEV) -f $(BASE) -f $(DEV) down --rmi local -v
	-$(COMPOSE) -p $(STACK_PROD) -f $(BASE) -f $(PROD) down --rmi local -v
	# También intentamos bajar el runner si existe
	-$(TESTS_COMPOSE_DEV) down --rmi local -v || true
	-$(TESTS_COMPOSE_PROD) down --rmi local -v || true

.PHONY: pull
pull: ## Hace pull de imágenes base (útil en CI)
	$(call _banner,"Pull base images")
	$(DOCKER) pull node:20-bullseye || true
	$(DOCKER) pull nginx:1.27-alpine || true
	$(DOCKER) pull gvenzl/oracle-xe:18-slim || true
	# Imagen base del runner (Playwright)
	$(DOCKER) pull mcr.microsoft/playwright:v1.48.0-jammy || true

# Abrir shells rápidos (comodines)
.PHONY: sh-backend-dev
sh-backend-dev: ## Shell en backend (DEV)
	$(DOCKER) exec -it $$( $(COMPOSE) -p $(STACK_DEV) -f $(BASE) -f $(DEV) ps -q backend ) sh || true

.PHONY: sh-frontend-dev
sh-frontend-dev: ## Shell en frontend (DEV)
	$(DOCKER) exec -it $$( $(COMPOSE) -p $(STACK_DEV) -f $(BASE) -f $(DEV) ps -q frontend ) sh || true

.PHONY: sh-oracle-dev
sh-oracle-dev: ## Shell en Oracle (DEV)
	$(DOCKER) exec -it $$( $(COMPOSE) -p $(STACK_DEV) -f $(BASE) -f $(DEV) ps -q oracle ) bash || true

# -------- Ayuda --------
.PHONY: help
help: ## Muestra esta ayuda
	@grep -E '^[a-zA-Z0-9\._-]+:.*?## .+$$' $(MAKEFILE_LIST) \
	| sort \
	| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}'
