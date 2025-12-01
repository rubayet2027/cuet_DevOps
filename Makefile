# =============================================================================
# CUET CSE Fest DevOps Hackathon - Makefile
# =============================================================================
# Complete DevOps automation for the ecommerce backend + gateway project.
#
# Architecture:
#   Client → Gateway (5921 exposed) → Backend (3847 internal) → MongoDB (27017 internal)
#
# Quick Start:
#   make dev-up       - Start development environment with hot-reload
#   make prod-up      - Start production environment
#   make help         - Show all available commands
#
# Best Practices Applied:
# ✓ Separate dev and prod configurations
# ✓ Data persistence with named volumes
# ✓ Network isolation (only gateway exposed)
# ✓ Health checks and dependency management
# ✓ Resource limits in production
# ✓ Comprehensive cleanup commands
# =============================================================================

# -----------------------------------------------------------------------------
# Configuration
# -----------------------------------------------------------------------------
SHELL := /bin/bash
.DEFAULT_GOAL := help

# Docker Compose files
DEV_COMPOSE := docker/compose.development.yaml
PROD_COMPOSE := docker/compose.production.yaml

# Project names
PROJECT_NAME := cuet-ecom
DEV_PROJECT := $(PROJECT_NAME)-dev
PROD_PROJECT := $(PROJECT_NAME)-prod

# Container names
DEV_BACKEND := backend-dev
DEV_GATEWAY := gateway-dev
DEV_MONGO := mongo-dev
PROD_BACKEND := backend-prod
PROD_GATEWAY := gateway-prod
PROD_MONGO := mongo-prod

# Ports
GATEWAY_PORT := 5921
BACKEND_PORT := 3847

# Colors for output
GREEN := \033[0;32m
YELLOW := \033[1;33m
RED := \033[0;31m
BLUE := \033[0;34m
CYAN := \033[0;36m
NC := \033[0m

# Timestamp for backups
TIMESTAMP := $(shell date +%Y%m%d_%H%M%S)

# =============================================================================
# DEVELOPMENT COMMANDS
# =============================================================================

.PHONY: dev-up
dev-up: ## 🚀 Start development environment with hot-reload
	@echo "$(GREEN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(GREEN)  Starting Development Environment...$(NC)"
	@echo "$(GREEN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@docker compose -p $(DEV_PROJECT) -f $(DEV_COMPOSE) up --build -d
	@echo ""
	@echo "$(GREEN)✓ Development environment started!$(NC)"
	@echo "$(CYAN)  Gateway:  http://localhost:$(GATEWAY_PORT)$(NC)"
	@echo "$(CYAN)  Health:   http://localhost:$(GATEWAY_PORT)/health$(NC)"
	@echo "$(CYAN)  Products: http://localhost:$(GATEWAY_PORT)/api/products$(NC)"
	@echo ""
	@echo "$(YELLOW)Tip: Run 'make dev-logs' to view logs$(NC)"

.PHONY: dev-down
dev-down: ## 🛑 Stop development environment
	@echo "$(YELLOW)Stopping development environment...$(NC)"
	@docker compose -p $(DEV_PROJECT) -f $(DEV_COMPOSE) down
	@echo "$(GREEN)✓ Development environment stopped.$(NC)"

.PHONY: dev-restart
dev-restart: ## 🔄 Restart development environment
	@echo "$(YELLOW)Restarting development environment...$(NC)"
	@docker compose -p $(DEV_PROJECT) -f $(DEV_COMPOSE) restart
	@echo "$(GREEN)✓ Development environment restarted.$(NC)"

.PHONY: dev-logs
dev-logs: ## 📋 View development logs (follow mode)
	@docker compose -p $(DEV_PROJECT) -f $(DEV_COMPOSE) logs -f

.PHONY: dev-ps
dev-ps: ## 📊 Show running development containers
	@docker compose -p $(DEV_PROJECT) -f $(DEV_COMPOSE) ps

.PHONY: dev-build
dev-build: ## 🔨 Build development containers
	@echo "$(GREEN)Building development images...$(NC)"
	@docker compose -p $(DEV_PROJECT) -f $(DEV_COMPOSE) build
	@echo "$(GREEN)✓ Development images built.$(NC)"

.PHONY: dev-shell
dev-shell: ## 🐚 Open shell in backend dev container
	@docker exec -it $(DEV_BACKEND) sh

# =============================================================================
# PRODUCTION COMMANDS
# =============================================================================

.PHONY: prod-up
prod-up: ## 🚀 Start production environment
	@echo "$(GREEN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(GREEN)  Starting Production Environment...$(NC)"
	@echo "$(GREEN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@docker compose -p $(PROD_PROJECT) -f $(PROD_COMPOSE) up --build -d
	@echo ""
	@echo "$(GREEN)✓ Production environment started!$(NC)"
	@echo "$(CYAN)  Gateway: http://localhost:$(GATEWAY_PORT)$(NC)"
	@echo ""
	@echo "$(YELLOW)Tip: Run 'make prod-logs' to view logs$(NC)"

.PHONY: prod-down
prod-down: ## 🛑 Stop production environment
	@echo "$(YELLOW)Stopping production environment...$(NC)"
	@docker compose -p $(PROD_PROJECT) -f $(PROD_COMPOSE) down
	@echo "$(GREEN)✓ Production environment stopped.$(NC)"

.PHONY: prod-restart
prod-restart: ## 🔄 Restart production environment
	@echo "$(YELLOW)Restarting production environment...$(NC)"
	@docker compose -p $(PROD_PROJECT) -f $(PROD_COMPOSE) restart
	@echo "$(GREEN)✓ Production environment restarted.$(NC)"

.PHONY: prod-logs
prod-logs: ## 📋 View production logs (follow mode)
	@docker compose -p $(PROD_PROJECT) -f $(PROD_COMPOSE) logs -f

.PHONY: prod-ps
prod-ps: ## 📊 Show running production containers
	@docker compose -p $(PROD_PROJECT) -f $(PROD_COMPOSE) ps

.PHONY: prod-build
prod-build: ## 🔨 Build production containers
	@echo "$(GREEN)Building production images...$(NC)"
	@docker compose -p $(PROD_PROJECT) -f $(PROD_COMPOSE) build
	@echo "$(GREEN)✓ Production images built.$(NC)"

# =============================================================================
# BUILD COMMANDS
# =============================================================================

.PHONY: build
build: ## 🔨 Build all Docker images (dev + prod)
	@echo "$(GREEN)Building all Docker images...$(NC)"
	@echo ""
	@echo "$(CYAN)Building development images...$(NC)"
	@docker compose -p $(DEV_PROJECT) -f $(DEV_COMPOSE) build
	@echo ""
	@echo "$(CYAN)Building production images...$(NC)"
	@docker compose -p $(PROD_PROJECT) -f $(PROD_COMPOSE) build
	@echo ""
	@echo "$(GREEN)✓ All images built successfully!$(NC)"

.PHONY: build-no-cache
build-no-cache: ## 🔨 Build all images without cache
	@echo "$(GREEN)Building all images without cache...$(NC)"
	@docker compose -p $(DEV_PROJECT) -f $(DEV_COMPOSE) build --no-cache
	@docker compose -p $(PROD_PROJECT) -f $(PROD_COMPOSE) build --no-cache
	@echo "$(GREEN)✓ All images rebuilt from scratch.$(NC)"

# =============================================================================
# LOGGING & MONITORING
# =============================================================================

.PHONY: logs
logs: ## 📋 View logs (auto-detects running environment)
	@if docker compose -p $(DEV_PROJECT) -f $(DEV_COMPOSE) ps -q 2>/dev/null | grep -q .; then \
		echo "$(CYAN)Showing development logs...$(NC)"; \
		docker compose -p $(DEV_PROJECT) -f $(DEV_COMPOSE) logs -f; \
	elif docker compose -p $(PROD_PROJECT) -f $(PROD_COMPOSE) ps -q 2>/dev/null | grep -q .; then \
		echo "$(CYAN)Showing production logs...$(NC)"; \
		docker compose -p $(PROD_PROJECT) -f $(PROD_COMPOSE) logs -f; \
	else \
		echo "$(RED)No running containers found.$(NC)"; \
	fi

.PHONY: logs-backend
logs-backend: ## 📋 View backend logs only
	@docker logs -f $(DEV_BACKEND) 2>/dev/null || docker logs -f $(PROD_BACKEND) 2>/dev/null || echo "$(RED)Backend not running.$(NC)"

.PHONY: logs-gateway
logs-gateway: ## 📋 View gateway logs only
	@docker logs -f $(DEV_GATEWAY) 2>/dev/null || docker logs -f $(PROD_GATEWAY) 2>/dev/null || echo "$(RED)Gateway not running.$(NC)"

.PHONY: logs-mongo
logs-mongo: ## 📋 View MongoDB logs only
	@docker logs -f $(DEV_MONGO) 2>/dev/null || docker logs -f $(PROD_MONGO) 2>/dev/null || echo "$(RED)MongoDB not running.$(NC)"

# =============================================================================
# SHELL ACCESS
# =============================================================================

.PHONY: shell-backend
shell-backend: ## 🐚 Open shell in backend container
	@docker exec -it $(DEV_BACKEND) sh 2>/dev/null || docker exec -it $(PROD_BACKEND) sh 2>/dev/null || echo "$(RED)Backend not running.$(NC)"

.PHONY: shell-gateway
shell-gateway: ## 🐚 Open shell in gateway container
	@docker exec -it $(DEV_GATEWAY) sh 2>/dev/null || docker exec -it $(PROD_GATEWAY) sh 2>/dev/null || echo "$(RED)Gateway not running.$(NC)"

.PHONY: shell-mongo
shell-mongo: ## 🐚 Open MongoDB shell
	@docker exec -it $(DEV_MONGO) mongosh -u root -p rootpassword 2>/dev/null || \
		docker exec -it $(PROD_MONGO) mongosh -u root -p rootpassword 2>/dev/null || \
		echo "$(RED)MongoDB not running.$(NC)"

.PHONY: backend-shell
backend-shell: shell-backend ## Alias for shell-backend

.PHONY: gateway-shell
gateway-shell: shell-gateway ## Alias for shell-gateway

.PHONY: mongo-shell
mongo-shell: shell-mongo ## Alias for shell-mongo

# =============================================================================
# BACKEND DEVELOPMENT
# =============================================================================

.PHONY: backend-build
backend-build: ## 🔨 Build backend TypeScript locally
	@echo "$(GREEN)Building backend TypeScript...$(NC)"
	@cd backend && npm run build
	@echo "$(GREEN)✓ Backend built.$(NC)"

.PHONY: backend-install
backend-install: ## 📦 Install backend dependencies locally
	@echo "$(GREEN)Installing backend dependencies...$(NC)"
	@cd backend && npm install
	@echo "$(GREEN)✓ Dependencies installed.$(NC)"

.PHONY: backend-type-check
backend-type-check: ## ✅ Type check backend code
	@echo "$(GREEN)Type checking backend...$(NC)"
	@cd backend && npm run type-check
	@echo "$(GREEN)✓ Type check passed.$(NC)"

.PHONY: backend-dev
backend-dev: ## 🔧 Run backend in local dev mode (not Docker)
	@echo "$(CYAN)Starting backend in local dev mode...$(NC)"
	@cd backend && npm run dev

# =============================================================================
# DATABASE COMMANDS
# =============================================================================

.PHONY: db-reset
db-reset: ## ⚠️  Reset MongoDB database (WARNING: deletes all data)
	@echo "$(RED)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(RED)  WARNING: This will delete ALL data in MongoDB!$(NC)"
	@echo "$(RED)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@read -p "Are you sure? Type 'yes' to confirm: " confirm && [ "$$confirm" = "yes" ] || exit 1
	@docker exec $(DEV_MONGO) mongosh -u root -p rootpassword --eval "db.dropDatabase()" 2>/dev/null || \
		docker exec $(PROD_MONGO) mongosh -u root -p rootpassword --eval "db.dropDatabase()" 2>/dev/null || \
		echo "$(RED)MongoDB not running.$(NC)"
	@echo "$(GREEN)✓ Database reset complete.$(NC)"

.PHONY: db-backup
db-backup: ## 💾 Backup MongoDB database
	@echo "$(GREEN)Creating MongoDB backup...$(NC)"
	@mkdir -p backups
	@docker exec $(DEV_MONGO) mongodump --username root --password rootpassword --out /tmp/backup 2>/dev/null && \
		docker cp $(DEV_MONGO):/tmp/backup ./backups/backup_$(TIMESTAMP) 2>/dev/null || \
		(docker exec $(PROD_MONGO) mongodump --username root --password rootpassword --out /tmp/backup && \
		docker cp $(PROD_MONGO):/tmp/backup ./backups/backup_$(TIMESTAMP)) 2>/dev/null || \
		echo "$(RED)MongoDB not running.$(NC)"
	@echo "$(GREEN)✓ Backup saved to backups/backup_$(TIMESTAMP)$(NC)"

.PHONY: db-restore
db-restore: ## 💾 Restore MongoDB from latest backup
	@echo "$(GREEN)Restoring MongoDB from backup...$(NC)"
	@LATEST=$$(ls -td backups/*/ 2>/dev/null | head -1); \
	if [ -z "$$LATEST" ]; then \
		echo "$(RED)No backups found.$(NC)"; \
		exit 1; \
	fi; \
	docker cp "$$LATEST" $(DEV_MONGO):/tmp/restore 2>/dev/null && \
		docker exec $(DEV_MONGO) mongorestore --username root --password rootpassword /tmp/restore 2>/dev/null || \
		(docker cp "$$LATEST" $(PROD_MONGO):/tmp/restore && \
		docker exec $(PROD_MONGO) mongorestore --username root --password rootpassword /tmp/restore) 2>/dev/null
	@echo "$(GREEN)✓ Database restored.$(NC)"

# =============================================================================
# CLEANUP COMMANDS
# =============================================================================

.PHONY: clean
clean: ## 🧹 Remove all containers and networks (preserves volumes/data)
	@echo "$(YELLOW)Cleaning up containers and networks...$(NC)"
	-@docker compose -p $(DEV_PROJECT) -f $(DEV_COMPOSE) down --remove-orphans 2>/dev/null
	-@docker compose -p $(PROD_PROJECT) -f $(PROD_COMPOSE) down --remove-orphans 2>/dev/null
	@echo "$(GREEN)✓ Cleanup complete. Data volumes preserved.$(NC)"

.PHONY: clean-all
clean-all: ## 🧹 Remove containers, networks, volumes, and images
	@echo "$(RED)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(RED)  WARNING: This will delete ALL data including MongoDB!$(NC)"
	@echo "$(RED)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@read -p "Are you sure? Type 'yes' to confirm: " confirm && [ "$$confirm" = "yes" ] || exit 1
	-@docker compose -p $(DEV_PROJECT) -f $(DEV_COMPOSE) down -v --rmi local --remove-orphans 2>/dev/null
	-@docker compose -p $(PROD_PROJECT) -f $(PROD_COMPOSE) down -v --rmi local --remove-orphans 2>/dev/null
	@echo "$(GREEN)✓ Full cleanup complete.$(NC)"

.PHONY: clean-volumes
clean-volumes: ## 🧹 Remove all project volumes (WARNING: deletes data)
	@echo "$(RED)WARNING: This will delete all MongoDB data!$(NC)"
	@read -p "Are you sure? Type 'yes' to confirm: " confirm && [ "$$confirm" = "yes" ] || exit 1
	-@docker volume rm cuet-mongo-data-dev 2>/dev/null
	-@docker volume rm cuet-mongo-data-prod 2>/dev/null
	@echo "$(GREEN)✓ Volumes removed.$(NC)"

.PHONY: clean-images
clean-images: ## 🧹 Remove project Docker images
	@echo "$(YELLOW)Removing project images...$(NC)"
	-@docker rmi cuet-backend:prod cuet-gateway:prod 2>/dev/null
	-@docker rmi $(DEV_PROJECT)-backend $(DEV_PROJECT)-gateway 2>/dev/null
	-@docker rmi $(PROD_PROJECT)-backend $(PROD_PROJECT)-gateway 2>/dev/null
	@echo "$(GREEN)✓ Project images removed.$(NC)"

.PHONY: prune
prune: ## 🧹 Deep clean Docker system (unused images, containers, networks)
	@echo "$(YELLOW)Pruning Docker system...$(NC)"
	@docker system prune -f
	@echo "$(GREEN)✓ Docker system pruned.$(NC)"

.PHONY: prune-all
prune-all: ## 🧹 Deep clean including volumes (DANGEROUS)
	@echo "$(RED)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(RED)  WARNING: This removes ALL unused Docker resources!$(NC)"
	@echo "$(RED)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@read -p "Are you sure? Type 'yes' to confirm: " confirm && [ "$$confirm" = "yes" ] || exit 1
	@docker system prune -af --volumes
	@echo "$(GREEN)✓ Full Docker prune complete.$(NC)"

# =============================================================================
# HEALTH & STATUS
# =============================================================================

.PHONY: doctor
doctor: ## 🩺 Check environment versions and dependencies
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(CYAN)  Environment Doctor$(NC)"
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo ""
	@echo "$(BLUE)Docker:$(NC)"
	@docker --version 2>/dev/null && echo "  $(GREEN)✓ Docker installed$(NC)" || echo "  $(RED)✗ Docker not found$(NC)"
	@echo ""
	@echo "$(BLUE)Docker Compose:$(NC)"
	@docker compose version 2>/dev/null && echo "  $(GREEN)✓ Docker Compose installed$(NC)" || echo "  $(RED)✗ Docker Compose not found$(NC)"
	@echo ""
	@echo "$(BLUE)Node.js:$(NC)"
	@node --version 2>/dev/null && echo "  $(GREEN)✓ Node.js installed$(NC)" || echo "  $(YELLOW)⚠ Node.js not found (optional for Docker-only usage)$(NC)"
	@echo ""
	@echo "$(BLUE)npm:$(NC)"
	@npm --version 2>/dev/null && echo "  $(GREEN)✓ npm installed$(NC)" || echo "  $(YELLOW)⚠ npm not found (optional for Docker-only usage)$(NC)"
	@echo ""
	@echo "$(BLUE)Make:$(NC)"
	@make --version 2>/dev/null | head -1 && echo "  $(GREEN)✓ Make installed$(NC)" || echo "  $(RED)✗ Make not found$(NC)"
	@echo ""
	@echo "$(BLUE)curl:$(NC)"
	@curl --version 2>/dev/null | head -1 && echo "  $(GREEN)✓ curl installed$(NC)" || echo "  $(YELLOW)⚠ curl not found (needed for API testing)$(NC)"
	@echo ""
	@echo "$(BLUE)Docker Daemon:$(NC)"
	@docker info >/dev/null 2>&1 && echo "  $(GREEN)✓ Docker daemon running$(NC)" || echo "  $(RED)✗ Docker daemon not running$(NC)"
	@echo ""
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"

.PHONY: status
status: ## 📊 Show status of all containers
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(CYAN)  Development Environment$(NC)"
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	-@docker compose -p $(DEV_PROJECT) -f $(DEV_COMPOSE) ps 2>/dev/null || echo "  Not running"
	@echo ""
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(CYAN)  Production Environment$(NC)"
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	-@docker compose -p $(PROD_PROJECT) -f $(PROD_COMPOSE) ps 2>/dev/null || echo "  Not running"

.PHONY: ps
ps: status ## Alias for status

.PHONY: health
health: ## ❤️  Check health of running services
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(CYAN)  Service Health Check$(NC)"
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo ""
	@echo "$(BLUE)Gateway Health:$(NC)"
	@curl -sf http://localhost:$(GATEWAY_PORT)/health && echo " $(GREEN)✓ Healthy$(NC)" || echo " $(RED)✗ Not responding$(NC)"
	@echo ""
	@echo "$(BLUE)Backend Health (via Gateway):$(NC)"
	@curl -sf http://localhost:$(GATEWAY_PORT)/api/health && echo " $(GREEN)✓ Healthy$(NC)" || echo " $(RED)✗ Not responding$(NC)"
	@echo ""

.PHONY: images
images: ## 🖼️  Show Docker images
	@echo "$(CYAN)Project Docker Images:$(NC)"
	@docker images | grep -E "cuet|REPOSITORY" || echo "No project images found"

.PHONY: volumes
volumes: ## 💾 Show Docker volumes
	@echo "$(CYAN)Project Docker Volumes:$(NC)"
	@docker volume ls | grep -E "cuet|DRIVER" || echo "No project volumes found"

.PHONY: networks
networks: ## 🌐 Show Docker networks
	@echo "$(CYAN)Project Docker Networks:$(NC)"
	@docker network ls | grep -E "cuet|NETWORK" || echo "No project networks found"

# =============================================================================
# TESTING COMMANDS
# =============================================================================

.PHONY: test-api
test-api: ## 🧪 Test API endpoints
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(CYAN)  API Endpoint Tests$(NC)"
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo ""
	@echo "$(BLUE)1. Gateway Health Check:$(NC)"
	@curl -s http://localhost:$(GATEWAY_PORT)/health | jq . 2>/dev/null || curl -s http://localhost:$(GATEWAY_PORT)/health || echo "$(RED)Failed$(NC)"
	@echo ""
	@echo "$(BLUE)2. Backend Health (via Gateway):$(NC)"
	@curl -s http://localhost:$(GATEWAY_PORT)/api/health | jq . 2>/dev/null || curl -s http://localhost:$(GATEWAY_PORT)/api/health || echo "$(RED)Failed$(NC)"
	@echo ""
	@echo "$(BLUE)3. List Products:$(NC)"
	@curl -s http://localhost:$(GATEWAY_PORT)/api/products | jq . 2>/dev/null || curl -s http://localhost:$(GATEWAY_PORT)/api/products || echo "$(RED)Failed$(NC)"
	@echo ""

.PHONY: test-create-product
test-create-product: ## 🧪 Create a test product
	@echo "$(GREEN)Creating test product...$(NC)"
	@curl -s -X POST http://localhost:$(GATEWAY_PORT)/api/products \
		-H "Content-Type: application/json" \
		-d '{"name": "Test Product $(TIMESTAMP)", "price": 99.99}' | jq . 2>/dev/null || \
		curl -s -X POST http://localhost:$(GATEWAY_PORT)/api/products \
		-H "Content-Type: application/json" \
		-d '{"name": "Test Product", "price": 99.99}'
	@echo ""

.PHONY: test-security
test-security: ## 🔒 Test network security (backend/mongo should NOT be accessible)
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(CYAN)  Security Tests$(NC)"
	@echo "$(CYAN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo ""
	@echo "$(BLUE)Testing: Direct backend access (should FAIL)...$(NC)"
	@if curl -sf --connect-timeout 2 http://localhost:$(BACKEND_PORT)/api/health >/dev/null 2>&1; then \
		echo "$(RED)✗ SECURITY ISSUE: Backend is accessible on port $(BACKEND_PORT)!$(NC)"; \
		exit 1; \
	else \
		echo "$(GREEN)✓ PASS: Backend is NOT directly accessible (as expected)$(NC)"; \
	fi
	@echo ""
	@echo "$(BLUE)Testing: Direct MongoDB access (should FAIL)...$(NC)"
	@if curl -sf --connect-timeout 2 http://localhost:27017 >/dev/null 2>&1; then \
		echo "$(RED)✗ SECURITY ISSUE: MongoDB is accessible on port 27017!$(NC)"; \
		exit 1; \
	else \
		echo "$(GREEN)✓ PASS: MongoDB is NOT directly accessible (as expected)$(NC)"; \
	fi
	@echo ""
	@echo "$(GREEN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(GREEN)  All security tests passed!$(NC)"
	@echo "$(GREEN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"

.PHONY: test-all
test-all: test-api test-security ## 🧪 Run all tests

# =============================================================================
# QUICK ALIASES
# =============================================================================

.PHONY: up
up: dev-up ## Alias for dev-up

.PHONY: down
down: dev-down ## Alias for dev-down

.PHONY: restart
restart: dev-restart ## Alias for dev-restart

# =============================================================================
# HELP
# =============================================================================

.PHONY: help
help: ## 📖 Show this help message
	@echo ""
	@echo "$(GREEN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(GREEN)  CUET CSE Fest DevOps Hackathon - Command Reference$(NC)"
	@echo "$(GREEN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo ""
	@echo "$(YELLOW)Development Commands:$(NC)"
	@grep -E '^(dev-|backend-)[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(CYAN)%-22s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "$(YELLOW)Production Commands:$(NC)"
	@grep -E '^prod-[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(CYAN)%-22s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "$(YELLOW)Build Commands:$(NC)"
	@grep -E '^build[a-zA-Z_-]*:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(CYAN)%-22s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "$(YELLOW)Database Commands:$(NC)"
	@grep -E '^db-[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(CYAN)%-22s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "$(YELLOW)Logs & Monitoring:$(NC)"
	@grep -E '^(logs|status|health|ps|images|volumes|networks)[a-zA-Z_-]*:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(CYAN)%-22s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "$(YELLOW)Shell Access:$(NC)"
	@grep -E '^shell-[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(CYAN)%-22s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "$(YELLOW)Testing:$(NC)"
	@grep -E '^test-[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(CYAN)%-22s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "$(YELLOW)Cleanup:$(NC)"
	@grep -E '^(clean|prune)[a-zA-Z_-]*:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(CYAN)%-22s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "$(GREEN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(GREEN)Quick Start:$(NC)"
	@echo "  make dev-up          # Start development with hot-reload"
	@echo "  make prod-up         # Start production environment"
	@echo "  make test-all        # Run all tests"
	@echo "  make status          # Check running containers"
	@echo "$(GREEN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"

