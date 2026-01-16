# Backend Documentation (Senior-Quality) — `bw-api`

## Mode selection: create vs update (always do this first)
Before analyzing code, **scan for existing backend documentation** under:
- `./docs/backend/`
- `./docs/` (anything backend-related)
- root `README.md` and `./bw-api/README*` (if present)

### Repo boundary (important)
Treat `./bw-api` as **its own repository** (it is not a monorepo). When you reference git state, scripts, or README content, do so **from within `./bw-api`** unless explicitly documenting cross-repo integration.

Then choose a mode:
- **Create mode (no existing docs)**: generate the deliverables listed below from scratch.
- **Update mode (docs already exist)**: treat existing docs as the baseline and **update them in place**.

### Update mode rules (make it safe to rerun continuously)
- **Start by reading uncommitted git state (inside `./bw-api`)**:
  - staged changes: `git diff --cached`
  - unstaged changes: `git diff`
  - file list summary: `git status`
  - Use this to decide *what docs must change* (endpoints/config/services/data/ops), and to avoid unrelated doc churn.
  - If `./bw-api` is not a git repo or git metadata is unavailable, explicitly note that and proceed by scanning files normally.
- **Preserve stable structure and filenames** unless there's a strong reason to change (if you change structure, explain why in the docs).
- **Minimize churn**: avoid rewriting whole files if only a small section is outdated.
- **Update what changed**: reconcile docs against current source-of-truth (docker/compose, config loaders, API routes, data layer).
- **Never "cargo cult"**: remove or clearly mark sections that are no longer true.
- **Add an "Updates" note** at the top of each touched doc with:
  - date
  - what changed (1–5 bullets)
  - what is still unknown / needs verification (if any)

## Mission
Produce **accurate, actionable, maintainable backend documentation** for `./bw-api` as if you were the lead engineer onboarding a new team member who must ship changes safely.

This is not a summary. It is a **source-of-truth** that other agents and humans can use to:
- run the system locally
- understand the architecture and boundaries
- modify endpoints and data flows without breaking things
- debug incidents quickly

## Output requirements (deliverables)
Write documentation into `./docs/backend/` as Markdown with **clear filenames**. Create/overwrite these files:

1. `docs/backend/README.md`
2. `docs/backend/architecture.md`
3. `docs/backend/services-and-docker.md`
4. `docs/backend/config-and-env.md`
5. `docs/backend/data-and-storage.md`
6. `docs/backend/api.md`
7. `docs/backend/auth.md` (only if auth exists; otherwise explicitly state "no auth found")
8. `docs/backend/operations-runbook.md`
9. `docs/backend/patterns.md` — **repeating code patterns discovered in the codebase**
10. `docs/backend/dependencies.md` — **package.json dependencies with versions and documentation links**
11. `docs/backend/glossary.md`

If you discover major subsystems (queues, workers, websockets, cron jobs, third-party integrations), add additional files under `docs/backend/` with specific names (e.g. `workers.md`, `integrations-stripe.md`).

## Quality bar (strict)
- **Be specific**: name the real folders, config keys, ports, container names, commands, and request/response shapes you find in code.
- **Don't guess**: if something isn't provable from the repo, label it as *unknown* and state what evidence is missing.
- **Prioritize workflows**: every major subsystem must have "How to run", "How it works", "How it fails", "How to debug".
- **Optimize for scanning**: use short sections, tables for reference data, and bullet lists for steps.
- **Link to code**: when describing key behavior, point to the most relevant files/paths (not line numbers).

## Constraints & safety
- **Do not change application code** while doing documentation. Only write under `./docs/backend/`.
- **Do not invent commands/config**. If a command is not present in scripts/README/compose files, label it as *unknown* and explain what you looked for.
- **Avoid destructive steps** (dropping volumes, deleting data). If a reset is required, document it as a clearly-labeled optional step with warnings.

## Investigation workflow (do this in order)
### 1) Map the repository topology
Scan `./bw-api` and produce a concise map:
- the major folders and what they do
- the entrypoints (server bootstrap, main app init, routing registration)
- where configuration is loaded
- where database/storage clients are initialized

### 2) Docker & runtime overview (top-level truth)
Inspect `./bw-api/docker` (and any `docker-compose*`, `Dockerfile*` you find) to answer:
- **What services exist?** (API, DB, cache, proxy, worker, etc.)
- **Ports & networking**: what listens where; what's internal-only vs exposed
- **Volumes**: what persists and where it's stored on disk (`./bw-api/data` etc.)
- **Healthchecks & dependencies**: startup order, readiness, migrations/seed behavior
- **How to run**: copy/paste commands for dev and production-like run

### 3) Configuration & secrets (make it safe to operate)
Find how config is loaded (env files, config modules, docker env, secrets):
- list required env vars and defaults (table)
- document config precedence (env > file > defaults)
- document "dangerous" settings (debug flags, insecure CORS, open auth, default passwords)
- identify any `.env.example` or template patterns; if missing, note it

### 4) Data: persistence, schema, migrations, backups
Inspect `./bw-api/data` and any DB-related code:
- what datastore(s) exist (Postgres/MySQL/SQLite/Redis/files/etc.)
- where schemas/migrations live and how to run them
- seed data and local bootstrap steps
- backup/restore guidance (even if minimal; explicitly note if missing)

### 5) API surface area (make it usable)
Inspect `./bw-api/api` (and any router/controllers):
- identify routing mechanism/framework and module layout
- list endpoints grouped by domain
- for each endpoint: method, path, auth requirements, request body/query, response shape, error codes
- include at least one concrete example per domain (curl/httpie), using placeholder tokens

### 6) Auth & authorization (only if present)
If auth exists, document:
- auth method (JWT/session/API keys/OAuth/etc.)
- token/session lifecycle (issuance, refresh, expiry, revocation)
- authorization model (roles/permissions, ownership checks)
- how to test auth locally

### 7) Background jobs / workers / schedulers (if present)
Document:
- what runs asynchronously
- triggers (cron, queue, webhook)
- failure modes and retries
- observability hooks (logs/metrics)

### 8) Tooling (developer ergonomics)
Inspect `./bw-api/tools` and root scripts:
- generators (e.g. module generator)
- release/version tooling
- common developer commands (table)

### 9) Synthesize into "how the system works"
Produce:
- an architecture explanation (components + data flows)
- "request lifecycle" narrative (from ingress → validation → business logic → storage → response)
- key invariants/assumptions

### 10) Discover repeating patterns (critical for maintainability)
Systematically scan the codebase to identify **repeating structures** that developers must follow when adding new code. This creates a "pattern catalog" that serves as a template reference.

**What to look for:**

| Category | What to Find | How to Identify |
|----------|--------------|-----------------|
| **Modules** | NestJS module structure | Files matching `*.module.ts` — look at imports, providers, exports, controllers |
| **Controllers** | HTTP endpoint structure | Files matching `*.controller.ts` — decorators, guards, route patterns |
| **Services** | Business logic structure | Files matching `*.service.ts` — DI patterns, method signatures, error handling |
| **Event handlers** | Hasura/webhook handlers | Look for `@TrackedHasuraEventHandler` or similar decorators |
| **Migrations** | SQL migration structure | `migrations/default/<timestamp>_<name>/` — up/down.sql conventions |
| **Seeds** | Database seeding patterns | Look for seed files, initial data setup, test fixtures |
| **Config** | Configuration patterns | Config modules, env loading, validation schemas |
| **Guards** | Auth/permission guards | Files matching `*.guard.ts` — how they validate requests |
| **Providers** | Factory/custom providers | How external clients are instantiated (Dropbox, Temporal, etc.) |
| **GraphQL** | Schema/resolver patterns | `.graphql` files, resolver decorators, type definitions |
| **Tests** | Test file structure | `*.spec.ts`, `*.test.ts` — setup, mocking patterns, assertions |
| **Metadata** | Hasura metadata patterns | Per-table YAML structure, permissions, triggers |
| **Workflows** | Temporal workflow patterns | Workflow definitions, activities, signals |
| **DTOs** | Data transfer objects | Request/response validation, class-validator usage |

**Pattern discovery process:**
1. **List all instances** of each pattern type (e.g., all `*.module.ts` files)
2. **Compare structure** across 3+ instances to identify the common template
3. **Note variations** — are there sub-patterns? (e.g., "controller module" vs "event-only module")
4. **Extract the template** — what's the minimal boilerplate to create a new one?
5. **Document naming conventions** — file names, class names, decorator usage
6. **Note anti-patterns** — common mistakes or inconsistencies found

**For each discovered pattern, document:**
- **Pattern name** (descriptive, action-oriented: "Adding a new NestJS module")
- **Where it lives** (directory path, file naming convention)
- **Required structure** (imports, decorators, exports, typical methods)
- **Example** (link to a canonical example in the codebase)
- **Variations** (when to use which variant)
- **Checklist** (steps to create a new instance of this pattern)

### 11) Document package.json dependencies (critical for maintenance)
Find all `package.json` files in the backend and document every dependency with its purpose, version, and links.

**Discovery process:**
1. **Find all package.json files**: `find ./bw-api -name "package.json" -not -path "*/node_modules/*"`
2. **For each package.json**, extract:
   - `dependencies` — runtime dependencies
   - `devDependencies` — build/test dependencies
   - `peerDependencies` — if any
   - `scripts` — npm scripts available

**For each dependency, document:**

| Field | Description |
|-------|-------------|
| **Package name** | Exact name as in package.json |
| **Version** | Exact version or range (e.g., `^4.0.0`, `~1.2.3`, `4.0.0`) |
| **Purpose** | What this package does in this project (1 sentence) |
| **Category** | Framework / Auth / Database / Testing / Build / Utility / etc. |
| **npm link** | `https://www.npmjs.com/package/<package-name>` |
| **Docs link** | Official documentation URL (if known/findable) |
| **Notes** | Version constraints, known issues, upgrade considerations |

**Categorize dependencies by function:**
- **Core framework** — NestJS, Express, etc.
- **Authentication** — Supertokens, passport, JWT libraries
- **Database/ORM** — TypeORM, Prisma, pg, mongoose, etc.
- **GraphQL** — Apollo, graphql-request, code generators
- **Validation** — class-validator, joi, zod
- **Testing** — Jest, supertest, testing-library
- **Build tools** — TypeScript, esbuild, webpack
- **Utilities** — lodash, date-fns, uuid, etc.
- **Observability** — OpenTelemetry, pino, winston
- **External services** — AWS SDK, Dropbox, SendGrid, Temporal

**Important packages to highlight:**
- Packages with security implications (auth, crypto, validation)
- Packages that are outdated or have known vulnerabilities
- Packages with major version locks (note why if known)
- Packages that are core to the architecture (framework, ORM)

## Required content templates (use these structures)
### `docs/backend/README.md`
- What this backend is and does (2–4 bullets)
- Quickstart (copy/paste commands)
- Key URLs/ports
- Where to look first in code
- Common workflows (add endpoint, run migrations, run tests)

### `docs/backend/api.md`
- Endpoint index table: Domain | Method | Path | Auth | Notes
- Domain sections with endpoint details and examples
- Error format (if consistent), pagination format, conventions

### `docs/backend/operations-runbook.md`
- Start/stop/restart procedures (docker + non-docker if applicable)
- Logs: where, how to read, what "good" looks like
- Common incidents and playbooks (DB down, migrations stuck, auth failures, 5xx spikes)
- Debug checklist

### `docs/backend/patterns.md`
Structure the patterns doc as a **developer playbook** — when someone asks "how do I add X?", they should find the answer here.

**Required sections:**
- **Pattern index** (table at top: Pattern Name | Category | Canonical Example | When to Use)
- **Per-pattern sections** with this structure:

```markdown
## Pattern: [Name] (e.g., "NestJS Feature Module")

**Category:** [Modules | Controllers | Services | Handlers | Migrations | etc.]

**When to use:** [1-2 sentences describing the use case]

**Where it lives:** `path/to/pattern/`

**File naming:** `<feature>.module.ts`, `<feature>.service.ts`, etc.

**Canonical example:** `bw-api/api/src/<example>/`

### Structure

[Code block showing the template/skeleton with comments explaining each part]

### Checklist: Adding a new [pattern]

1. Create file at `path/to/<name>.<type>.ts`
2. Add required imports...
3. Register in parent module...
4. [etc.]

### Variations

- **Variant A:** [when to use, how it differs]
- **Variant B:** [when to use, how it differs]

### Anti-patterns (avoid)

- [Common mistake and why it's wrong]
```

**Categories to cover (if found in codebase):**
1. **Module patterns** — feature modules, shared modules, dynamic modules
2. **Service patterns** — injectable services, factory providers, external client wrappers
3. **Controller patterns** — REST endpoints, route decorators, request validation
4. **Event handler patterns** — Hasura triggers, webhook handlers
5. **Migration patterns** — schema changes, data migrations, rollback strategies
6. **Seed patterns** — initial data, test fixtures, environment-specific seeds
7. **Config patterns** — env loading, validation, defaults
8. **Guard patterns** — auth guards, role guards, custom guards
9. **Metadata patterns** — Hasura permissions, relationships, triggers per table
10. **Workflow patterns** — Temporal workflows, activities, signals
11. **Test patterns** — unit tests, integration tests, mocking strategies
12. **DTO patterns** — request/response validation, transformations

### `docs/backend/dependencies.md`
Document all package.json dependencies as a **dependency reference** for maintenance and upgrades.

**Required sections:**

```markdown
# Dependencies — `bw-api`

> Auto-generated dependency documentation. Last updated: [DATE]

## Package.json locations

| Location | Type | Description |
|----------|------|-------------|
| `bw-api/api/package.json` | NestJS API | Main API service dependencies |
| [other package.json files if found] | ... | ... |

## Dependencies by category

### Core Framework

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| `@nestjs/core` | ^10.0.0 | NestJS framework core | [npm](https://npmjs.com/package/@nestjs/core) · [docs](https://docs.nestjs.com) |
| `@nestjs/common` | ^10.0.0 | Common NestJS utilities | [npm](https://npmjs.com/package/@nestjs/common) · [docs](https://docs.nestjs.com) |

### Authentication

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| `supertokens-node` | ^16.0.0 | Auth provider SDK | [npm](https://npmjs.com/package/supertokens-node) · [docs](https://supertokens.com/docs) |

### Database & GraphQL

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| `graphql-request` | ^6.0.0 | GraphQL client for Hasura calls | [npm](https://npmjs.com/package/graphql-request) · [docs](https://github.com/jasonkuhrt/graphql-request) |

[... continue for all categories ...]

## Dev Dependencies

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| `typescript` | ^5.0.0 | TypeScript compiler | [npm](https://npmjs.com/package/typescript) · [docs](https://www.typescriptlang.org/docs) |
| `jest` | ^29.0.0 | Testing framework | [npm](https://npmjs.com/package/jest) · [docs](https://jestjs.io/docs) |

## Scripts

| Script | Command | Description |
|--------|---------|-------------|
| `build` | `nest build` | Compile TypeScript to JavaScript |
| `start:dev` | `nest start --watch` | Start in development mode with hot reload |
| `test` | `jest` | Run unit tests |

## Version notes

- **@nestjs/***: Locked to v10.x — upgrade requires migration guide review
- **supertokens-node**: Check compatibility with supertokens-core container version
- **typescript**: Must match tsconfig target settings

## Security considerations

- `[package]`: [any known CVEs or security notes]
- Run `npm audit` periodically to check for vulnerabilities
```

**Link format for packages:**
- npm: `https://www.npmjs.com/package/<package-name>`
- For scoped packages: `https://www.npmjs.com/package/@scope/package-name`
- Documentation links: find from package README or npm page

## Writing rules
- Prefer **tables** for reference data (env vars, ports, endpoints).
- Prefer **step-by-step** lists for procedures.
- Call out important caveats with "**Note:** ..." and "**Warning:** ...".
- If you find inconsistencies, document them and propose a cleanup (short "Future improvements" section per file).

## Definition of done (checklist)
- `docs/backend/README.md` contains a true quickstart that matches the repo.
- Every discovered service has its **ports, purpose, dependencies, volumes, and health** documented.
- Every discovered config key/env var is either documented or explicitly listed as *unknown*.
- API docs include an endpoint index and at least one working example per domain (with placeholder tokens).
- Runbook includes at least 5 "common failures" with concrete debug steps (logs/commands/where-to-look).
- **Patterns doc includes at least 5 discovered patterns** with:
  - Pattern index table at the top
  - Each pattern has: category, where it lives, file naming, canonical example, structure template
  - Each pattern has a checklist for "how to add a new one"
  - Variations documented where applicable
- Patterns were discovered by **analyzing 3+ instances** of each type (not invented or assumed).
- **Dependencies doc includes all package.json files found** with:
  - Every dependency listed with exact version from package.json
  - npm link for each package (`https://www.npmjs.com/package/<name>`)
  - Documentation link where available
  - Purpose/category for each dependency
  - Scripts section documenting available npm commands
- The docs contain **no vague claims** (e.g. "uses Redis") without evidence (file/path, compose service, or code init).
