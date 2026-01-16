### Architecture — `bw-api`

**Updates (2026-01-16)**

- Added observability stack (Grafana/Loki/Promtail) to high-level components.
- Linked to deeper NestJS API documentation (patterns + dependencies).

### High-level components

The backend is a **multi-service** system orchestrated by Docker Compose (`bw-api/docker/docker-compose*.yml`):

- **Caddy (`caddy`)**: reverse proxy / ingress
  - Local Caddyfile: `bw-api/docker/local/Caddyfile`
  - Staging Caddyfile: `bw-api/docker/staging/Caddyfile`
- **Hasura GraphQL Engine (`hasura`)** + **Postgres (`pg-hasura`)**
  - Schema/metadata in repo: `bw-api/data/hasura/`
- **NestJS API (`api`)**
  - Source: `bw-api/api/src/`
  - Runs via PM2 in container: `bw-api/api/pm2.json`
  - Deep dive: `docs/backend/nestjs-api.md`
- **Supertokens (`supertokens`)** + **Postgres (`pg-auth`)**
  - Authentication/session provider; the Nest API mounts Supertokens under `/auth` (see `bw-api/api/src/app.module.ts`)
- **Temporal (`temporal`)** + **Postgres (`pg_temporal`)**
  - Workflows in `bw-api/api/src/temporal/*`
- **Mongo (`mongo`)**
  - Used by `TestModule` only (see `bw-api/api/src/test/*`)
- **Observability stack (`loki`, `promtail`, `grafana`)**
  - Centralized logging: Promtail collects Docker container logs → Loki stores/indexes → Grafana provides UI
  - Access: `http://localhost:3001` or `https://logs.rockwellapp.com` (via Caddy)

### System boundaries (what owns what)

- **Hasura owns**: the primary data API and authorization at the GraphQL layer (tables, permissions, event triggers).
- **Nest API owns**:
  - Auth integration and session validation (`bw-api/api/src/auth/*`)
  - Hasura event trigger handling (see below)
  - File storage integration (Dropbox) + streaming responses (`bw-api/api/src/upload/*`, `bw-api/api/src/services/storage/*`)
  - Temporal client + worker bootstrapping (`bw-api/api/src/temporal/*`)

### Request/data flows

#### Client → Hasura (primary API)

- Client calls **Hasura GraphQL** at `hasura:8080/v1/graphql` (host port defaults in `bw-api/docker/.env`).
- Hasura validates JWT using `HASURA_GRAPHQL_JWT_SECRET` (default points at `http://api:3000/auth/jwt/jwks.json` in `bw-api/docker/.env`).
- Hasura enforces table permissions from metadata (example: `bw-api/data/hasura/metadata/databases/default/tables/public_users.yaml`).

#### Client → Nest API (auxiliary HTTP API)

- Nest app starts in `bw-api/api/src/main.ts` and listens on `API_PRIVATE_PORT` (default `3000`).
- CORS is restricted to `APP_HOST` (see `main.ts`).

Known HTTP endpoints implemented in controllers (see `docs/backend/api.md`):

- `GET /` (hello)
- `POST/GET /upload/*` (authenticated, file storage)
- `GET /user/calendar/:userId` (ICS calendar feed)
- `POST/GET/PATCH /test/*` (dev/test endpoints)

#### Hasura → Nest API (event triggers)

Hasura event triggers are configured in metadata YAML files and point to a webhook URL in `API_HASURA_EVENT_ENDPOINT`. Example for users:

- `bw-api/data/hasura/metadata/databases/default/tables/public_users.yaml`
  - triggers: `user-created`, `user-updated`, `user-deleted`
  - webhook: `webhook_from_env: API_HASURA_EVENT_ENDPOINT`
  - secret header: `api-auth: ${API_HASURA_SECRET}`

On the Nest side, services register handlers via `@TrackedHasuraEventHandler`, for example:

- `bw-api/api/src/user/user.service.ts`
- `bw-api/api/src/tenant/tenant.service.ts`
- `bw-api/api/src/document/document.service.ts`
- `bw-api/api/src/booking/booking.service.ts`
- `bw-api/api/src/series/series.service.ts`

**Security model:** the Hasura webhook requests must include the configured header name/value (`API_HASURA_SECRET_NAME` / `API_HASURA_SECRET`), and the Nest Hasura module is configured with those in `bw-api/api/src/app.module.ts`.

#### Nest API ↔ Hasura (admin GraphQL client)

Multiple services in the Nest app instantiate a `GraphQLClient('http://hasura:8080/v1/graphql')` with admin secret header:

- Example: `bw-api/api/src/auth/auth.service.ts`
- Example: `bw-api/api/src/user/user.service.ts`

This means the Nest API can perform privileged operations (e.g., create users, update bookings/documents) and should be treated as **high-trust** inside the docker network.

#### Nest API → Dropbox / SendGrid (third-party integrations)

- **Dropbox**: used as the file store (refresh-token flow, see `bw-api/api/src/services/storage/storage.provider.ts`)
- **SendGrid**: email delivery, used heavily by auth flows (see `bw-api/api/src/services/mail.service.ts`, and auth overrides in `bw-api/api/src/auth/auth.service.ts`)

#### Temporal workflows

- The Temporal **client** is provided by `TemporalProvider` connecting to `temporal:7233` (`bw-api/api/src/temporal/temporal.provider.ts`).
- The Temporal **worker** runs `bw-api/api/src/temporal/temporal.worker.ts` (PM2 process `temporal-worker`) and registers workflows under `bw-api/api/src/temporal/workflows/`.

### Failure modes (most important)

- **Hasura event triggers failing**: usually `401/403` (secret mismatch), `5xx` from Nest, or `timeout` (see retry config in metadata YAML).
- **Auth failures**: Supertokens core unreachable (`AUTH_CORE_HOST`), wrong `APP_HOST` (CORS), or Hasura JWT validation mismatch (`HASURA_GRAPHQL_JWT_SECRET` / JWKS endpoint).
- **Uploads failing**: Dropbox token/credentials invalid (`DROPBOX_*`), or large-file streaming/timeout issues.
- **Temporal failures**: worker not running, Temporal service not reachable, or workflows failing due to activity exceptions.
