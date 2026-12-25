SHELL := /bin/bash

.PHONY: db-diff db-apply db-status db-validate dev lint typecheck api-sync

.env:
	@test -f .env || (echo "Missing .env; create .env at repo root and set DATABASE_URL." >&2; exit 1)

db-diff: .env
	@set -a; source .env; set +a; cd db && atlas migrate diff "$${name:-update}" --env supabase

db-apply: .env
	@set -a; source .env; set +a; cd db && atlas migrate apply --env supabase --allow-dirty

db-status: .env
	@set -a; source .env; set +a; cd db && atlas migrate status --env supabase

db-validate: .env
	@set -a; source .env; set +a; cd db && atlas migrate validate --env supabase

api-sync:
	cd services/api && uv sync

dev: .env api-sync
	@set -a; source .env; set +a; cd services/api && uv run uvicorn hanzilab_api.main:app --reload --host 0.0.0.0 --port 8000

lint: api-sync
	cd services/api && uv run ruff check src

typecheck: api-sync
	cd services/api && uv run mypy
