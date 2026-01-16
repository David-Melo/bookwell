### Data & storage — `bw-api`

**Updates (2026-01-16)**

- Linked to `docs/backend/patterns.md` for Hasura migrations/metadata/functions/permissions patterns.

This backend uses **multiple datastores** plus external object storage.

### Datastores at a glance

| Store | Service | What it stores | Evidence |
| --- | --- | --- | --- |
| **Postgres (Hasura DB)** | `pg-hasura` | Primary relational data model (tenants/users/bookings/documents/etc.) | `bw-api/data/hasura/migrations/default/*` |
| **MongoDB** | `mongo` | Test/dev documents used by `TestModule` | `bw-api/api/src/test/*` |
| **Postgres (Supertokens)** | `pg-auth` | Auth/session data for Supertokens Core | `bw-api/docker/docker-compose.yml` (`pg-auth`, `supertokens`) |
| **Postgres (Temporal)** | `pg_temporal` | Temporal persistence | `bw-api/docker/docker-compose.yml` (`pg_temporal`, `temporal`) |
| **Dropbox** | external | File/object storage for uploads | `bw-api/api/src/services/storage/*` |

### Hasura Postgres: schema, migrations, metadata

#### Where schema lives

- **Migrations**: `bw-api/data/hasura/migrations/default/`
  - Each migration folder contains `up.sql` / `down.sql`.
- **Metadata**: `bw-api/data/hasura/metadata/`
  - Table permissions, relationships, event triggers, functions, etc.
- **Hasura CLI config**: `bw-api/data/hasura/config.yaml`

See also: `docs/backend/patterns.md` → “Hasura migrations”, “Hasura table metadata”, “Hasura functions”, “Hasura permissions”.

#### Applying migrations/metadata locally

The repo includes a dedicated `hasura-console` container:

- Docker build: `bw-api/docker/hasura-console/Dockerfile`
- Runtime script: `bw-api/docker/hasura-console/run.sh`

That script can:

- Apply migrations + metadata when `HASURA_CONSOLE_MIGRATE=true`
- Apply seeds when `HASURA_CONSOLE_SEED=true`
- Run `hasura console` when `HASURA_CONSOLE_RUN=true`

**Seed directory status:** `bw-api/data/hasura/seeds/` exists but is currently empty.

#### Database initialization

The Hasura Postgres container mounts `bw-api/docker/pg-hasura/` as init scripts. The included script:

- `bw-api/docker/pg-hasura/01_init_schema.sh` creates `pgcrypto` extension in `public` schema.

### Hasura event triggers (data → side effects)

Hasura table triggers are defined in metadata YAML and call the Nest API webhook. Example files:

- `bw-api/data/hasura/metadata/databases/default/tables/public_users.yaml`
- `bw-api/data/hasura/metadata/databases/default/tables/public_tenants.yaml`
- `bw-api/data/hasura/metadata/databases/default/tables/public_bookings.yaml`
- `bw-api/data/hasura/metadata/databases/default/tables/public_booking_series.yaml`
- `bw-api/data/hasura/metadata/databases/default/tables/public_documents.yaml`

Each uses:

- `webhook_from_env: API_HASURA_EVENT_ENDPOINT`
- header name/value from env (default header name in metadata files is `api-auth`, value from `API_HASURA_SECRET`)

### MongoDB (test-only)

The Nest API connects to Mongo via:

- `MongooseModule.forRootAsync` using env `MONGO_CONNECTION` (`bw-api/api/src/app.module.ts`)
- Test schema: `bw-api/api/src/test/test.schema.ts`

Endpoints exist under `/test/*` (see `docs/backend/api.md`). There is no evidence of Mongo being used for core product data; treat it as dev/test functionality.

### Dropbox storage (uploads)

The upload feature stores and retrieves files from Dropbox.

Key code:

- OAuth refresh token flow and client caching: `bw-api/api/src/services/storage/storage.provider.ts`
- Put/get/delete/thumbnail streaming: `bw-api/api/src/services/storage/storage.service.ts`
- HTTP endpoints: `bw-api/api/src/upload/upload.controller.ts`

Notes:

- Uploads generate a unique name with a `yyyyMMdd` suffix.
- File paths are rooted at `/${asset_path}/...` where `asset_path` comes from request metadata.

### Backups & restore (what exists vs what’s missing)

**No automated backup/restore scripts were found** in this repo for any datastore.

Suggested operational approach (standard tooling; not provided by this repo):

- **Postgres**: use `pg_dump` / `pg_restore` against the exposed host ports (when enabled by override compose).
- **Mongo**: use `mongodump` / `mongorestore` if Mongo contains anything important for your environment.

**Warning:** The compose setup persists data in `bw-api/data/*` volumes. Treat that folder as sensitive and include it in your host-level backup strategy if you rely on it.
