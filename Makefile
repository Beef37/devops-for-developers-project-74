compose-build:
	docker compose build

compose-setup: prepare-env
	docker compose run --rm app make setup

compose-up: prepare-env
	docker compose up

compose-down:
	docker compose down

compose-test: ci

prepare-env:
	cp -n .env.example .env

ci: prepare-env
	docker compose -p blog-test -f docker-compose.yml up --build --abort-on-container-exit --exit-code-from app; \
	status=$$?; \
	docker compose -p blog-test -f docker-compose.yml down -v; \
	exit $$status

.PHONY: compose-build compose-setup compose-up compose-down compose-test prepare-env ci
