### NestJS API deep dive — `bw-api/api`

**Updates (2026-01-16)**

- Added deeper explanation of the NestJS app structure and lifecycle.
- Documented `bw-api/api/package.json` dependencies (with versions) and what each enables.
- Documented `bw-api/package.json` tooling dependencies (with versions) that affect backend dev/release workflows.
- Expanded documentation of `@golevelup/nestjs-hasura` (managed metadata generation + webhook endpoint).
- Added references to `docs/backend/patterns.md` for day-to-day "how we do it" playbooks.

### What this service is responsible for

The NestJS service (`bw-api/api/`) is the **high-trust "glue" service** in this system:

- **Auth**: Supertokens middleware + session verification + Hasura claims injection (`bw-api/api/src/auth/*`)
- **Hasura event processing**: handles table insert/update/delete triggers via `@golevelup/nestjs-hasura` (`bw-api/api/src/*/*.service.ts`)
- **Uploads**: authenticated endpoints that store/stream files from Dropbox (`bw-api/api/src/upload/*`, `bw-api/api/src/services/storage/*`)
- **Temporal**: workflow client + worker bootstrapping (`bw-api/api/src/temporal/*`)
- **A few utility endpoints**: `/`, `/test/*`, `/user/calendar/*` (see `docs/backend/api.md`)

See also: `docs/backend/patterns.md` for best-practice playbooks (Hasura migrations/metadata/triggers + API module/service/worker patterns).

### NestJS structure & patterns used in this repo

#### Entrypoint and bootstrap

- **Entrypoint**: `bw-api/api/src/main.ts`
  - Creates a `NestExpressApplication`
  - Enables CORS for `APP_HOST` only
  - Registers `SupertokensExceptionFilter` globally
  - Listens on `API_PRIVATE_PORT` (default `3000`)

#### Root module composition (`AppModule`)

Root wiring is in `bw-api/api/src/app.module.ts`:

- `ConfigModule.forRoot({ isGlobal: true })` makes env config available everywhere.
- `MongooseModule.forRootAsync(...)` configures Mongo using `MONGO_CONNECTION`.
- `AuthModule.forRoot(...)` is a **DynamicModule** that wires Supertokens config via injection token.
- `HasuraModule.forRoot(...)` wires Hasura webhook verification + (in dev) "managed metadata" behavior.
- Feature modules imported:
  - `UploadModule` (controllers)
  - `TemporalModule` (providers only)
  - `UserModule` (controller + service)
  - `TestModule` (controller + service + mongoose models)
  - `BookingModule` / `BookingSeriesModule` (primarily Hasura event handling services)
  - `TenantModule` / `DocumentModule` (Hasura event handling services)

#### Controllers vs "event-only" modules

This codebase uses two common Nest patterns:

- **HTTP-facing modules** (have controllers): e.g. `UploadModule`, `UserModule`, `TestModule`
- **Event-only modules** (no controllers; services are invoked by Hasura triggers): e.g. `TenantModule`, `DocumentModule`

That's why some modules are "providers only" even though they implement real business logic.

#### Dependency injection patterns

- **Class providers**: typical `@Injectable()` services (e.g. `UserService`, `MailService`, `StorageService`)
- **Factory providers**: used for clients that need env secrets and caching:
  - Dropbox client provider `StorageProvider` in `bw-api/api/src/services/storage/storage.provider.ts`
  - Temporal client provider `TemporalProvider` in `bw-api/api/src/temporal/temporal.provider.ts`

#### Auth enforcement patterns

Two layers are used:

- **Middleware applied globally**: `AuthMiddleware` (Supertokens) is applied to all routes (`AuthModule.configure(...)`).
- **Per-route session enforcement**: `AuthGuard` (Supertokens `verifySession`) is applied on specific controllers like `UploadController`.

### Hasura event-handling lifecycle (how Nest gets invoked)

This repo uses `@golevelup/nestjs-hasura` (`^3.0.11`) for two related concerns:

- **Runtime webhook endpoint + verification** (Nest receives events)
- **Dev-time metadata generation/merging** (Nest can write Hasura metadata files based on decorated handlers)

Primary reference documentation (external):

- `@golevelup/nestjs-hasura` npm docs: `https://www.npmjs.com/package/@golevelup/nestjs-hasura`

#### 1) Runtime: where Hasura sends events

The package registers a Nest controller internally (not in this repo's `src/**.controller.ts` files).

- Default controller prefix: `hasura`
- Default events endpoint: `POST /hasura/events`

In this repo, `bw-api/docker/.env` sets:

- `API_HASURA_EVENT_ENDPOINT=http://api:3000/hasura/events`

So the default endpoint matches the configured webhook URL.

#### 2) Runtime: how requests are authenticated

`HasuraModule.forRoot(...)` in `bw-api/api/src/app.module.ts` configures:

- `webhookConfig.secretHeader`: header name to check (from env `API_HASURA_SECRET_NAME`)
- `webhookConfig.secretFactory`: expected value (from env `API_HASURA_SECRET`)

On the Hasura side, metadata YAML currently sends header `api-auth: <API_HASURA_SECRET>` (example: `bw-api/data/hasura/metadata/databases/default/tables/public_users.yaml`).

**Important:** Ensure `API_HASURA_SECRET_NAME=api-auth` so the Nest verifier is looking at the same header Hasura is sending.

#### 3) Dev-time: auto-generating/merging Hasura metadata from decorators

When `NODE_ENV === 'development'`, this repo enables `managedMetaDataConfig` in `bw-api/api/src/app.module.ts`:

- `metadataVersion: 'v3'`
- `dirPath: '/opt/hasura/metadata'` (this is the Hasura metadata directory mounted into the `api` container via compose)
- `secretHeaderEnvName: 'API_HASURA_SECRET'`
- `nestEndpointEnvName: 'API_HASURA_EVENT_ENDPOINT'`
- `defaultEventRetryConfig: { intervalInSeconds, numRetries, timeoutInSeconds, toleranceSeconds }`

Per the package docs/types, `managedMetaDataConfig` is intended for **development** and can **write/merge Hasura metadata files** based on decorated handlers such as:

- `@TrackedHasuraEventHandler({ triggerName, tableName, definition, ... })`
- (also supported by the package, though not used in this repo today) `@TrackedHasuraScheduledEventHandler(...)` for cron triggers

**Important operational detail:** generating/merging metadata files is not the same as applying them to Hasura. In this repo, applying metadata is typically done via the `hasura-console` container (`bw-api/docker/hasura-console/run.sh`) using `hasura metadata apply`.

##### What files it writes/merges in *this* repo (Hasura metadata v3)

This repo's Hasura metadata directory is **metadata v3** and lives at:

- `bw-api/data/hasura/metadata/` (contains `version.yaml`, `cron_triggers.yaml`, and `databases/`)

Within that directory:

- **Metadata version marker**: `bw-api/data/hasura/metadata/version.yaml` (`version: 3`)
- **Database sources**: `bw-api/data/hasura/metadata/databases/databases.yaml`
  - Includes the tables and functions entrypoints:
    - `tables: "!include default/tables/tables.yaml"`
    - `functions: "!include default/functions/functions.yaml"`
- **Tables entrypoint**: `bw-api/data/hasura/metadata/databases/default/tables/tables.yaml`
  - This is an include-list of per-table YAML files like `public_users.yaml`, `public_bookings.yaml`, etc.
- **Scheduled triggers**: `bw-api/data/hasura/metadata/cron_triggers.yaml` (currently empty list `[]`)

Per the `@golevelup/nestjs-hasura` docs, when `managedMetaDataConfig` is enabled it will generate/merge Hasura metadata for:

- **Table event triggers**: into the "tables metadata" (for v3, that effectively means the files referenced by `databases/default/tables/tables.yaml`, e.g. `public_users.yaml`, `public_bookings.yaml`, etc.).
- **Cron triggers** (if you use `@TrackedHasuraScheduledEventHandler`): into `cron_triggers.yaml`.

Practical implications for this repo:

- If you add/change a `@TrackedHasuraEventHandler(...)` decorator (trigger name, table name, event type/columns, retry config), you should expect **YAML diffs under `bw-api/data/hasura/metadata/databases/default/tables/`** when the app boots in development with managed metadata enabled.
- This can **overlap** with hand-edited metadata: the generated/merged trigger config must remain consistent with what's already committed in those table YAML files (including the header name/value conventions used by your Hasura instance).
- Because `dirPath` points into a **mounted volume** (`/opt/hasura/metadata` inside the `api` container), any generated metadata changes will persist to the host folder `bw-api/data/hasura/metadata/` and should be reviewed/committed intentionally.

#### 4) Application: which handlers exist

Handlers are registered via `@TrackedHasuraEventHandler(...)` decorators in services, for example:
   - `bw-api/api/src/user/user.service.ts` (`user-created`, `user-updated`, `user-deleted`)
   - `bw-api/api/src/tenant/tenant.service.ts`
   - `bw-api/api/src/document/document.service.ts`
   - `bw-api/api/src/booking/booking.service.ts`
   - `bw-api/api/src/series/series.service.ts`

**Operational implication:** if the Nest service is down or rejecting the webhook secret header, Hasura will retry and side effects won't happen.

### Temporal runtime model (client + worker)

This repo runs **both**:

- A **Temporal client** in the Nest DI container (`TemporalProvider`, consumed by `TemporalService`)
- A **Temporal worker process** that runs separately from the HTTP server:
  - `bw-api/api/src/temporal/temporal.worker.ts`
  - Started in Docker via PM2 (see `bw-api/api/pm2.json`)

### `bw-api/api/package.json` (Nest service) — versions and why they matter

The Nest service is `bw-api/api/` with package name `pcapi` version `0.0.1` (`bw-api/api/package.json`).

#### Runtime dependencies

| Package | Version | Why it exists here |
| --- | --- | --- |
| `@nestjs/common` | `^11.0.1` | Core Nest decorators/DI/HTTP building blocks |
| `@nestjs/core` | `^11.0.1` | Nest runtime container + app bootstrap |
| `@nestjs/platform-express` | `^11.0.1` | Express-based HTTP adapter (this app uses `NestExpressApplication`) |
| `@nestjs/config` | `^4.0.2` | Env config loading and `ConfigService` |
| `@nestjs/mongoose` | `^11.0.3` | Integrates Mongoose into Nest DI (used by `TestModule`) |
| `mongoose` | `^8.14.1` | MongoDB ODM |
| `rxjs` | `^7.8.1` | Reactive primitives used throughout Nest ecosystem |
| `reflect-metadata` | `^0.2.2` | Enables decorator metadata used by Nest |
| `@nestjs/axios` | `^4.0.0` | Nest wrapper around Axios (not observed in use yet; `axios` is used directly in storage service) |
| `axios` | `^1.9.0` | HTTP client (Dropbox OAuth refresh, thumbnail placeholder fetch) |
| `@golevelup/nestjs-hasura` | `^3.0.11` | Registers Hasura webhooks + `@TrackedHasuraEventHandler` support |
| `supertokens-node` | `^22.1.0` | Auth/session middleware + recipes (EmailPassword, Session, etc.) |
| `@sendgrid/mail` | `^8.1.6` | Email delivery for auth flows |
| `dropbox` | `^10.34.0` | Dropbox API client used as object store |
| `mime-types` | `^3.0.1` | Content type detection for streamed files |
| `ical-generator` | `^10.0.0` | Generates `.ics` calendar feed in `UserService` |
| `date-fns` | `^4.1.0` | Date manipulation used across services |
| `date-fns-tz` | `^3.2.0` | Time zone helpers (present; verify usage before relying on it) |
| `rrule` | `^2.8.1` | Recurrence rule expansion for booking series logic |
| `@temporalio/client` | `^1.11.8` | Temporal workflow client used by `TemporalService` |
| `@temporalio/worker` | `^1.11.8` | Temporal worker runtime (separate process) |
| `@temporalio/workflow` | `^1.11.8` | Workflow SDK used inside `src/temporal/workflows/*` |
| `@bull-board/api` | `^6.9.5` | Bull/BullMQ UI backend (no Bull queue usage found in code yet) |
| `@bull-board/express` | `^6.9.5` | Express adapter for bull-board |
| `@bull-board/ui` | `6.9.5` | bull-board UI assets |

**Note:** bull-board packages are present but a Bull queue integration was not found in this repo's Nest modules/controllers. Treat as *unused until proven otherwise*.

#### Development dependencies

| Package | Version | Why it exists here |
| --- | --- | --- |
| `@nestjs/cli` | `^11.0.0` | `nest` CLI used by scripts (`nest start`, `nest build`) |
| `@nestjs/testing` | `^11.0.1` | Testing utilities for Nest |
| `typescript` | `^5.7.3` | TypeScript compiler |
| `ts-node` | `^10.9.2` | Runs TypeScript directly (Temporal worker script uses it) |
| `ts-jest` / `jest` / `supertest` | `^29.2.5` / `^29.7.0` / `^7.0.0` | Unit/e2e testing stack |
| `eslint` + `typescript-eslint` + `prettier` | `^9.18.0` / `^8.20.0` / `^3.4.2` | Lint/format |
| `@graphql-codegen/*` + `graphql` | `^5.0.6` / `^16.11.0` | Generates typed Hasura client (`bw-api/api/src/hasura/_types.ts`) |
| `@swc/*` | `^0.6.0` / `^1.10.7` | Fast TS/JS tooling (present; confirm actual integration before depending on it) |
| `@types/*` | (various) | Type definitions for Node/Express/Jest/etc. |

#### Scripts that matter operationally

From `bw-api/api/package.json`:

- `start`, `start:dev`, `start:prod`: standard Nest lifecycle
- `worker:start`: runs the Temporal worker (`ts-node src/temporal/temporal.worker.ts`)
- `generate`: GraphQL codegen (note: uses Windows-style `set ...` env assignment)

**Note:** `generate` uses `set DEBUG=1 && ...` which is Windows shell syntax; if you run it on Linux/macOS you'll need to adapt (not documented in repo today).

### Root `bw-api/package.json` (repo tooling) — versions and why they matter

`bw-api/package.json` is a small tool package for release/versioning:

| Package | Version | Purpose |
| --- | --- | --- |
| `release-it` | `^18.1.2` | Automates version bumps and GitHub releases |
| `@release-it/bumper` | `^7.0.2` | Updates version strings in files (configured to update `README.md`, `package.json`, and `api/package.json`) |

This matters because it influences how backend versions are updated/released.
