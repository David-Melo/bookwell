### Glossary — `bw-api`

| Term | Meaning in this repo |
| --- | --- |
| **Hasura** | GraphQL Engine (`hasura` container) providing the main API over Postgres, plus permissions and event triggers. |
| **Metadata (Hasura)** | YAML configuration describing tables/permissions/triggers/functions/etc. Stored in `bw-api/data/hasura/metadata/`. |
| **Migrations (Hasura)** | SQL migrations applied to the Hasura Postgres DB. Stored in `bw-api/data/hasura/migrations/`. |
| **Event trigger (Hasura)** | A configured webhook fired on insert/update/delete for a table. Configured in table metadata YAML under `bw-api/data/hasura/metadata/databases/default/tables/`. |
| **Nest API** | The Node/NestJS service in `bw-api/api/` that handles auth, uploads, Hasura event handling, and Temporal integration. Runs as container `api`. |
| **Supertokens** | Auth/session provider. “Core” runs as container `supertokens` with DB `pg-auth`; the Nest app runs the middleware and guards. |
| **Session (Supertokens)** | Cookie-based auth session verified by `AuthGuard` (`bw-api/api/src/auth/auth.guard.ts`). |
| **Hasura claims** | JWT claims under `https://hasura.io/jwt/claims` used by Hasura to assign roles and identity. Injected into sessions by `auth.service.ts`. |
| **Temporal** | Workflow engine (`temporal` container) and worker/client code under `bw-api/api/src/temporal/`. |
| **Task queue** | Temporal task queue name. In this repo, the worker uses `testqueue` (see `temporal.worker.ts`). |
| **Dropbox storage** | External object store used for uploads; client created via refresh token in `storage.provider.ts`. |
| **Caddy** | Reverse proxy container `caddy` routing hostnames to `hasura` and `api`. |
