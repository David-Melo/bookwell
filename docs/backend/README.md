### Backend docs — `api`

**Updates (2026-01-16)**

- Added Grafana/Loki centralized logging to key URLs table.
- Added a deeper NestJS API deep-dive doc, including dependency/version reference.
- Added a backend patterns doc (best-practice playbooks) and linked it.

This folder documents the backend stack under `./api/`.

### What this backend is and does

- **Hasura GraphQL + Postgres**: primary API surface and data model (migrations/metadata live in `api/data/hasura/`).
- **NestJS “API” service**: handles auth (Supertokens), Hasura event triggers/webhooks, file upload/download, and a few utility endpoints (`api/api/src/`).
- **Temporal**: workflow engine + worker (currently used by `test` endpoints and `src/temporal/*`).
- **Caddy**: reverse proxy in front of Hasura + the Nest API.

### Quickstart (local, Docker)

**Evidence:** docker stack is defined in `api/docker/docker-compose.yml` and `api/docker/docker-compose.override.yml`. There is no local-run command documented in `api/README.md` yet, so the commands below are the standard way to run these compose files.

From repo root:

```bash
cd api/docker

# Start the full local stack (uses ./docker/.env)
docker compose --env-file ./.env -f docker-compose.yml -f docker-compose.override.yml up -d --build
```

To stop:

```bash
cd api/docker
docker compose -f docker-compose.yml -f docker-compose.override.yml down
```

**Warning:** `api/docker/.env` contains real-looking tokens/keys. Treat it as a template; rotate/replace secrets for any real deployment.

### Key URLs / ports (local defaults)

Ports come from `api/docker/.env` + `api/docker/docker-compose.override.yml`.

| Component | URL (host) | Notes |
| --- | --- | --- |
| **Hasura GraphQL Engine** | `http://localhost:${HASURA_PUBLIC_PORT}` (default `8080`) | Admin secret: `HASURA_GRAPHQL_ADMIN_SECRET` |
| **Nest API (direct)** | `http://localhost:${API_PUBLIC_PORT}` (default `9000`) | Container listens on `API_PRIVATE_PORT` (default `3000`) |
| **Supertokens Core (direct)** | `http://localhost:${AUTH_PUBLIC_PORT}` (default `9001`) | Used by `AuthModule.forRoot` |
| **Hasura Console container** | `http://localhost:9695` | Provided by override compose (`hasura-console`) |
| **Grafana (centralized logs)** | `http://localhost:${GRAFANA_PUBLIC_PORT}` (default `3001`) or `https://logs.rockwellapp.com` | Credentials: `GRAFANA_ADMIN_USER` / `GRAFANA_ADMIN_PASSWORD` |
| **MongoDB** | `mongodb://localhost:${MONGO_PUBLIC_PORT}` (default `9011`) | Used by `TestModule` |
| **Postgres (Hasura)** | `postgres://localhost:${HASURA_POSTGRES_PUBLIC_PORT}` (default `9010`) | Data volume: `api/data/pg-hasura/` |
| **Postgres (Temporal)** | `postgres://localhost:${TEMPORAL_POSTGRES_PUBLIC_PORT}` (default `9012`) | Data volume: `api/data/pg_temporal/` |
| **Postgres (Auth / Supertokens)** | `postgres://localhost:${AUTH_POSTGRES_PUBLIC_PORT}` (default `9013`) | Data volume: `api/data/pg-auth/` |
| **Caddy** | `http://localhost` (80) / `https://localhost` (443) | Reverse-proxies based on Caddyfile |

### Where to look first in code

- **Implementation patterns (best practices)**: `docs/backend/patterns.md`
- **Nest bootstrap**: `api/api/src/main.ts`
- **Module wiring**: `api/api/src/app.module.ts`
- **NestJS patterns & dependencies (deep dive)**: `docs/backend/nestjs-api.md`
- **Auth (Supertokens)**: `api/api/src/auth/*`
- **Hasura event handlers**: `api/api/src/*/*.service.ts` (look for `@TrackedHasuraEventHandler`)
- **Uploads + storage**: `api/api/src/upload/*` and `api/api/src/services/storage/*`
- **Temporal**: `api/api/src/temporal/*`
- **Hasura migrations/metadata**: `api/data/hasura/migrations/` and `api/data/hasura/metadata/`

### Common workflows

- **Add/modify Hasura schema**
  - Edit SQL migrations under `api/data/hasura/migrations/default/*/up.sql`
  - Apply via `hasura-console` container (see `docs/backend/data-and-storage.md`)
- **Add a Hasura event trigger + handler**
  - Add trigger metadata under `api/data/hasura/metadata/databases/default/tables/*.yaml`
  - Add a handler in the Nest app using `@TrackedHasuraEventHandler` in the relevant service (example: `api/api/src/user/user.service.ts`)
- **Add an HTTP endpoint to the Nest API**
  - Create a controller under `api/api/src/**/**.controller.ts`
  - Wire module into `AppModule` if needed
- **Run the Temporal worker**
  - Locally in Docker: `api` container runs `pm2-runtime pm2.json` (see `api/api/pm2.json`)
  - Outside Docker: run `yarn worker:start` in `api/api/`
