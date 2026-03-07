.PHONY: up down migrate migrate-test test build run

DATABASE_URL ?= postgres://overcast:overcast@localhost:5432/overcast?sslmode=disable
TEST_DATABASE_URL ?= postgres://overcast:overcast@localhost:5434/overcast_test?sslmode=disable

up:
	docker compose up -d

down:
	docker compose down

migrate:
	@for f in migrations/*.up.sql; do \
		echo "Running $$f..."; \
		psql "$(DATABASE_URL)" -f "$$f" 2>&1 || true; \
	done

migrate-test:
	@for f in migrations/*.up.sql; do \
		echo "Running $$f..."; \
		psql "$(TEST_DATABASE_URL)" -f "$$f" 2>&1 || true; \
	done

test:
	TEST_DATABASE_URL="$(TEST_DATABASE_URL)" go test ./... -v -count=1

build:
	go build -o server ./cmd/server

run:
	DATABASE_URL="$(DATABASE_URL)" go run ./cmd/server
