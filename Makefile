.PHONY: env up down logs ps reset

env:   ## Create .env with random local passwords
	./scripts/init-env.sh

up: env ## Build images and start the stack
	docker compose up --build -d
	@echo "Shop: http://localhost:8080"

down:  ## Stop the stack, keep data
	docker compose down

logs:  ## Follow logs
	docker compose logs -f

ps:    ## Show service status
	docker compose ps

reset: ## Stop and delete all local data
	docker compose down -v
