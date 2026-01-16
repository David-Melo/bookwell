# Update README.md — Human-Friendly Project Overview

## Purpose

Generate or update the root `README.md` file to provide a welcoming, accessible overview of the project for human developers. This is the first thing people see when they visit the repository.

**Audience**: Human developers (new team members, contributors, reviewers)

**Tone**: Friendly, approachable, concise — not overly technical

**Contrast with AGENTS.md**: The AGENTS.md is a detailed index optimized for LLM agents. The README.md should be scannable, visual, and answer "what is this and how do I get started?" quickly.

---

## Process

### Step 1: Gather Project Information

Read these files to understand the project:

1. `docs/backend/README.md` — Backend overview
2. `docs/frontend/README.md` — Frontend overview
3. `bw-api/docker/docker-compose.yml` — What services exist
4. `bw-app/package.json` — Frontend scripts
5. `AGENTS.md` — Can reference for accurate technical details

### Step 2: Structure the README

Use this structure (adapt as needed):

```markdown
# Project Name

[1-2 sentence hook — what this project does and who it's for]

## What's Inside

[Brief description of the two main parts: backend and frontend]
[Use bullet points, keep it high-level]

## Quick Start

### Prerequisites

[What you need installed — Node, Docker, etc.]

### Get Running

[Minimal steps to get the project running locally]
[Use code blocks, make it copy-paste friendly]

## Project Structure

[Simple visual tree — just the main folders]
[Brief description of each]

## Documentation

[Index of available docs with friendly descriptions]
[Group by topic, link to each doc]

## Common Tasks

[Quick links to "how do I..." for common operations]
[Keep it brief — point to docs for details]

## Tech Stack

[Visual or table showing main technologies]
[Include versions where helpful]

## Contributing

[Brief note on how to contribute or who to contact]

## License

[License info if applicable]
```

### Step 3: Writing Guidelines

**Do:**
- Use friendly, welcoming language
- Include emojis sparingly for visual appeal (📁 🚀 ⚙️)
- Keep paragraphs short (2-3 sentences max)
- Use bullet points and tables for scannability
- Include working code examples
- Link to detailed docs instead of explaining everything

**Don't:**
- Overwhelm with technical details
- Include every possible command or option
- Use jargon without brief explanation
- Make it longer than necessary
- Duplicate content from other docs

### Step 4: Documentation Index

Create a friendly docs index organized by topic:

**Getting Started**
- Backend quickstart
- Frontend quickstart

**Architecture & Design**
- How the system works
- Data model and storage

**Development Guides**
- Adding features
- Code patterns
- Testing

**Operations**
- Running locally
- Debugging
- Deployment

For each doc, write a one-line friendly description (not the filename).

---

## Template

```markdown
<!-- Last updated: [DATE] -->

# 🏢 Rockwell

**A modern booking and scheduling platform** for managing venues, talent, and events.

[Optional: Add a screenshot or diagram here]

---

## What's Inside

This monorepo contains everything you need:

- **`bw-api/`** — Backend services (GraphQL API, authentication, file storage, workflows)
- **`bw-app/`** — Frontend application (React-based admin dashboard)
- **`docs/`** — Comprehensive documentation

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
docker compose -f docker-compose.yml -f docker-compose.override.yml up -d --build
```

This starts: Hasura GraphQL, NestJS API, PostgreSQL, Supertokens auth, and more.

### 2. Start the Frontend

```bash
cd bw-app
yarn install
cp example.env .env          # Configure your environment  
yarn dev
```

Open [https://app.rockwellapp.com:5173](https://app.rockwellapp.com:5173) in your browser.

> **Note**: Local development requires SSL certificates. See the frontend docs for setup.

---

## Project Structure

```
rockwell/
├── 📁 bw-api/          # Backend
│   ├── api/            # NestJS service
│   ├── data/           # Database schemas & migrations
│   └── docker/         # Docker Compose setup
├── 📁 bw-app/          # Frontend
│   └── src/            # React application
└── 📁 docs/            # Documentation
    ├── backend/        # Backend guides
    └── frontend/       # Frontend guides
```

---

## Documentation

### 📚 Backend

| Guide | Description |
|-------|-------------|
| [Getting Started](docs/backend/README.md) | Setup, ports, and first steps |
| [Architecture](docs/backend/architecture.md) | How the backend systems connect |
| [API Reference](docs/backend/api.md) | Available endpoints |
| [Authentication](docs/backend/auth.md) | How auth works |
| [Database & Storage](docs/backend/data-and-storage.md) | Data model and migrations |
| [Docker Services](docs/backend/services-and-docker.md) | What runs in Docker |
| [Operations](docs/backend/operations-runbook.md) | Running, debugging, logs |
| [Patterns](docs/backend/patterns.md) | Code conventions |

### 🎨 Frontend

| Guide | Description |
|-------|-------------|
| [Getting Started](docs/frontend/README.md) | Setup and development |
| [Code Generation](docs/frontend/codegen.md) | **Start here** — How to add new features |
| [Architecture](docs/frontend/architecture.md) | App structure and data flow |
| [Routing](docs/frontend/routing.md) | Navigation and routes |
| [State Management](docs/frontend/state-management.md) | Overmind patterns |
| [Components](docs/frontend/components.md) | UI building blocks |
| [Forms](docs/frontend/form-schemas.md) | Dynamic form system |
| [Patterns](docs/frontend/patterns.md) | Code conventions |

### 📖 Reference

- [Backend Glossary](docs/backend/glossary.md) — Backend terminology
- [Frontend Glossary](docs/frontend/glossary.md) — Frontend terminology
- [AGENTS.md](AGENTS.md) — Detailed index for AI assistants

---

## Common Tasks

| Task | Guide |
|------|-------|
| Add a new database table | [Backend Patterns](docs/backend/patterns.md) |
| Add a new API endpoint | [API Reference](docs/backend/api.md) |
| Add a new frontend screen | [Code Generation](docs/frontend/codegen.md) |
| Add a new state module | [State Management](docs/frontend/state-management.md) |
| Debug backend issues | [Operations Runbook](docs/backend/operations-runbook.md) |

---

## Tech Stack

### Backend

| Technology | Purpose |
|------------|---------|
| **Hasura** | GraphQL API & permissions |
| **NestJS** | API server & webhooks |
| **PostgreSQL** | Primary database |
| **Supertokens** | Authentication |
| **Temporal** | Background workflows |
| **Caddy** | Reverse proxy |

### Frontend

| Technology | Purpose |
|------------|---------|
| **React 19** | UI framework |
| **TypeScript** | Type safety |
| **Vite** | Build tool |
| **Mantine** | Component library |
| **Overmind** | State management |
| **XState** | State machines |

---

## Contributing

[Add contribution guidelines or contact info here]

---

## License

[Add license info here]
```

---

## Output

Write three README files:

1. **`README.md`** (root) — Project overview, links to both apps
2. **`bw-api/README.md`** — Backend-specific overview
3. **`bw-app/README.md`** — Frontend-specific overview

Include a timestamp comment at the top of each:

```markdown
<!-- Last updated: [DATE] -->
```

---

## Scoped README: `bw-api/README.md`

**Important**: Preserve the existing badge at the top of the file.

Structure:
```markdown
[PRESERVE EXISTING BADGE]

# Rockwell API

[1-2 sentence description]

## What This Service Does

[Bullet list of responsibilities]

## Quick Start

[Docker commands to run]

## Project Structure

[Simple tree of api/ and data/ folders]

## Key Components

[Table: Component | Purpose | Location]

## Documentation

[Links to backend docs in ../docs/backend/]

## Common Commands

[Table of useful commands]

## Environment

[Point to config docs and .env template]
```

---

## Scoped README: `bw-app/README.md`

Replace the generic Vite template content entirely.

Structure:
```markdown
<!-- Last updated: [DATE] -->

# Rockwell App

[1-2 sentence description]

## What This App Does

[Bullet list of features/capabilities]

## Quick Start

[yarn install, yarn dev steps]

## Project Structure

[Simple tree of src/ folder]

## Key Concepts

[Brief intro to: state modules, code generation, routing]

## Documentation

[Links to frontend docs in ../docs/frontend/]

## Common Commands

[Table of yarn scripts]

## Environment

[Point to config docs and example.env]
```

---

## Quality Checklist

- [ ] Can someone understand what this project does in 30 seconds?
- [ ] Are the quick start steps actually quick (< 5 commands)?
- [ ] Do all documentation links work?
- [ ] Is the tone friendly and welcoming?
- [ ] Is it scannable (short paragraphs, bullets, tables)?
- [ ] Does it avoid duplicating content from other docs?
- [ ] Does `bw-api/README.md` preserve the existing badge?
- [ ] Does `bw-app/README.md` replace the Vite template content?
- [ ] Do scoped READMEs link to their respective docs folders?
