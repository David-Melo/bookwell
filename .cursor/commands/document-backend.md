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
- **Preserve stable structure and filenames** unless there’s a strong reason to change (if you change structure, explain why in the docs).
- **Minimize churn**: avoid rewriting whole files if only a small section is outdated.
- **Update what changed**: reconcile docs against current source-of-truth (docker/compose, config loaders, API routes, data layer).
- **Never “cargo cult”**: remove or clearly mark sections that are no longer true.
- **Add an “Updates” note** at the top of each touched doc with:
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
7. `docs/backend/auth.md` (only if auth exists; otherwise explicitly state “no auth found”)
8. `docs/backend/operations-runbook.md`
9. `docs/backend/glossary.md`

If you discover major subsystems (queues, workers, websockets, cron jobs, third-party integrations), add additional files under `docs/backend/` with specific names (e.g. `workers.md`, `integrations-stripe.md`).

## Quality bar (strict)
- **Be specific**: name the real folders, config keys, ports, container names, commands, and request/response shapes you find in code.
- **Don’t guess**: if something isn’t provable from the repo, label it as *unknown* and state what evidence is missing.
- **Prioritize workflows**: every major subsystem must have “How to run”, “How it works”, “How it fails”, “How to debug”.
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
- **Ports & networking**: what listens where; what’s internal-only vs exposed
- **Volumes**: what persists and where it’s stored on disk (`./bw-api/data` etc.)
- **Healthchecks & dependencies**: startup order, readiness, migrations/seed behavior
- **How to run**: copy/paste commands for dev and production-like run

### 3) Configuration & secrets (make it safe to operate)
Find how config is loaded (env files, config modules, docker env, secrets):
- list required env vars and defaults (table)
- document config precedence (env > file > defaults)
- document “dangerous” settings (debug flags, insecure CORS, open auth, default passwords)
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

### 9) Synthesize into “how the system works”
Produce:
- an architecture explanation (components + data flows)
- “request lifecycle” narrative (from ingress → validation → business logic → storage → response)
- key invariants/assumptions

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
- Logs: where, how to read, what “good” looks like
- Common incidents and playbooks (DB down, migrations stuck, auth failures, 5xx spikes)
- Debug checklist

## Writing rules
- Prefer **tables** for reference data (env vars, ports, endpoints).
- Prefer **step-by-step** lists for procedures.
- Call out important caveats with “**Note:** …” and “**Warning:** …”.
- If you find inconsistencies, document them and propose a cleanup (short “Future improvements” section per file).

## Definition of done (checklist)
- `docs/backend/README.md` contains a true quickstart that matches the repo.
- Every discovered service has its **ports, purpose, dependencies, volumes, and health** documented.
- Every discovered config key/env var is either documented or explicitly listed as *unknown*.
- API docs include an endpoint index and at least one working example per domain (with placeholder tokens).
- Runbook includes at least 5 “common failures” with concrete debug steps (logs/commands/where-to-look).
- The docs contain **no vague claims** (e.g. “uses Redis”) without evidence (file/path, compose service, or code init).