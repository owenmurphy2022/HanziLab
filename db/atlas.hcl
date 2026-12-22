variable "database_url" {
  type    = string
  default = "postgres://postgres:postgres@localhost:5432/hanzilab?sslmode=disable"
}

env "local" {
  src = [
    "file://schema/00_extensions.sql",
    "file://schema/01_users_auth.sql",
    "file://schema/02_lexicon_srs.sql",
    "file://schema/03_reading.sql",
    "file://schema/04_streak.sql",
    "file://schema/05_daily_prompt.sql",
  ]
  url = var.database_url
  dev = "docker://postgres/16/dev?search_path=public"
  
  migration {
    dir = "file://migrations"
    revisions_schema = "atlas_schema_revisions"
  }

  format {
    migrate {
      diff = "{{ sql . \"  \" }}"
    }
  }
}

env "supabase" {
  src = [
    "file://schema/00_extensions.sql",
    "file://schema/01_users_auth.sql",
    "file://schema/02_lexicon_srs.sql",
    "file://schema/03_reading.sql",
    "file://schema/04_streak.sql",
    "file://schema/05_daily_prompt.sql",
  ]
  url = getenv("DATABASE_URL")
  dev = "docker://postgres/16/dev?search_path=public"

  migration {
    dir = "file://migrations"
    revisions_schema = "atlas_schema_revisions"
  }

  format {
    migrate {
      diff = "{{ sql . \"  \" }}"
    }
  }
}
