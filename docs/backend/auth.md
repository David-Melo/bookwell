### Auth & authorization — `bw-api`

Auth exists and is implemented via **Supertokens** plus Hasura JWT claims.

### Components

- **Supertokens Core**: `supertokens` container (Postgres-backed via `pg-auth`)
  - Compose: `bw-api/docker/docker-compose.yml` (`pg-auth`, `supertokens`)
- **Nest integration**:
  - Middleware: `bw-api/api/src/auth/auth.middleware.ts` (applied to `*` routes)
  - Global exception filter: `bw-api/api/src/auth/auth.filter.ts` (registered in `main.ts`)
  - Session guard: `bw-api/api/src/auth/auth.guard.ts` (used by upload endpoints)
  - Session decorator: `bw-api/api/src/auth/auth.decorator.ts` (reads `request.session`)
  - Supertokens init + recipe overrides: `bw-api/api/src/auth/auth.service.ts`

### Base paths

Supertokens is configured with:

- `apiBasePath: "/auth"`
- `websiteBasePath: "/auth"`

Configured in `bw-api/api/src/app.module.ts` (`AuthModule.forRoot({ appInfo: ... })`).

**Note:** The repo does not define explicit Nest controllers for `/auth/*`; these routes are provided by Supertokens middleware.

### Session model (how endpoints enforce auth)

Protected endpoints use:

- `@UseGuards(new AuthGuard())` → `verifySession(...)` from Supertokens (`auth.guard.ts`)

Currently, the upload routes in `bw-api/api/src/upload/upload.controller.ts` are protected this way.

### Email/password + verification

Supertokens recipes initialized in `bw-api/api/src/auth/auth.service.ts` include:

- **EmailPassword** (sign up / sign in)
- **EmailVerification** with `mode: "REQUIRED"`
- **Session** (cookie-based auth; `exposeAccessTokenToFrontendInCookieBasedAuth: true`)
- **Dashboard** with a hardcoded admin email list (see `auth.service.ts`)

### Hasura JWT claims

The system injects Hasura claims into session access tokens in two places:

1. **During signup override** (`signUpPOST` override):
   - Creates a Hasura `user` row via admin GraphQL.
   - Creates a new session with payload containing `https://hasura.io/jwt/claims`:
     - `x-hasura-user-id`
     - `x-hasura-default-role` (hardcoded to `superadmin` here)
     - `x-hasura-user-type` (`operations`)
     - `x-hasura-allowed-roles` (`["superadmin"]`)

2. **For general session creation** (`Session.init` override `createNewSession`):
   - Reads user from Hasura by `input.userId`
   - Sets claims including:
     - `x-hasura-user-id`
     - `x-hasura-tenant-id`
     - `x-hasura-user-type`
     - `x-hasura-default-role` (from Hasura user record)
     - `x-hasura-allowed-roles` (single-item array)

Evidence: `bw-api/api/src/auth/auth.service.ts`.

### Provisioning flow: Hasura user → Supertokens user

When a Hasura `users` row is inserted, an event trigger calls the Nest webhook, and the Nest `UserService` provisions an auth user:

- Trigger config: `bw-api/data/hasura/metadata/databases/default/tables/public_users.yaml` (`user-created`)
- Handler: `bw-api/api/src/user/user.service.ts` (`userCreatedEvent`)
- Provisioning method: `createUserAuth(...)`
  - Skips users with `type === Talent`
  - Creates Supertokens EmailPassword user with password `AUTH_FAKE_PASS`
  - Updates Hasura user id to the Supertokens user id
  - Generates a reset-password link and sends it via EmailPassword email delivery override

This flow uses SendGrid templates for "invitation" vs normal password reset. Evidence:

- `bw-api/api/src/auth/auth.service.ts` (emailDelivery override)
- `bw-api/api/src/services/mail.service.ts`

### Authorization model

**At Hasura layer:** roles and permissions are defined in metadata YAML under `bw-api/data/hasura/metadata/databases/default/tables/`.

Observed examples:

- `public_users.yaml` grants insert/select/update permissions to role `superadmin`.
- Insert/update permission sets `created_by` / `updated_by` from `x-hasura-user-id`.

**At Nest layer:** there is no role/permission guard system beyond "session required" on specific endpoints.

### Known risks / footguns

- **Hardcoded Supertokens dashboard admin(s)** in `auth.service.ts`.
- **`AUTH_FAKE_PASS`** is used to provision accounts; treat it as sensitive and environment-specific.
- **Hasura admin secret is used inside Nest** for privileged GraphQL calls; compromise of the Nest app compromises the database.

### Unknown / needs verification

- The Hasura env template sets `HASURA_GRAPHQL_JWT_SECRET` with a `jwk_url` under `/auth/jwt/jwks.json`, but no explicit JWKS endpoint implementation was found in this repo. This may be provided by Supertokens middleware or external infra—verify at runtime.
