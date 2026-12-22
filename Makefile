SHELL := /bin/bash

.PHONY: db-diff db-apply db-status db-validate

.env:
	@test -f .env || (echo "Missing .env; copy infra/env.example to .env and set DATABASE_URL." >&2; exit 1)

db-diff: .env
	@set -a; source .env; set +a; atlas migrate diff "$${name:-update}" --env supabase

db-apply: .env
	@set -a; source .env; set +a; atlas migrate apply --env supabase

db-status: .env
	@set -a; source .env; set +a; atlas migrate status --env supabase

db-validate: .env
	@set -a; source .env; set +a; atlas migrate validate --env supabase
