<!-- Last updated: 2026-01-16 -->
<!-- Run `.cursor/commands/update-agents.md` to regenerate -->

# CLAUDE.md — LLM Agent Guide

This file helps LLM agents navigate and work in this repository efficiently. It provides a high-level overview and an index to detailed documentation. **Read only what you need** — drill down into specific docs based on the task at hand.

## Test Build UI/Frontend App

* ts build for type check: `source ~/.nvm/nvm.sh && nvm use 22 && cd /workspace/app && npx tsc -b --noEmit 2>&1`
* test on browser: user mcp tool. navigate to `https://app.rockwellapp.com:5173/` test credentials: email=`rw-oa6@ideal.consulting` password=`SecretWord$1a`

## Repository Overview

**Rockwell** is a booking/scheduling platform with:

- **Backend** (`api/`) — Hasura GraphQL + Postgres, NestJS API (auth/uploads/events), Supertokens auth, Temporal workflows, Caddy reverse proxy, and Grafana/Loki centralized logging.
- **Frontend** (`app/`) — React 19 + TypeScript + Vite + Mantine UI + Overmind state + XState machines.

The system is multi-tenant with role-based access control. Primary data flows through Hasura GraphQL; the NestJS service handles auth, file uploads, and event-driven side effects. The frontend uses schema-driven code generation for state modules and CRUD operations.

## Repository Structure

```
rockwell/
├── api/                    # Backend
│   ├── api/                   # NestJS service (auth, uploads, event handlers, Temporal)
│   │   └── src/
│   ├── data/                  # Hasura schema + metadata + migrations
│   │   └── hasura/
│   │       ├── migrations/
│   │       └── metadata/
│   ├── docker/                # Docker Compose stack (Caddy/Hasura/API/Supertokens/Temporal/Grafana)
│   └── tools/                 # Backend generators/templates
├── app/                    # Frontend
│   ├── src/
│   │   ├── components/
│   │   ├── screens/
│   │   ├── state/
│   │   ├── machines/
│   │   ├── routes/
│   │   └── theme/
│   └── tools/                 # Frontend module generator/templates
└── docs/                      # Documentation
    ├── backend/               # Backend docs (11 files)
    └── frontend/              # Frontend docs (18 files)
```

---

## Documentation Index

All detailed documentation lives in `./docs/`. Use this index to find what you need.

### Backend Documentation (`docs/backend/`)

| Document | When to Read | Path |
|----------|--------------|------|
| **README** | Quickstart, ports/URLs, and where to look in code | `docs/backend/README.md` |
| **Architecture** | High-level components and request/data flows | `docs/backend/architecture.md` |
| **API** | What endpoints exist (Hasura + Nest) and how they behave | `docs/backend/api.md` |
| **Auth & authorization** | Supertokens sessions + Hasura JWT claims + provisioning flows | `docs/backend/auth.md` |
| **Config & environment** | Environment variable reference + how config is wired | `docs/backend/config-and-env.md` |
| **Data & storage** | Hasura migrations/metadata locations, Mongo usage, Dropbox storage | `docs/backend/data-and-storage.md` |
| **Services & Docker** | Source-of-truth for Docker Compose stack and Caddy routing | `docs/backend/services-and-docker.md` |
| **Operations runbook** | Start/stop/logs + common incidents (including Grafana/Loki) | `docs/backend/operations-runbook.md` |
| **Patterns** | Best-practice playbooks for Hasura + Nest + Temporal | `docs/backend/patterns.md` |
| **NestJS API deep dive** | Nest lifecycle, Hasura webhooks, dependency versions | `docs/backend/nestjs-api.md` |
| **Glossary** | Backend terms used in this repo | `docs/backend/glossary.md` |

### Frontend Documentation (`docs/frontend/`)

| Document | When to Read | Path |
|----------|--------------|------|
| **README** | Quickstart, repo map, common workflows | `docs/frontend/README.md` |
| **Code Generation** | **START HERE** — schema-driven workflow (`generate:module` → `generate:gql`) | `docs/frontend/codegen.md` |
| **Architecture** | Provider stack, data flow, routing/auth architecture | `docs/frontend/architecture.md` |
| **Routing** | React Router v7 route config + overlay/drawer pattern | `docs/frontend/routing.md` |
| **State Management** | Overmind module conventions and generated actions | `docs/frontend/state-management.md` |
| **GraphQL** | `.graphql` conventions + generated files + codegen config | `docs/frontend/graphql.md` |
| **Auth** | Supertokens client integration and auth-driven routing | `docs/frontend/auth.md` |
| **UI Hierarchy** | Role-based scoping + context inheritance naming scheme | `docs/frontend/ui-hierarchy.md` |
| **Components** | Component organization + Mantine UI conventions | `docs/frontend/components.md` |
| **Form Schemas** | Dynamic CRUD forms (FormDrawer/FieldRenderer) | `docs/frontend/form-schemas.md` |
| **View Schemas** | Code-generative read-only detail views (ViewSchema/View) | `docs/frontend/view-schemas.md` |
| **Patterns** | Developer playbook for modules/screens/actions/schemas/routes | `docs/frontend/patterns.md` |
| **Utilities** | Reference for `src/utils/*` helpers | `docs/frontend/utils.md` |
| **Config & Environment** | Vite env vars + local SSL cert requirements | `docs/frontend/config-and-env.md` |
| **Tooling** | Generator + codegen + devtools + linting | `docs/frontend/tooling.md` |
| **Dependencies** | Full dependency inventory and version notes | `docs/frontend/dependencies.md` |
| **State Machines** | XState patterns + booking status machine overview | `docs/frontend/state-machines.md` |
| **Glossary** | Terms, roles, types, statuses, file naming conventions | `docs/frontend/glossary.md` |

### Other Documentation

| Document | When to Read | Path |
|----------|--------------|------|
| **Backend README** | Release notes / backend repo overview (currently brief) | `api/README.md` |
| **Nest app README** | Nest starter README (not Rockwell-specific) | `api/api/README.md` |
| **Frontend README** | Vite template README (not Rockwell-specific) | `app/README.md` |
| **Booking status integration guide** | How to embed the booking status machine UI into screens | `app/INTEGRATION_GUIDE.md` |
| **Booking status implementation summary** | What was built for the booking status state machine | `app/IMPLEMENTATION_SUMMARY.md` |
| **Booking status machine README** | Deep dive on booking status machine behavior and API | `app/src/machines/README.md` |
| **Copilot instructions** | Editor assistance constraints for `api/` | `api/.github/copilot-instructions.md` |

---

## Quick Reference by Task

### "I need to understand the system"

1. Read `docs/backend/README.md` — backend quickstart and key URLs
2. Read `docs/frontend/README.md` — frontend quickstart
3. Read `docs/backend/architecture.md` — backend component diagram
4. Read `docs/frontend/architecture.md` — frontend architecture
5. Skim glossaries for terminology

### "I need to modify the database schema"

1. Read `docs/backend/patterns.md` → "Hasura migrations"
2. Read `docs/backend/data-and-storage.md` → schema locations
3. Look at existing migrations: `api/data/hasura/migrations/default/`

### "I need to add a Hasura event trigger"

1. Read `docs/backend/patterns.md` → "Hasura event triggers → Nest handlers"
2. Read `docs/backend/nestjs-api.md` → Hasura event-handling lifecycle
3. Look at examples: `api/api/src/user/user.service.ts`

### "I need to add a new backend API endpoint"

1. Read `docs/backend/api.md` — endpoint patterns
2. Read `docs/backend/nestjs-api.md` → controllers vs event-only modules
3. Look at examples: `api/api/src/upload/upload.controller.ts`

### "I need to work with authentication"

1. Read `docs/backend/auth.md` — backend auth flow
2. Read `docs/frontend/auth.md` — frontend auth integration
3. Look at: `api/api/src/auth/`

### "I need to understand environment config"

1. Read `docs/backend/config-and-env.md` — backend variables
2. Read `docs/frontend/config-and-env.md` — frontend variables
3. Look at templates: `api/docker/.env`, `app/example.env`

### "I need to run the stack locally"

1. Read `docs/backend/README.md` → Quickstart
2. Read `docs/frontend/README.md` → Quickstart
3. Read `docs/backend/operations-runbook.md` → Start/stop commands

### "I need to debug an issue"

1. Read `docs/backend/operations-runbook.md` — logs, common incidents
2. Check service status with Docker Compose commands

### "I need to work with Docker / add a service"

1. Read `docs/backend/services-and-docker.md` — full service inventory
2. Read `docs/backend/operations-runbook.md` — start/stop/restart commands
3. Look at compose files: `api/docker/docker-compose.yml` + `docker-compose.override.yml`
4. Environment template: `api/docker/.env`

### "I need to understand Caddy / reverse proxy routing"

1. Read `docs/backend/services-and-docker.md` → "Caddy routing"
2. Look at Caddyfiles: `api/docker/local/Caddyfile`, `api/docker/staging/Caddyfile`

### "I need to add a new frontend screen"

1. Read `docs/frontend/codegen.md` — use code generator
2. Read `docs/frontend/routing.md` — route configuration
3. Read `docs/frontend/ui-hierarchy.md` — naming conventions
4. Read `docs/frontend/patterns.md` → "List Screen", "Detail Screen"

### "I need to add a new state module"

1. Read `docs/frontend/codegen.md` — run `yarn generate:module`
2. Read `docs/frontend/state-management.md` — module structure
3. Read `docs/frontend/patterns.md` → "State Module"

### "I need to add a GraphQL operation"

1. Read `docs/frontend/graphql.md` — GraphQL patterns
2. Read `docs/frontend/codegen.md` — regenerate types
3. Add to `src/state/[module]/[module].graphql`, run `yarn generate:gql`

### "I need to work with forms"

1. Read `docs/frontend/form-schemas.md` — form schema system
2. Read `docs/frontend/patterns.md` → "Form Schema"
3. Look at examples: `src/components/superadmin/bookings/SuperAdminBookingSchemas.tsx`

### "I need to work with state machines"

1. Read `docs/frontend/state-machines.md` — XState patterns
2. Look at: `app/src/machines/` and `app/src/machines/README.md`

### "I need to add a new entity end-to-end"

**Backend:**
1. Create Hasura migration (`docs/backend/patterns.md`)
2. Add metadata permissions/triggers
3. Add Nest event handler if needed

**Frontend:**
1. Run `yarn generate:module` → select "Both" (`docs/frontend/codegen.md`)
2. Customize `.graphql` fragment
3. Run `yarn generate:gql`
4. Add routes to `SuperAdminRoutes.tsx`

---

## Key Technologies

### Backend

| Technology | Purpose | Key Location |
|------------|---------|--------------|
| **Hasura GraphQL Engine** (`hasura/graphql-engine:v2.47.0`) | Primary GraphQL API + permissions + triggers | `api/data/hasura/` |
| **NestJS 11** (`@nestjs/core ^11.0.1`) | Auth integration, uploads, Hasura event handlers, Temporal client/worker | `api/api/src/` |
| **Supertokens Core** (`supertokens-postgresql:10.1`) | Sessions and auth recipes (EmailPassword, Session, etc.) | `api/api/src/auth/` |
| **Temporal** (`temporalio/auto-setup:1.27.2`) | Workflow engine; worker is started via PM2 in `api` container | `api/api/src/temporal/` |
| **Caddy** (`caddy:2.9.1`) | Reverse proxy for `api.*` / `ops.*` / `logs.*` hostnames | `api/docker/*/Caddyfile` |
| **Postgres** (`postgres:17` + `postgres:16`) | Hasura DB + Temporal DB + Auth DB | `api/docker/docker-compose.yml` |
| **Grafana/Loki/Promtail** (`grafana/grafana:11.0.0`, `grafana/loki:3.0.0`) | Centralized logging | `api/docker/grafana/`, `api/docker/loki/`, `api/docker/promtail/` |
| **Dropbox SDK** (`dropbox ^10.34.0`) | Upload file storage backend | `api/api/src/services/storage/` |

### Frontend

| Technology | Purpose | Key Location |
|------------|---------|--------------|
| **React 19** | UI framework | `app/src/` |
| **TypeScript** | Type safety | throughout |
| **Vite** | Build tool | `app/vite.config.ts` |
| **Mantine** | UI component library | `app/src/components/` |
| **Overmind** | State management | `app/src/state/` |
| **XState** | State machines | `app/src/machines/` |
| **React Router v7** | Routing | `app/src/routes/` |
| **GraphQL Codegen** | Typed Hasura client | `app/graphql.codegen.yml` |

---

## Important Patterns

### Backend: Hasura Event → Nest Handler

1. Table trigger defined in metadata YAML (`api/data/hasura/metadata/databases/default/tables/`)
2. Trigger calls webhook: `API_HASURA_EVENT_ENDPOINT`
3. Handler in Nest service with `@TrackedHasuraEventHandler` decorator
4. Handler performs side effects (create auth user, send email, etc.)

### Backend: Auth Flow

1. Supertokens handles signup/signin at `/auth/*`
2. Sessions include Hasura JWT claims (`x-hasura-user-id`, `x-hasura-default-role`, etc.)
3. Hasura validates JWT for GraphQL requests
4. Nest endpoints use `AuthGuard` for session verification

### Frontend: Schema-Driven Development

1. Define GraphQL fragment in `src/state/[module]/[module].graphql`
2. Run `yarn generate:gql` → generates types, queries, mutations, actions (see `docs/frontend/codegen.md`)
3. CRUD operations auto-generated in `[module].module.ts`
4. Custom logic goes in `actions.ts`

### Frontend: UI Hierarchy

Components follow naming: `[Prefix][Context...][Entity][Type]`
- Example: `SuperAdminBookingActions.tsx`
- Prefix = role scope, Entity = domain, Type = component type

---

## File Naming Conventions

### Backend (`api/api/src/`)

- `*.module.ts` — NestJS module definition
- `*.controller.ts` — HTTP endpoints
- `*.service.ts` — Business logic
- `*.graphql` — GraphQL schema fragments
- `*.guard.ts` — Route guards

### Hasura (`api/data/hasura/`)

- `migrations/default/<timestamp>_<name>/up.sql` — Forward migration
- `migrations/default/<timestamp>_<name>/down.sql` — Rollback migration
- `metadata/databases/default/tables/public_*.yaml` — Table permissions/triggers

### Frontend (`app/src/`)

- `screens/**/[Prefix][Entity].tsx` — List screens
- `screens/**/[Prefix][Entity]s.tsx` — Detail screens
- `components/**/[Prefix][Entity]Actions.tsx` — CRUD form drawers
- `components/**/[Prefix][Entity]Schemas.tsx` — Form field definitions
- `components/**/[Prefix][Entity]View.tsx` — Detail display
- `state/[module]/index.ts` — Module export
- `state/[module]/[module].graphql` — GraphQL operations
- `state/[module]/actions.ts` — Custom actions
- `machines/*.machine.ts` — XState machines

---

## Common Commands

### Backend (from `api/docker/`)

```bash
# Start local stack
docker compose --env-file ./.env -f docker-compose.yml -f docker-compose.override.yml up -d --build

# Stop local stack
docker compose -f docker-compose.yml -f docker-compose.override.yml down

# View logs
docker compose -f docker-compose.yml -f docker-compose.override.yml logs -f api
docker compose -f docker-compose.yml -f docker-compose.override.yml logs -f hasura
```

### Frontend (from `app/`)

```bash
yarn install          # Install dependencies
yarn dev              # Start dev server (https://app.rockwellapp.com:5173)
yarn build            # Production build
yarn generate:gql     # Regenerate GraphQL types (if this fails on Unix shells, run: DEBUG=1 VERBOSE=1 graphql-codegen --config graphql.codegen.yml)
yarn generate:module  # Generate new state/UI module
yarn devtool          # Open Overmind devtools
```

---

## When in Doubt

1. **Search the codebase** — Look for similar implementations
2. **Read the relevant doc** — Use the index above
3. **Check existing patterns** — This repo has established conventions; follow them
4. **Use code generators** — `yarn generate:module` for frontend, existing migrations for backend patterns
5. **Look at tests/examples** — `api/api/src/test/` and `app/src/machines/*.example.tsx`
