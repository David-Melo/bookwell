<!-- Last updated: 2026-01-16 -->

# 🏢 Rockwell

**A modern booking and scheduling platform** for managing venues, talent, and events across multiple tenants.

---

## What's Inside

This monorepo contains everything you need to run the platform:

- **`bw-api/`** — Backend services: GraphQL API (Hasura), authentication, file uploads, background workflows
- **`bw-app/`** — Frontend: React-based admin dashboard with role-based access
- **`docs/`** — Comprehensive documentation for both backend and frontend

---

## Quick Start

### Prerequisites

- [Node.js](https://nodejs.org/) 18+ (20+ recommended)
- [Yarn](https://yarnpkg.com/) package manager
- [Docker](https://www.docker.com/) and Docker Compose

### 1. Start the Backend

```bash
cd bw-api/docker
cp example.env .env          # Configure your environment
docker compose --env-file ./.env -f docker-compose.yml -f docker-compose.override.yml up -d --build
```

This starts: Hasura GraphQL, NestJS API, PostgreSQL, Supertokens auth, Temporal workflows, and more.

**Key URLs (local):**
| Service | URL |
|---------|-----|
| Hasura GraphQL | http://localhost:8080 |
| NestJS API | http://localhost:9000 |
| Hasura Console | http://localhost:9695 |

### 2. Start the Frontend

```bash
cd bw-app
yarn install
cp example.env .env          # Configure your environment
yarn dev
```

Open **https://app.rockwellapp.com:5173** in your browser.

> **Note**: Local development requires SSL certificates in the `bw-app/dev/` directory. See [Frontend Docs](docs/frontend/README.md) for setup details.

---

## Project Structure

```
rockwell/
├── 📁 bw-api/              # Backend
│   ├── api/                # NestJS service (auth, uploads, events)
│   ├── data/hasura/        # Database migrations & Hasura metadata
│   ├── docker/             # Docker Compose stack
│   └── tools/              # Code generators
├── 📁 bw-app/              # Frontend
│   ├── src/                # React application
│   │   ├── components/     # Reusable UI components
│   │   ├── screens/        # Page components
│   │   ├── state/          # Overmind state modules
│   │   └── machines/       # XState state machines
│   └── tools/              # Module generator
└── 📁 docs/                # Documentation
    ├── backend/            # 11 backend guides
    └── frontend/           # 18 frontend guides
```

---

## 📚 Documentation

### Backend Guides

| Guide | What You'll Learn |
|-------|-------------------|
| [Getting Started](docs/backend/README.md) | Quickstart, ports, and where things are |
| [Architecture](docs/backend/architecture.md) | How the backend systems connect |
| [API Reference](docs/backend/api.md) | Available HTTP and GraphQL endpoints |
| [Authentication](docs/backend/auth.md) | Supertokens auth flow and permissions |
| [Database & Storage](docs/backend/data-and-storage.md) | Data model, migrations, file storage |
| [Docker Services](docs/backend/services-and-docker.md) | What's running in the Docker stack |
| [Operations](docs/backend/operations-runbook.md) | Running, debugging, and viewing logs |
| [Patterns](docs/backend/patterns.md) | Code conventions and best practices |
| [Config Reference](docs/backend/config-and-env.md) | Environment variables explained |

### Frontend Guides

| Guide | What You'll Learn |
|-------|-------------------|
| [Getting Started](docs/frontend/README.md) | Setup and development workflow |
| [Code Generation](docs/frontend/codegen.md) | ⭐ **Start here** — How to add new features |
| [Architecture](docs/frontend/architecture.md) | App structure and data flow |
| [Routing](docs/frontend/routing.md) | Navigation and route patterns |
| [State Management](docs/frontend/state-management.md) | Overmind modules and actions |
| [GraphQL](docs/frontend/graphql.md) | Working with the GraphQL client |
| [Components](docs/frontend/components.md) | UI building blocks (Mantine) |
| [Forms](docs/frontend/form-schemas.md) | Dynamic form generation system |
| [Views](docs/frontend/view-schemas.md) | Detail view configuration |
| [Patterns](docs/frontend/patterns.md) | Code conventions and recipes |

### Quick Reference

- [Backend Glossary](docs/backend/glossary.md) — Backend terminology
- [Frontend Glossary](docs/frontend/glossary.md) — Frontend terminology
- [AGENTS.md](AGENTS.md) — Detailed technical index (for AI assistants)

---

## Common Tasks

| I want to... | Read this |
|--------------|-----------|
| Add a new database table | [Backend Patterns](docs/backend/patterns.md) → Hasura migrations |
| Add a Hasura event trigger | [Backend Patterns](docs/backend/patterns.md) → Event triggers |
| Add a new API endpoint | [API Reference](docs/backend/api.md) |
| Add a new frontend screen | [Code Generation](docs/frontend/codegen.md) |
| Add a new state module | [Code Generation](docs/frontend/codegen.md) + [State Management](docs/frontend/state-management.md) |
| Work with forms | [Form Schemas](docs/frontend/form-schemas.md) |
| Debug backend issues | [Operations Runbook](docs/backend/operations-runbook.md) |
| Understand auth flow | [Backend Auth](docs/backend/auth.md) + [Frontend Auth](docs/frontend/auth.md) |

---

## Tech Stack

### Backend

| Technology | Version | Purpose |
|------------|---------|---------|
| [Hasura](https://hasura.io/) | 2.47.0 | GraphQL API, permissions, event triggers |
| [NestJS](https://nestjs.com/) | 11.x | API server, webhooks, auth integration |
| [PostgreSQL](https://www.postgresql.org/) | 17 | Primary database |
| [Supertokens](https://supertokens.com/) | 10.1 | Authentication & sessions |
| [Temporal](https://temporal.io/) | 1.27.2 | Background workflows |
| [Caddy](https://caddyserver.com/) | 2.9.1 | Reverse proxy |

### Frontend

| Technology | Version | Purpose |
|------------|---------|---------|
| [React](https://react.dev/) | 19.x | UI framework |
| [TypeScript](https://www.typescriptlang.org/) | 5.8 | Type safety |
| [Vite](https://vite.dev/) | 6.x | Build tool & dev server |
| [Mantine](https://mantine.dev/) | 8.x | Component library |
| [Overmind](https://overmindjs.org/) | 28.x | State management |
| [XState](https://xstate.js.org/) | 5.x | State machines |
| [React Router](https://reactrouter.com/) | 7.x | Routing |

---

## Development Tips

### Backend

```bash
# View logs
cd bw-api/docker
docker compose -f docker-compose.yml -f docker-compose.override.yml logs -f api

# Restart a service
docker compose -f docker-compose.yml -f docker-compose.override.yml restart api

# Stop everything
docker compose -f docker-compose.yml -f docker-compose.override.yml down
```

### Frontend

```bash
# Generate a new module (state + UI)
yarn generate:module

# Regenerate GraphQL types after schema changes
yarn generate:gql

# Open Overmind devtools
yarn devtool
```

---

## Need Help?

1. **Check the docs** — Most questions are answered in `docs/`
2. **Search the codebase** — Look for similar implementations
3. **Check AGENTS.md** — Detailed technical index with task-based references

---

## License

[Add license information here]
