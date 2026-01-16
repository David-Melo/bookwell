### API — `bw-api`

**Updates (2026-01-16)**

- Added a pointer to `docs/backend/nestjs-api.md` for NestJS patterns/dependencies (versions).
- Clarified Hasura event webhook default endpoint (`/hasura/events` via `@golevelup/nestjs-hasura`).
- Linked to `docs/backend/patterns.md` for implementation playbooks.

This backend exposes **two** main HTTP surfaces:

1. **Hasura GraphQL API** (primary): served by `hasura` at `/v1/graphql`.
2. **NestJS HTTP API** (auxiliary): served by `api` (Nest) and fronted by Caddy.

### Endpoint index

| Domain | Method | Path | Auth | Notes |
| --- | --- | --- | --- | --- |
| **Hasura GraphQL** | POST | `/v1/graphql` | JWT (Hasura-configured) | On `hasura` service (`bw-api/docker/docker-compose.yml`) |
| **Nest root** | GET | `/` | None | Returns `"Hello World!"` (`app.controller.ts`) |
| **Uploads** | POST | `/upload/process` | **Required** (Supertokens session) | multipart upload; returns `{ url }` |
| **Uploads** | POST | `/upload/revert` | **Required** | deletes object by url |
| **Uploads** | GET | `/upload/thumbnail?url=...` | **Required** | streams thumbnail (or placeholder PNG) |
| **Uploads** | POST | `/upload/load` | **Required** | streams file inline from Dropbox |
| **Uploads** | GET | `/upload/load?url=...` | **Required** | streams file inline from Dropbox |
| **Uploads** | GET | `/upload/download?file=...` | **Required** | streams file as attachment |
| **User** | GET | `/user/calendar/:userId` | None | returns iCalendar feed for user bookings |
| **Test** | POST | `/test` | None | creates Mongo `Test` document |
| **Test** | GET | `/test` | None | lists Mongo `Test` documents |
| **Test** | POST | `/test/find` | None | Mongo filter query |
| **Test** | PATCH | `/test/:id` | None | updates Mongo document |
| **Test** | GET | `/test/run/:id` | None | starts a Temporal workflow |
| **Auth (Supertokens)** | *varies* | `/auth/*` | Session cookies | Provided by Supertokens middleware (not implemented as Nest controllers) |
| **Hasura events** | POST | `/hasura/events` (default) | Secret header | Implemented by `@golevelup/nestjs-hasura`; `API_HASURA_EVENT_ENDPOINT` is set to this path in `bw-api/docker/.env` |

### NestJS API details

Base facts:

- App bootstrap: `bw-api/api/src/main.ts`
- No global prefix is configured → paths are rooted at `/`.
- CORS allows only `APP_HOST` and includes Supertokens CORS headers.
- For NestJS structure, dependency graph, and package versions: `docs/backend/nestjs-api.md`.
- For recurring implementation playbooks: `docs/backend/patterns.md`.

#### `GET /`

- **Handler**: `bw-api/api/src/app.controller.ts`
- **Response**: plain string `"Hello World!"`

Example:

```bash
curl -sS http://localhost:9000/
```

#### Uploads (`/upload/*`)

All upload endpoints require a valid Supertokens session (`@UseGuards(new AuthGuard())` in `bw-api/api/src/upload/upload.controller.ts`).

**POST `/upload/process`**

- **Request**: `multipart/form-data`
  - file field: `file`
  - body: JSON-ish fields parsed by Nest/Multer; metadata type is `UploadMetaData` with:
    - `asset_path` (string)
- **Response**: `{ "url": "<dropbox-path>" }`

Example (placeholder values):

```bash
curl -sS -X POST "http://localhost:9000/upload/process" \
  -H "Cookie: sAccessToken=<...>; sRefreshToken=<...>" \
  -F "file=@./local-file.png" \
  -F "asset_path=tenants/<tenant-id>/assets"
```

**POST `/upload/revert`**

- **Body**: `{ "url": "<dropbox-path>" }`

**GET `/upload/thumbnail?url=...`**

- Streams thumbnail; sets `Cache-Control: public, max-age=3600`.

**GET/POST `/upload/load`**

- Streams the file inline; sets `Content-Disposition: inline filename=<name>` and exposes that header via CORS.

**GET `/upload/download?file=...`**

- Streams the file as an attachment; `Content-Disposition: attachment filename=<name>`.

#### User calendar (`GET /user/calendar/:userId`)

- **Handler**: `bw-api/api/src/user/user.controller.ts`
- **Behavior**: queries Hasura for user + bookings and returns an iCalendar (`text/calendar`) feed.

Example:

```bash
curl -sS "http://localhost:9000/user/calendar/<userId>" -o calendar.ics
```

#### Test endpoints (`/test/*`)

These endpoints are useful for verifying Mongo + Temporal wiring.

Handlers:

- Controller: `bw-api/api/src/test/test.controller.ts`
- Mongo schema: `bw-api/api/src/test/test.schema.ts`
- Service: `bw-api/api/src/test/test.service.ts` (calls `TemporalService.start(...)`)

Example flow:

```bash
curl -sS -X POST "http://localhost:9000/test" \
  -H "Content-Type: application/json" \
  -d '{"name":"alice","age":30}'

curl -sS "http://localhost:9000/test/run/alice"
```

### Hasura GraphQL surface (primary)

Hasura runs at `hasura:8080` in the docker network.

- **Endpoint**: `POST http://localhost:${HASURA_PUBLIC_PORT}/v1/graphql` (when override compose is used)
- **Admin header**: `x-hasura-admin-secret: <HASURA_GRAPHQL_ADMIN_SECRET>`

Example (admin):

```bash
curl -sS "http://localhost:8080/v1/graphql" \
  -H "Content-Type: application/json" \
  -H "x-hasura-admin-secret: <HASURA_GRAPHQL_ADMIN_SECRET>" \
  -d '{"query":"query { __typename }"}'
```

### Error formats and conventions

- **Nest**: no single consistent error envelope was found; errors come from Nest exceptions and Supertokens middleware.
- **Hasura**: standard Hasura GraphQL error format (see Hasura docs); permissions are configured via metadata YAML under `bw-api/data/hasura/metadata/`.
