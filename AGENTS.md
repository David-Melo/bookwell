# AGENTS.md — LLM Agent Guide

This file helps LLM agents navigate and work in this repository efficiently. It provides a high-level overview and an index to detailed documentation. **Read only what you need** — drill down into specific docs based on the task at hand.

## Repository Overview

**Rockwell** is a booking/scheduling platform with:

- **Backend** (`bw-api/`) — Hasura GraphQL + NestJS + Temporal + Supertokens auth
- **Frontend** (`bw-app/`) — React + TypeScript + Vite + Mantine UI + XState

The system is multi-tenant with role-based access control. Primary data flows through Hasura GraphQL; the NestJS service handles auth, file uploads, and event-driven side effects.

## Repository Structure

```
rockwell/
├── bw-api/                    # Backend monorepo
│   ├── api/                   # NestJS service (auth, uploads, event handlers)
│   │   └── src/               # Source code
│   ├── data/                  # Hasura schema + metadata
│   │   └── hasura/
│   │       ├── migrations/    # SQL migrations
│   │       └── metadata/      # Permissions, triggers, relationships
│   └── docker/                # Docker Compose stack
├── bw-app/                    # Frontend (React/Vite)
│   └── src/
│       ├── components/        # UI components
│       ├── screens/           # Page components
│       ├── state/             # Overmind state management
│       └── machines/          # XState state machines
└── docs/                      # Documentation (detailed reference)
    └── backend/               # Backend-specific docs
```

---

## Documentation Index

All detailed documentation lives in `./docs/`. Use this index to find what you need.

### Backend Documentation (`docs/backend/`)

| Document | When to Read | Path |
|----------|--------------|------|
| **README** | Starting point for backend work | `docs/backend/README.md` |
| **Architecture** | Understanding system components and data flows | `docs/backend/architecture.md` |
| **API Reference** | Working with HTTP endpoints (Nest + Hasura) | `docs/backend/api.md` |
| **Auth & Authorization** | Supertokens, sessions, JWT claims, permissions | `docs/backend/auth.md` |
| **NestJS Deep Dive** | Module structure, dependencies, Hasura integration | `docs/backend/nestjs-api.md` |
| **Patterns (Best Practices)** | How-to playbooks for common tasks | `docs/backend/patterns.md` |
| **Config & Environment** | Environment variables reference | `docs/backend/config-and-env.md` |
| **Data & Storage** | Postgres, MongoDB, Dropbox, migrations | `docs/backend/data-and-storage.md` |
| **Services & Docker** | Docker Compose stack, service details | `docs/backend/services-and-docker.md` |
| **Operations Runbook** | Start/stop, logs, debugging, common incidents | `docs/backend/operations-runbook.md` |
| **Glossary** | Terminology definitions | `docs/backend/glossary.md` |

### Frontend Documentation (`bw-app/`)

| Document | When to Read | Path |
|----------|--------------|------|
| **Implementation Summary** | Booking status state machine overview | `bw-app/IMPLEMENTATION_SUMMARY.md` |
| **Integration Guide** | How to integrate booking status component | `bw-app/INTEGRATION_GUIDE.md` |
| **State Machine Docs** | XState machine configuration details | `bw-app/src/machines/README.md` |

---

## Quick Reference by Task

### "I need to understand the system"

1. Read `docs/backend/README.md` — quickstart and key URLs
2. Read `docs/backend/architecture.md` — component diagram and data flows
3. Skim `docs/backend/glossary.md` — terminology

### "I need to modify the database schema"

1. Read `docs/backend/patterns.md` → "Hasura migrations"
2. Read `docs/backend/data-and-storage.md` → schema locations
3. Look at existing migrations: `bw-api/data/hasura/migrations/default/`

### "I need to add a Hasura event trigger"

1. Read `docs/backend/patterns.md` → "Hasura event triggers → Nest handlers"
2. Read `docs/backend/nestjs-api.md` → Hasura event-handling lifecycle
3. Look at examples: `bw-api/api/src/user/user.service.ts`

### "I need to add a new API endpoint"

1. Read `docs/backend/api.md` — endpoint patterns
2. Read `docs/backend/nestjs-api.md` → controllers vs event-only modules
3. Look at examples: `bw-api/api/src/upload/upload.controller.ts`

### "I need to work with authentication"

1. Read `docs/backend/auth.md` — full auth flow
2. Look at: `bw-api/api/src/auth/`

### "I need to understand environment config"

1. Read `docs/backend/config-and-env.md` — variable reference
2. Look at: `bw-api/docker/.env` (template)

### "I need to run the stack locally"

1. Read `docs/backend/README.md` → Quickstart
2. Read `docs/backend/operations-runbook.md` → Start/stop commands

### "I need to debug an issue"

1. Read `docs/backend/operations-runbook.md` — logs, common incidents
2. Check service status with Docker Compose commands

### "I need to work with Docker / add a service"

1. Read `docs/backend/services-and-docker.md` — full service inventory and compose structure
2. Read `docs/backend/operations-runbook.md` — start/stop/restart commands
3. Look at compose files: `bw-api/docker/docker-compose.yml` (base) + `docker-compose.override.yml` (local)
4. Look at service Dockerfiles: `bw-api/docker/api/Dockerfile`, `bw-api/docker/hasura-console/Dockerfile`
5. Environment template: `bw-api/docker/.env`

### "I need to understand Caddy / reverse proxy routing"

1. Read `docs/backend/services-and-docker.md` → "Caddy routing"
2. Look at Caddyfiles: `bw-api/docker/local/Caddyfile`, `bw-api/docker/staging/Caddyfile`

### "I need to work on the frontend"

1. Look at `bw-app/src/` structure
2. State management: `bw-app/src/state/`
3. State machines: `bw-app/src/machines/`
4. Read `bw-app/IMPLEMENTATION_SUMMARY.md` for patterns

---

## Key Technologies

### Backend

| Technology | Purpose | Key Location |
|------------|---------|--------------|
| **Hasura** | Primary GraphQL API + permissions | `bw-api/data/hasura/` |
| **NestJS** | Auth, uploads, event handlers | `bw-api/api/src/` |
| **Supertokens** | Authentication/sessions | `bw-api/api/src/auth/` |
| **Temporal** | Workflow engine | `bw-api/api/src/temporal/` |
| **Postgres** | Primary database | via Hasura |
| **Dropbox** | File storage | `bw-api/api/src/services/storage/` |

### Frontend

| Technology | Purpose | Key Location |
|------------|---------|--------------|
| **React 19** | UI framework | `bw-app/src/` |
| **Vite** | Build tool | `bw-app/vite.config.ts` |
| **Mantine** | UI component library | throughout components |
| **Overmind** | State management | `bw-app/src/state/` |
| **XState** | State machines | `bw-app/src/machines/` |
| **GraphQL Codegen** | Typed Hasura client | `bw-app/graphql.codegen.yml` |

---

## Important Patterns

### Hasura Event → Nest Handler Pattern

1. Table trigger defined in metadata YAML (`bw-api/data/hasura/metadata/databases/default/tables/`)
2. Trigger calls webhook: `API_HASURA_EVENT_ENDPOINT`
3. Handler in Nest service with `@TrackedHasuraEventHandler` decorator
4. Handler performs side effects (create auth user, send email, etc.)

### Auth Flow

1. Supertokens handles signup/signin at `/auth/*`
2. Sessions include Hasura JWT claims (`x-hasura-user-id`, `x-hasura-default-role`, etc.)
3. Hasura validates JWT for GraphQL requests
4. Nest endpoints use `AuthGuard` for session verification

### Module Pattern (NestJS)

- **HTTP-facing modules**: have controllers (e.g., `UploadModule`, `UserModule`)
- **Event-only modules**: services only, invoked by Hasura triggers (e.g., `TenantModule`, `DocumentModule`)

---

## File Naming Conventions

### Backend (`bw-api/api/src/`)

- `*.module.ts` — NestJS module definition
- `*.controller.ts` — HTTP endpoints
- `*.service.ts` — Business logic
- `*.graphql` — GraphQL schema fragments
- `*.guard.ts` — Route guards

### Hasura (`bw-api/data/hasura/`)

- `migrations/default/<timestamp>_<name>/up.sql` — Forward migration
- `migrations/default/<timestamp>_<name>/down.sql` — Rollback migration
- `metadata/databases/default/tables/public_*.yaml` — Table permissions/triggers

### Frontend (`bw-app/src/`)

- `screens/**/` — Page-level components
- `components/**/` — Reusable UI components
- `state/**/` — Overmind state modules
- `machines/*.machine.ts` — XState machines

---

## Common Commands

### Backend (from `bw-api/docker/`)

```bash
# Start local stack
docker compose --env-file ./.env -f docker-compose.yml -f docker-compose.override.yml up -d --build

# Stop local stack
docker compose -f docker-compose.yml -f docker-compose.override.yml down

# View logs
docker compose -f docker-compose.yml -f docker-compose.override.yml logs -f api
docker compose -f docker-compose.yml -f docker-compose.override.yml logs -f hasura
```

### Frontend (from `bw-app/`)

```bash
yarn install
yarn dev          # Start dev server
yarn build        # Production build
yarn generate     # GraphQL codegen
```

---

## When in Doubt

1. **Search the codebase** — Look for similar implementations
2. **Read the relevant doc** — Use the index above
3. **Check existing patterns** — This repo has established conventions; follow them
4. **Look at tests/examples** — `bw-api/api/src/test/` and `bw-app/src/machines/*.example.tsx`
