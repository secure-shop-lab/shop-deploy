.PHONY: env up down logs ps reset admin

env:   ## Create or complete .env with random local secrets
	./scripts/init-env.sh

up: env ## Build images and start the stack
	docker compose up --build -d
	@echo "Shop: http://localhost:8080   Mail: http://localhost:8025"

down:  ## Stop the stack, keep data
	docker compose down

logs:  ## Follow logs
	docker compose logs -f

ps:    ## Show service status
	docker compose ps

reset: ## Stop and delete all local data
	docker compose down -v

# Creates (or promotes) an admin account. Asks for the email and password, so
# the password is never on the command line or in shell history.
admin: ## Create an admin account (stack must be running)
	@sh ./scripts/create-admin.sh
