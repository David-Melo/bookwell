### Configuration & environment — `bw-api`

**Updates (2026-01-16)**

- Added Grafana environment variables for centralized logging stack.
- Clarified `@golevelup/nestjs-hasura` default webhook endpoint and how it ties to `API_HASURA_EVENT_ENDPOINT`.
- Linked to `docs/backend/patterns.md` for Hasura trigger + webhook header best practices.

This doc describes how configuration is supplied to the stack and which environment variables are required.

### Sources of configuration

- **Docker Compose env file(s)**:
  - Local: `bw-api/docker/.env`
  - Staging: `bw-api/docker/staging.env`
- **Nest config loading**:
  - `ConfigModule.forRoot({ isGlobal: true })` in `bw-api/api/src/app.module.ts` loads environment variables into `process.env` / `ConfigService`.
  - Mongo URI is read via `ConfigService.get('MONGO_CONNECTION')` in `bw-api/api/src/app.module.ts`.

### Config precedence (what wins)

**Observed from code and compose usage:**

- If running via Docker Compose, the container environment is set from the compose file’s `environment:` section (which references variables from the `.env` file).
- Nest reads configuration primarily from **`process.env`** at runtime.

There is no custom layered config system (no `config/*.json`, no explicit precedence beyond environment variables).

### Environment variable reference

Values below are *names and meaning* (do not treat the committed `.env` values as safe defaults).

#### Global / app

| Variable | Used by | Purpose |
| --- | --- | --- |
| `APP_NAME` | `api` | Supertokens `appInfo.appName` |
| `APP_HOST` | `api` | CORS allowed origin (`main.ts`) and Supertokens `websiteDomain` |
| `NODE_ENV` | `api`, Hasura (indirect) | Enables Hasura managed metadata in Nest when `development` (`app.module.ts`) |

#### Nest API ports

| Variable | Used by | Purpose |
| --- | --- | --- |
| `API_PRIVATE_PORT` | `api` | Port Nest listens on inside container (`main.ts`) |
| `API_PUBLIC_PORT` | compose override | Host port mapping to `API_PRIVATE_PORT` |

#### Hasura + Postgres (primary DB)

| Variable | Used by | Purpose |
| --- | --- | --- |
| `HASURA_POSTGRES_DB` / `HASURA_POSTGRES_USER` / `HASURA_POSTGRES_PASS` | `pg-hasura`, `hasura` | Postgres credentials and database |
| `HASURA_POSTGRES_HOST` / `HASURA_POSTGRES_PORT` | `hasura` | Where Hasura reaches Postgres |
| `HASURA_POSTGRES_PUBLIC_PORT` | compose override | Host port mapping for Postgres (debug/admin) |
| `HASURA_PUBLIC_PORT` | compose override | Host port for Hasura |
| `HASURA_GRAPHQL_ADMIN_SECRET` | `hasura`, `api` | Hasura admin secret; Nest uses it for admin GraphQL calls |
| `HASURA_GRAPHQL_ENABLE_CONSOLE` | `hasura` | Enables Hasura web console |
| `HASURA_GRAPHQL_DEV_MODE` | `hasura` | Enables dev mode |
| `HASURA_GRAPHQL_ENABLED_LOG_TYPES` | `hasura` | Log categories |
| `HASURA_GRAPHQL_UNAUTHORIZED_ROLE` | `hasura` | Anonymous role (default in env is `guest`) |
| `HASURA_GRAPHQL_JWT_SECRET` | `hasura` | JWT validation config (in env, points to a JWKS URL under the Nest API’s `/auth` base path) |

**Note:** The repo config `bw-api/data/hasura/config.yaml` has `insecure_skip_tls_verify: true`, which is risky for non-local use.

#### Hasura event triggers (Hasura → Nest)

| Variable | Used by | Purpose |
| --- | --- | --- |
| `API_HASURA_EVENT_ENDPOINT` | `hasura` metadata + `api` | Webhook URL Hasura will POST event payloads to (configured in metadata YAML via `webhook_from_env`) |
| `API_HASURA_SECRET_NAME` | `api` | Header name the Nest Hasura module expects for webhook authentication (should match what Hasura sends) |
| `API_HASURA_SECRET` | `hasura` metadata + `api` | Header value for webhook authentication |

**Where this is wired:**

- Nest Hasura module config: `bw-api/api/src/app.module.ts` (`webhookConfig` + `managedMetaDataConfig`)
- Metadata event triggers: `bw-api/data/hasura/metadata/databases/default/tables/public_*.yaml`

**Important:** In the checked-in Hasura metadata YAML, the webhook header name is hardcoded to `api-auth` (example: `public_users.yaml`). Hasura will send `api-auth: <API_HASURA_SECRET>`. Ensure `API_HASURA_SECRET_NAME` is also set to `api-auth` (or adjust metadata accordingly).

**Where the webhook is received:** the route is provided by `@golevelup/nestjs-hasura` (not by a controller file in this repo). The default endpoint is `POST /hasura/events`, which matches the default `API_HASURA_EVENT_ENDPOINT` template in `bw-api/docker/.env`.

See also: `docs/backend/patterns.md` → “Hasura event triggers → Nest handlers”.

#### Mongo (test-only DB)

| Variable | Used by | Purpose |
| --- | --- | --- |
| `MONGO_CONNECTION` | `api` | Mongo connection URI used by Mongoose (`app.module.ts`) |
| `MONGO_PRIVATE_HOST` / `MONGO_PUBLIC_PORT` / `MONGO_DATABASE` / `MONGO_INITDB_ROOT_USERNAME` / `MONGO_INITDB_ROOT_PASSWORD` | compose | Compose builds `MONGO_CONNECTION` from these |

#### Supertokens (auth)

| Variable | Used by | Purpose |
| --- | --- | --- |
| `AUTH_CORE_HOST` | `api` | Supertokens Core connection URI (`AuthModule.forRoot`) |
| `AUTH_API_HOST` | `api` | Supertokens `apiDomain` (public URL clients should call) |
| `AUTH_FAKE_PASS` | `api` | Default password used when the system auto-provisions auth users from Hasura events (`user.service.ts`) |
| `AUTH_PUBLIC_PORT` | compose override | Host port mapping to Supertokens (3567 in container) |

Auth Postgres:

| Variable | Used by | Purpose |
| --- | --- | --- |
| `AUTH_POSTGRES_DB` / `AUTH_POSTGRES_USER` / `AUTH_POSTGRES_PASS` | `pg-auth`, `supertokens` | Auth DB credentials |
| `AUTH_POSTGRES_HOST` | `supertokens` | Where Supertokens reaches auth Postgres |
| `AUTH_POSTGRES_PUBLIC_PORT` | compose override | Host port mapping for auth Postgres |

#### Temporal

| Variable | Used by | Purpose |
| --- | --- | --- |
| `TEMPORAL_POSTGRES_USER` / `TEMPORAL_POSTGRES_PASS` | `pg_temporal`, `temporal` | Temporal DB credentials |
| `TEMPORAL_POSTGRES_PUBLIC_PORT` | compose override | Host port mapping for Temporal Postgres |
| `TEMPORAL_UI_PUBLIC_PORT` | env only | Present in env, but `temporal_ui` is commented out in compose |

#### Dropbox storage

| Variable | Used by | Purpose |
| --- | --- | --- |
| `DROPBOX_REFRESH_TOKEN` / `DROPBOX_APP_KEY` / `DROPBOX_APP_SECRET` | `api` | Dropbox OAuth refresh-token flow (`storage.provider.ts`) |

#### SendGrid email

| Variable | Used by | Purpose |
| --- | --- | --- |
| `SENDGRID_API_KEY` | `api` | API key (`mail.service.ts`) |
| `SENDGRID_API_LINK_TEMPLATE_ID` | `api` | Template used for password reset / invitation emails (`auth.service.ts`) |
| `SENDGRID_API_BASE_TEMPLATE_ID` | `api` | Present in env + passed to container; usage not found in current code |

#### Grafana / Loki (centralized logging)

| Variable | Used by | Purpose |
| --- | --- | --- |
| `GRAFANA_ADMIN_USER` | `grafana` | Admin username for Grafana UI login |
| `GRAFANA_ADMIN_PASSWORD` | `grafana` | Admin password for Grafana UI login |
| `GRAFANA_PUBLIC_PORT` | compose override | Host port mapping for Grafana (defaults to `3001`) |

**Note:** Loki and Promtail do not require additional environment variables; they use configuration files mounted into the containers (`bw-api/docker/loki/loki-config.yml` and `bw-api/docker/promtail/promtail-config.yml`).

### Dangerous / production-inappropriate settings (observed)

- **Committed secrets**: `bw-api/docker/.env` includes tokens/keys (Dropbox, SendGrid, etc.). Do not use as-is.
- **Hasura dev features**: `HASURA_GRAPHQL_ENABLE_CONSOLE=true` and `HASURA_GRAPHQL_DEV_MODE=true` are enabled in env templates.
- **TLS skipping**: `bw-api/data/hasura/config.yaml` sets `insecure_skip_tls_verify: true`.
