# HanziLab

HanziLab is an early-stage Chinese-learning app centered on daily practice:
spaced-repetition character review, reading, daily prompts, and streaks.

The project is currently a scaffold with design prototypes — the iOS app,
backend API, and database schema are being built out together.

## Repository layout

```text
HanziLab/
├── apps/
│   └── ios/                  # Swift iOS app (HanziLab.xcodeproj)
│       └── HanziLab/
│           ├── App/          # App entry point and dependency container
│           ├── Core/         # Preferences (theme, language) and localization
│           ├── DesignSystem/ # Color, typography, spacing, and radius tokens
│           ├── Features/     # Feature modules
│           └── Resources/    # Localizable.xcstrings (en / zh-Hans)
├── services/
│   └── api/                  # Python/FastAPI backend (modular monolith)
│       └── src/
│           ├── api/          # HTTP layer
│           ├── core/         # Shared configuration and infrastructure
│           └── modules/      # users, lexicon_srs, reading, streak, daily_prompt
├── db/
│   ├── schema/               # Supabase/PostgreSQL schema, in numbered files:
│   │                         # extensions, users/auth, lexicon/SRS, reading,
│   │                         # streak, and daily prompt
│   ├── migrations/           # Atlas migrations
│   └── atlas.hcl             # Atlas configuration
├── designs/                  # HTML design prototypes (daily prompt, learn/review,
│                             # reading, streak history, profile)
└── Makefile                  # Dev, lint, typecheck, and database commands
```

## iOS app

The Swift app supports light/dark themes and English / Simplified Chinese
localization, with a design system built on adaptive color tokens, typography
tokens (Dynamic Type, mixed Chinese/English text), and spacing/radius tokens.

Open `apps/ios/HanziLab.xcodeproj` in Xcode to build and run it.

## Backend API

The API is a Python 3.12 modular monolith built with FastAPI, SQLAlchemy
(async), asyncpg, and Pydantic settings, managed with
[uv](https://docs.astral.sh/uv/).

Create a `.env` file at the repository root with `DATABASE_URL` set, then:

```bash
make dev        # sync dependencies and run the API on http://localhost:8000
make lint       # ruff check
make typecheck  # mypy (strict)
```

## Database

The database is Supabase/PostgreSQL. The schema lives in `db/schema/` as
numbered SQL files, and migrations are managed with
[Atlas](https://atlasgo.io/):

```bash
make db-diff name=<change>  # generate a migration from schema changes
make db-apply               # apply migrations
make db-status              # show migration status
make db-validate            # validate migrations
```

These commands read `DATABASE_URL` from the root `.env` file.
