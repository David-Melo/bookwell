# Update AGENTS.md — Documentation Index Generator

## Purpose

Regenerate the `AGENTS.md` file in the repository root to serve as an up-to-date index and navigation guide for LLM agents working in this codebase.

## When to Run

- After adding, removing, or significantly updating documentation in `./docs/`
- After major structural changes to the repository
- Periodically to ensure the index stays current

---

## Process

### Step 1: Discover All Documentation

Scan these locations for documentation files:

```
./docs/backend/       # Backend documentation
./docs/frontend/      # Frontend documentation  
./docs/               # Any other doc subdirectories
./bw-app/*.md         # Frontend guides (IMPLEMENTATION_SUMMARY.md, INTEGRATION_GUIDE.md)
./bw-api/*.md         # Backend root docs
```

For each `.md` file found:
1. Read the file
2. Extract the **title** (first `#` heading)
3. Extract the **purpose** (usually first paragraph or "Overview" section but sythesize from contents)
4. Note the **file path** relative to repo root

### Step 2: Categorize Documentation

Group discovered docs into categories:

| Category | Description |
|----------|-------------|
| **Backend Core** | Architecture, API, services, Docker |
| **Backend Data** | Database, migrations, storage |
| **Backend Auth** | Authentication, authorization |
| **Backend Operations** | Runbook, debugging, deployment |
| **Backend Patterns** | Code patterns, conventions |
| **Frontend Core** | Architecture, routing, components |
| **Frontend State** | Overmind, GraphQL, state machines |
| **Frontend UI** | Forms, views, schemas, theming |
| **Frontend Patterns** | Code patterns, conventions |
| **Frontend Tooling** | Code generation, dev tools |
| **Reference** | Glossary, dependencies, config |

### Step 3: Generate Task-Based Index

For each common development task, identify which docs are relevant:

**System Understanding Tasks:**
- "I need to understand the system" → README files, architecture docs
- "I need to understand the data model" → data docs, schema docs

**Backend Tasks:**
- "I need to modify the database schema" → migrations, data-and-storage, patterns
- "I need to add a Hasura event trigger" → patterns, nestjs-api
- "I need to add a new API endpoint" → api, nestjs-api, patterns
- "I need to work with authentication" → auth docs
- "I need to understand environment config" → config-and-env
- "I need to work with Docker" → services-and-docker, operations-runbook
- "I need to debug a backend issue" → operations-runbook

**Frontend Tasks:**
- "I need to add a new screen" → routing, ui-hierarchy, patterns
- "I need to add a new state module" → state-management, codegen, patterns
- "I need to add a GraphQL operation" → graphql, codegen
- "I need to work with forms" → form-schemas, patterns
- "I need to modify the theme" → components, config
- "I need to work with state machines" → state-machines
- "I need to understand routing" → routing
- "I need to debug a frontend issue" → architecture, state-management

**Cross-Cutting Tasks:**
- "I need to add a new entity end-to-end" → backend patterns + frontend codegen
- "I need to understand the auth flow" → both auth docs

### Step 4: Extract Key Patterns

From the patterns docs, identify the most important patterns to highlight:

**Backend Patterns (from `docs/backend/patterns.md`):**
- Hasura migrations
- Hasura event triggers
- NestJS modules
- API services
- Temporal workers
- And So On...

**Frontend Patterns (from `docs/frontend/patterns.md`):**
- State modules
- GraphQL files
- List/Detail screens
- Form schemas
- View schemas
- Route configuration
- And So On...

### Step 5: Generate AGENTS.md

Write the updated `AGENTS.md` file with this structure:

```markdown
# AGENTS.md — LLM Agent Guide

[Brief intro - what this file is for]

## Repository Overview

[3-5 sentence description of the project]
[Key technologies for backend and frontend]

## Repository Structure

[ASCII tree showing major directories]

---

## Documentation Index

### Backend Documentation (`docs/backend/`)

| Document | When to Read | Path |
|----------|--------------|------|
| [for each backend doc: name, use case, path] |

### Frontend Documentation (`docs/frontend/`)

| Document | When to Read | Path |
|----------|--------------|------|
| [for each frontend doc: name, use case, path] |

### Other Documentation

| Document | When to Read | Path |
|----------|--------------|------|
| [any other docs found] |

---

## Quick Reference by Task

### [Task Category]

[For each task: numbered steps pointing to specific docs]

[Repeat for all task categories]

---

## Key Technologies

### Backend

| Technology | Purpose | Key Location |
|------------|---------|--------------|
| [table of backend tech] |

### Frontend

| Technology | Purpose | Key Location |
|------------|---------|--------------|
| [table of frontend tech] |

---

## Important Patterns

### [Pattern Name]

[Brief description and key files]

[Repeat for major patterns]

---

## File Naming Conventions

[Conventions for backend, frontend, docs]

---

## Common Commands

### Backend

[Docker commands]

### Frontend

[Yarn commands]

---

## When in Doubt

[General guidance for agents]
```

---

## Quality Requirements

### Must Include

1. **Every doc file** in `./docs/` must appear in the index
2. **Task references** must point to actual doc paths that exist
3. **Technologies** must match what's actually in the codebase
4. **Commands** must be copy-paste ready and correct
5. **Patterns** should reference the patterns docs, not invent new ones

### Must NOT Include

1. Documentation that doesn't exist
2. Commands that haven't been verified
3. Outdated technology versions
4. Guessed or assumed information

### Verification

After generating, verify:
- [ ] All linked doc paths exist
- [ ] Technology versions match package.json files
- [ ] Commands match what's in compose files and package.json scripts
- [ ] No placeholder text remains

---

## Output

Write the complete updated `AGENTS.md` to the repository root, overwriting the existing file.

Add a comment at the top of the file indicating when it was last updated:

```markdown
<!-- Last updated: [DATE] -->
<!-- Run `.cursor/commands/update-agents.md` to regenerate -->
```

---

## Investigation Workflow

Execute in this order:

### 1. List all documentation files

```bash
find ./docs -name "*.md" -type f | sort
```

Also check:
- `./bw-app/*.md`
- `./bw-api/*.md`
- `./README.md` (if exists)

### 2. Read each doc file

For each file, read at least the first 100 lines to understand:
- What the doc covers
- When someone should read it
- Key sections/topics

### 3. Read key source files for technology versions

- `./bw-api/api/package.json` — Backend dependencies
- `./bw-app/package.json` — Frontend dependencies
- `./bw-api/docker/docker-compose.yml` — Docker services

### 4. Read existing AGENTS.md (if present)

Preserve any custom sections or notes that aren't generated from docs.

### 5. Generate the updated file

Following the structure above, generate a complete AGENTS.md.

### 6. Verify all links

Ensure every doc path referenced actually exists.

---

## Notes

- This command should be **idempotent** — running it multiple times produces the same output if docs haven't changed
- The generated AGENTS.md should be **complete** — an agent should be able to use it without reading this command file
- Focus on **discoverability** — the goal is to help agents find the right doc quickly, not to summarize all docs
