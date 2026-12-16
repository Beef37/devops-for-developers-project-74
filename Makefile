compose-build:
	docker compose build

compose-setup:
	docker compose run --rm app make setup

compose-up:
	docker compose up

compose-down:
	docker compose down

compose-test:
	docker compose -f docker-compose.yml up --abort-on-container-exit --exit-code-from app

.PHONY: compose-build compose-setup compose-up compose-down compose-test

ci:
	docker compose -f docker-compose.yml up --build --abort-on-container-exit --exit-code-from app

.PHONY: ci
