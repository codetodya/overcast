.PHONY: up down migrate migrate-down migrate-version migrate-force test build run

DATABASE_URL ?= postgres://overcast:overcast@localhost:5435/overcast?sslmode=disable
TEST_DATABASE_URL ?= postgres://overcast:overcast@localhost:5434/overcast_test?sslmode=disable

up:
	docker compose up -d

down:
	docker compose down

migrate:
	DATABASE_URL="$(DATABASE_URL)" go run ./cmd/migrate up

migrate-down:
	DATABASE_URL="$(DATABASE_URL)" go run ./cmd/migrate down

migrate-version:
	DATABASE_URL="$(DATABASE_URL)" go run ./cmd/migrate version

migrate-force:
	@test -n "$(V)" || (echo "Usage: make migrate-force V=<version>" && exit 1)
	DATABASE_URL="$(DATABASE_URL)" go run ./cmd/migrate force $(V)

test:
	TEST_DATABASE_URL="$(TEST_DATABASE_URL)" go test ./... -v -count=1

build:
	go build -o server ./cmd/server

run:
	DATABASE_URL="$(DATABASE_URL)" go run ./cmd/server
