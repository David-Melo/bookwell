### Patterns (best practices) — `bw-api`

**Updates (2026-01-16)**

- Added a single place to document recurring Hasura + NestJS implementation patterns used in this repo.

This file is meant to be linked from other docs when describing “how to do X safely” in this backend.

### Hasura patterns

#### Pattern: Hasura migrations (schema changes)

- **Where**: `bw-api/data/hasura/migrations/default/<timestamp>_<name>/{up.sql,down.sql}`
- **Why**: Hasura treats Postgres schema changes as part of your deployable artifact. Migrations are replayable and reviewable.
- **How**
  - Put *forward* SQL in `up.sql` and the reversible change (when possible) in `down.sql`.
  - Prefer additive changes (new columns/tables) over destructive changes (drops) unless the migration plan explicitly includes cleanup.
- **Apply**: use the Hasura CLI in the `hasura-console` container (`bw-api/docker/hasura-console/run.sh`) and run `hasura migrate apply` + `hasura metadata apply` as needed.

#### Pattern: Hasura table metadata (relationships, permissions, triggers)

- **Where**
  - Metadata root (v3): `bw-api/data/hasura/metadata/` (see `version.yaml`)
  - Database sources: `bw-api/data/hasura/metadata/databases/databases.yaml`
  - Table list: `bw-api/data/hasura/metadata/databases/default/tables/tables.yaml`
  - Per-table files: `bw-api/data/hasura/metadata/databases/default/tables/public_*.yaml`
- **Why**: Metadata is the source-of-truth for:
  - Relationships (object/array)
  - Permissions per role
  - Event triggers per table
- **How**
  - Make permissions explicit per role and keep them aligned with JWT claims (see `docs/backend/auth.md`).
  - Keep `tables.yaml` as an include list and make changes in the per-table YAML where possible (minimizes merge conflicts).

#### Pattern: Hasura permissions

- **Where**: inside each per-table metadata YAML (e.g. `public_users.yaml`).
- **How**
  - Use `set:` to derive audit columns (`created_by`, `updated_by`) from claims like `x-hasura-user-id` where appropriate.
  - Keep “guest/unauthorized” access explicit. In env templates, Hasura’s unauthorized role is `guest` (`HASURA_GRAPHQL_UNAUTHORIZED_ROLE`).

#### Pattern: Hasura event triggers → Nest handlers

There are two valid ways to keep triggers in sync:

1. **Committed metadata (explicit YAML)** (what this repo already has):
   - Triggers live in per-table YAML (e.g. `public_users.yaml`) and point to `webhook_from_env: API_HASURA_EVENT_ENDPOINT`.
2. **Managed metadata generation** (dev-only, via Nest):
   - The Nest app can write/merge trigger metadata if `managedMetaDataConfig` is enabled (see `docs/backend/nestjs-api.md`).

**In both cases:**

- **Webhook URL** comes from env: `API_HASURA_EVENT_ENDPOINT` (default: `http://api:3000/hasura/events` in `bw-api/docker/.env`).
- **Secret header** in committed metadata is currently `api-auth: <API_HASURA_SECRET>`; ensure `API_HASURA_SECRET_NAME=api-auth` so Nest verifies the same header.
- **Handler implementation pattern** in Nest:
  - Add `@TrackedHasuraEventHandler({ triggerName, tableName, definition })` on a service method.
  - Keep handlers small and idempotent (Hasura retries are enabled in metadata; duplicate deliveries can happen).

#### Pattern: Hasura functions

- **Where**
  - Metadata function includes: `bw-api/data/hasura/metadata/databases/default/functions/functions.yaml`
  - Function metadata files: `bw-api/data/hasura/metadata/databases/default/functions/public_*.yaml`
  - SQL definitions usually come from migrations (functions must exist in Postgres before Hasura can track them).
- **How**
  - Define/alter functions via migrations (SQL), then ensure Hasura tracks them via metadata.

### NestJS API patterns

See also: `docs/backend/nestjs-api.md` (deep dive, dependency versions, Hasura integration details).

#### Pattern: API modules (feature boundaries)

- **Where**: `bw-api/api/src/<feature>/`
- **Typical shape**
  - `*.module.ts`: owns wiring for the feature
  - `*.controller.ts`: HTTP surface (if any)
  - `*.service.ts`: business logic / integrations
- **Guideline**
  - If a feature is only invoked by Hasura triggers, keep it as a “service-only module” (no controllers) and import it into `AppModule`.

#### Pattern: API services (DI-first, testable units)

- Prefer `@Injectable()` services and inject external clients via providers.
- Use **factory providers** when a client needs env secrets + caching:
  - Dropbox client provider: `bw-api/api/src/services/storage/storage.provider.ts`
  - Temporal client provider: `bw-api/api/src/temporal/temporal.provider.ts`

#### Pattern: API ↔ Hasura integration

- **Event handlers**: `@TrackedHasuraEventHandler(...)` methods in services.
- **Admin GraphQL calls**:
  - Several services call Hasura as admin using `GraphQLClient('http://hasura:8080/v1/graphql')` with `x-hasura-admin-secret` (examples: `auth.service.ts`, `user.service.ts`).
  - Treat these paths as high-trust and be careful with error handling; failures will surface as Hasura trigger retries.

#### Pattern: Temporal workers

This repo runs Temporal in a **separate worker process** (not the same process as the HTTP server):

- Worker entrypoint: `bw-api/api/src/temporal/temporal.worker.ts`
- Started in Docker via PM2: `bw-api/api/pm2.json` (app `temporal-worker`)
- Client used by services: `bw-api/api/src/temporal/temporal.provider.ts` + `temporal.service.ts`

**Guideline**

- Keep workflow code deterministic (Temporal requirement) and move side effects into activities (`bw-api/api/src/temporal/workflows/test/test.activities.ts`).
