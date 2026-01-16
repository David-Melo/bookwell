# Frontend Documentation (Senior-Quality) — `bw-app`

## Mode selection: create vs update (always do this first)
Before analyzing code, **scan for existing frontend documentation** under:
- `./docs/frontend/`
- `./docs/` (anything frontend-related)
- root `README.md` and `./bw-app/README*` (if present)

### Repo boundary (important)
Treat `./bw-app` as **its own repository** (it is not a monorepo). When you reference git state, scripts, or README content, do so **from within `./bw-app`** unless explicitly documenting cross-repo integration.

Then choose a mode:
- **Create mode (no existing docs)**: generate the deliverables listed below from scratch.
- **Update mode (docs already exist)**: treat existing docs as the baseline and **update them in place**.

### Update mode rules (make it safe to rerun continuously)
- **Start by reading uncommitted git state (inside `./bw-app`)**:
  - staged changes: `git diff --cached`
  - unstaged changes: `git diff`
  - file list summary: `git status`
  - Use this to decide *what docs must change* (components/state/routes/config/patterns), and to avoid unrelated doc churn.
  - If `./bw-app` is not a git repo or git metadata is unavailable, explicitly note that and proceed by scanning files normally.
- **Preserve stable structure and filenames** unless there's a strong reason to change (if you change structure, explain why in the docs).
- **Minimize churn**: avoid rewriting whole files if only a small section is outdated.
- **Update what changed**: reconcile docs against current source-of-truth (package.json, vite.config, state modules, components, routes).
- **Never "cargo cult"**: remove or clearly mark sections that are no longer true.
- **Add an "Updates" note** at the top of each touched doc with:
  - date
  - what changed (1–5 bullets)
  - what is still unknown / needs verification (if any)

## Mission
Produce **accurate, actionable, maintainable frontend documentation** for `./bw-app` as if you were the lead engineer onboarding a new team member who must ship changes safely.

This is not a summary. It is a **source-of-truth** that other agents and humans can use to:
- run the app locally
- understand the architecture and component boundaries
- modify screens, components, and state without breaking things
- debug issues quickly
- add new features following established patterns

## Output requirements (deliverables)
Write documentation into `./docs/frontend/` as Markdown with **clear filenames**. Create/overwrite these files:

1. `docs/frontend/README.md`
2. `docs/frontend/architecture.md`
3. `docs/frontend/state-management.md`
4. `docs/frontend/routing.md`
5. `docs/frontend/config-and-env.md`
6. `docs/frontend/graphql.md`
7. `docs/frontend/auth.md`
8. `docs/frontend/components.md`
9. `docs/frontend/patterns.md` — **repeating code patterns discovered in the codebase**
10. `docs/frontend/tooling.md`
11. `docs/frontend/dependencies.md` — **complete dependency documentation with versions and links**
12. `docs/frontend/glossary.md`

If you discover major subsystems (state machines, calendar system, file uploads, third-party integrations), add additional files under `docs/frontend/` with specific names (e.g. `state-machines.md`, `calendar.md`, `file-uploads.md`).

## Quality bar (strict)
- **Be specific**: name the real folders, config keys, component names, state modules, and routes you find in code.
- **Don't guess**: if something isn't provable from the repo, label it as *unknown* and state what evidence is missing.
- **Prioritize workflows**: every major subsystem must have "How to use", "How it works", "How it fails", "How to debug".
- **Optimize for scanning**: use short sections, tables for reference data, and bullet lists for steps.
- **Link to code**: when describing key behavior, point to the most relevant files/paths (not line numbers).

## Constraints & safety
- **Do not change application code** while doing documentation. Only write under `./docs/frontend/`.
- **Do not invent commands/config**. If a command is not present in scripts/package.json, label it as *unknown* and explain what you looked for.
- **Avoid destructive steps** (deleting node_modules, clearing caches without explanation). If a reset is required, document it as a clearly-labeled optional step with warnings.

## Investigation workflow (do this in order)

### 1) Map the repository topology
Scan `./bw-app` and produce a concise map:
- the major folders and what they do
- the entrypoints (main.tsx, App.tsx, index.html)
- where configuration is loaded (vite.config.ts, env files)
- where state management is initialized
- where routing is configured

### 2) Build & development overview (top-level truth)
Inspect `./bw-app/package.json` and build config to answer:
- **What scripts exist?** (dev, build, preview, lint, codegen, etc.)
- **Key dependencies**: React version, UI framework, state management, routing, GraphQL client
- **Dev server configuration**: host, port, HTTPS, proxy settings
- **Build output**: where it goes, sourcemaps, optimization settings
- **How to run**: copy/paste commands for dev and production build

### 2.5) Dependencies deep dive (critical for maintenance)
Inspect `./bw-app/package.json` thoroughly and document **every dependency**:

**For each production dependency (`dependencies`):**
- Package name and exact version
- Purpose in this project (1-2 sentences)
- Link to npm page: `https://www.npmjs.com/package/<package-name>`
- Link to official documentation (if available)
- Category (UI, State, Routing, GraphQL, Auth, Utility, etc.)

**For each dev dependency (`devDependencies`):**
- Package name and exact version
- Purpose in this project (1-2 sentences)
- Link to npm page
- Link to official documentation (if available)
- Category (Build, Lint, Types, Testing, Codegen, etc.)

**Organize dependencies into logical groups:**
| Category | Examples |
|----------|----------|
| **Core Framework** | react, react-dom |
| **UI Framework** | @mantine/core, @mantine/hooks, @emotion/react |
| **State Management** | overmind, overmind-react, xstate, @xstate/react |
| **Routing** | react-router-dom |
| **GraphQL** | graphql, overmind-graphql, subscriptions-transport-ws |
| **Authentication** | supertokens-auth-react, supertokens-web-js |
| **Forms & Validation** | formik, yup |
| **Date/Time** | dayjs, moment-timezone |
| **File Handling** | filepond, react-filepond |
| **Utilities** | axios, clsx, uuid, lodash |
| **Build Tools** | vite, @vitejs/plugin-react, typescript |
| **Code Generation** | @graphql-codegen/* packages |
| **Linting** | eslint, eslint-plugin-*, typescript-eslint |
| **Types** | @types/* packages |

**Flag important version constraints:**
- Packages with caret (^) vs tilde (~) vs exact versions
- Packages that are significantly outdated
- Packages with known breaking changes in newer versions
- Peer dependency requirements

### 3) Configuration & environment (make it safe to operate)
Find how config is loaded (env files, vite.config, import.meta.env):
- list required env vars and defaults (table)
- document config precedence
- document any "dangerous" settings (debug flags, API URLs that could point to wrong environment)
- identify any `example.env` or template patterns; if missing, note it

### 4) State management deep dive
Inspect `./bw-app/src/state` and related code:
- **Architecture**: what library (Overmind, Redux, Zustand, etc.)
- **Module pattern**: how state is organized into domains
- **Data flow**: actions → mutations → state → derived
- **Effects/side effects**: how external calls are made
- **Subscriptions**: real-time data handling (WebSocket, GraphQL subscriptions)
- list all state modules with their purpose (table)
- document the base Module class pattern if present

### 5) GraphQL integration
Inspect GraphQL-related files:
- **Client setup**: how GraphQL client is initialized
- **Code generation**: codegen config, generated types location
- **Query/mutation patterns**: where `.graphql` files live, naming conventions
- **Subscription handling**: WebSocket setup, reconnection logic
- how to add a new query/mutation (step-by-step)
- how to regenerate types

### 6) Routing structure
Inspect `./bw-app/src/routes` and navigation:
- **Router library**: which router, version
- **Route configuration**: how routes are defined (declarative vs config objects)
- **Layout hierarchy**: nested layouts, outlet patterns
- **Protected routes**: auth guards, role-based routing
- **Overlays/drawers**: modal routing patterns if present
- document the route tree (table or diagram)

### 7) Auth integration (only if present)
If auth exists, document:
- **Auth provider**: Supertokens, Auth0, custom, etc.
- **Session handling**: how tokens are stored, refreshed
- **Protected routes**: how unauthorized access is handled
- **User state**: where current user info lives in state
- how to test auth locally

### 8) Component architecture
Inspect `./bw-app/src/components` and `./bw-app/src/screens`:
- **UI framework**: Mantine, MUI, Chakra, Tailwind, etc.
- **Component hierarchy**: screens vs components vs layouts
- **Naming conventions**: file naming, component naming
- **Shared components**: reusable UI primitives location
- **Domain components**: feature-specific components organization
- key component categories (table with examples)

### 9) Theming & styling
Inspect theme configuration:
- **Theme system**: CSS-in-JS, CSS modules, SCSS, etc.
- **Theme configuration**: colors, typography, spacing
- **Custom fonts**: how fonts are loaded
- **Responsive design**: breakpoints, mobile considerations
- how to modify the theme

### 10) Tooling (developer ergonomics)
Inspect `./bw-app/tools` and root scripts:
- **Module generator**: what it generates, how to use it
- **Code generation**: GraphQL codegen, other generators
- **Linting/formatting**: ESLint, Prettier config
- **TypeScript**: tsconfig setup, strict mode settings
- common developer commands (table)

### 11) Synthesize into "how the system works"
Produce:
- an architecture explanation (components + data flows)
- "render lifecycle" narrative (from route match → data fetch → render → user interaction → state update → re-render)
- key invariants/assumptions

### 12) Discover repeating patterns (critical for maintainability)
Systematically scan the codebase to identify **repeating structures** that developers must follow when adding new code. This creates a "pattern catalog" that serves as a template reference.

**What to look for:**

| Category | What to Find | How to Identify |
|----------|--------------|-----------------|
| **State modules** | Overmind module structure | Files matching `src/state/*/index.ts` — look at exports, actions, state shape |
| **GraphQL files** | Query/mutation/subscription patterns | Files matching `*.graphql` — fragment definitions, operation naming |
| **Module types** | Auto-generated module code | Files matching `*.module.ts` — generated action patterns |
| **Screens** | Page-level components | Files in `src/screens/**/` — layout usage, data fetching, routing |
| **List screens** | Collection/table views | Files ending in `s.tsx` (plural) — filtering, pagination, table setup |
| **Detail screens** | Single-item views | Files without `s.tsx` suffix — item loading, tabs, actions |
| **Overlay screens** | Drawer/modal views | Files ending in `Overlay.tsx` — drawer wrapper patterns |
| **Layouts** | Wrapper components | Files matching `*Layout.tsx` — data loading, subscriptions, outlet |
| **Actions** | CRUD action components | Files matching `*Actions.tsx` — form drawers, create/edit patterns |
| **Schemas** | Form definitions | Files matching `*Schemas.tsx` — FormSchema structure, validation |
| **Views** | Detail view components | Files matching `*View.tsx` — data display, field rendering |
| **Breadcrumbs** | Navigation helpers | Files matching `*Breadcrumb.tsx` — dynamic breadcrumb patterns |
| **Tabs** | Tab navigation | Files matching `*Tabs.tsx` — tab configuration patterns |
| **Forms** | Form rendering | Form component usage — Formik integration, field rendering |
| **Tables** | Data tables | DataTable usage — column definitions, sorting, pagination |
| **Routes** | Route definitions | Route config objects — nested routes, breadcrumb integration |
| **Hooks** | Custom React hooks | Files matching `use*.ts` — reusable logic patterns |

**Pattern discovery process:**
1. **List all instances** of each pattern type (e.g., all `*Layout.tsx` files)
2. **Compare structure** across 3+ instances to identify the common template
3. **Note variations** — are there sub-patterns? (e.g., "list screen" vs "detail screen")
4. **Extract the template** — what's the minimal boilerplate to create a new one?
5. **Document naming conventions** — file names, component names, export patterns
6. **Note anti-patterns** — common mistakes or inconsistencies found

**For each discovered pattern, document:**
- **Pattern name** (descriptive, action-oriented: "Adding a new state module")
- **Where it lives** (directory path, file naming convention)
- **Required structure** (imports, hooks, component structure, exports)
- **Example** (link to a canonical example in the codebase)
- **Variations** (when to use which variant)
- **Checklist** (steps to create a new instance of this pattern)

## Required content templates (use these structures)

### `docs/frontend/README.md`
- What this frontend is and does (2–4 bullets)
- Quickstart (copy/paste commands)
- Key URLs/ports (dev server)
- Where to look first in code
- Common workflows (add screen, add state module, add GraphQL operation)

### `docs/frontend/architecture.md`
- High-level architecture diagram (ASCII or description)
- Component hierarchy explanation
- Data flow explanation
- Key technologies and their roles

### `docs/frontend/state-management.md`
- State library and version
- Module index table: Module | Purpose | Key Actions | Location
- State initialization flow
- How to add a new module
- Derived state patterns
- Effects and side effects

### `docs/frontend/routing.md`
- Router library and version
- Route tree (table or nested list)
- Layout component hierarchy
- Protected route handling
- Overlay/drawer routing
- How to add a new route

### `docs/frontend/graphql.md`
- Client configuration
- Codegen setup and commands
- Fragment patterns
- Query/mutation/subscription conventions
- How to add a new operation

### `docs/frontend/components.md`
- Component organization
- Screen vs component distinction
- UI framework and key components
- Form system
- Table system
- How to add a new component

### `docs/frontend/patterns.md`
Structure the patterns doc as a **developer playbook** — when someone asks "how do I add X?", they should find the answer here.

**Required sections:**
- **Pattern index** (table at top: Pattern Name | Category | Canonical Example | When to Use)
- **Per-pattern sections** with this structure:

```markdown
## Pattern: [Name] (e.g., "Overmind State Module")

**Category:** [State | Components | Screens | Routes | GraphQL | Forms | etc.]

**When to use:** [1-2 sentences describing the use case]

**Where it lives:** `path/to/pattern/`

**File naming:** `<name>/index.ts`, `<name>/actions.ts`, etc.

**Canonical example:** `bw-app/src/state/bookings/`

### Structure

[Code block showing the template/skeleton with comments explaining each part]

### Checklist: Adding a new [pattern]

1. Create folder at `src/state/<name>/`
2. Add GraphQL file `<name>.graphql`...
3. Run codegen...
4. [etc.]

### Variations

- **Variant A:** [when to use, how it differs]
- **Variant B:** [when to use, how it differs]

### Anti-patterns (avoid)

- [Common mistake and why it's wrong]
```

**Categories to cover (if found in codebase):**
1. **State module patterns** — full module, minimal module, filtered module
2. **GraphQL patterns** — fragments, queries, mutations, subscriptions
3. **Screen patterns** — list screens, detail screens, overlay screens
4. **Layout patterns** — data loading layouts, subscription layouts
5. **Component patterns** — actions, schemas, views, breadcrumbs, tabs
6. **Form patterns** — form schemas, form drawers, custom fields
7. **Table patterns** — column definitions, sorting, pagination, filtering
8. **Route patterns** — nested routes, protected routes, overlay routes
9. **Hook patterns** — data fetching, subscriptions, filtering
10. **State machine patterns** — XState machines, React integration
11. **Styling patterns** — theme usage, styled components, CSS modules

### `docs/frontend/tooling.md`
- Module generator usage and options
- GraphQL codegen commands
- Lint/format commands
- TypeScript configuration
- Common developer workflows

### `docs/frontend/dependencies.md`
**Required structure:**

```markdown
# Frontend Dependencies — `bw-app`

## Overview
- Total production dependencies: [count]
- Total dev dependencies: [count]
- Last updated: [date]
- Node version requirement: [if specified]

## Production Dependencies

### Core Framework
| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| react | ^19.1.0 | UI framework | [npm](https://npmjs.com/package/react) · [docs](https://react.dev) |
| react-dom | ^19.1.0 | React DOM renderer | [npm](https://npmjs.com/package/react-dom) · [docs](https://react.dev) |

### UI Framework
| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| @mantine/core | ^8.3.4 | Component library | [npm](https://npmjs.com/package/@mantine/core) · [docs](https://mantine.dev) |
| ... | ... | ... | ... |

### State Management
[same table format]

### Routing
[same table format]

### GraphQL
[same table format]

### Authentication
[same table format]

### Forms & Validation
[same table format]

### Date/Time
[same table format]

### File Handling
[same table format]

### Utilities
[same table format]

## Dev Dependencies

### Build Tools
| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| vite | ^6.3.5 | Build tool & dev server | [npm](https://npmjs.com/package/vite) · [docs](https://vite.dev) |
| ... | ... | ... | ... |

### TypeScript
[same table format]

### Code Generation
[same table format]

### Linting & Formatting
[same table format]

### Type Definitions
[same table format]

### Release Tools
[same table format]

## Version Notes

### Breaking Change Warnings
- [Package X]: Version Y has breaking changes, we're on Z because...
- [Package X]: Requires peer dependency Y at version Z

### Update Recommendations
- [Package X]: Safe to update to Y (tested)
- [Package X]: Do NOT update past Y (breaks feature Z)

### Deprecated Packages
- [Package X]: Deprecated, consider migrating to Y
```

**Requirements for each dependency entry:**
1. **Package name**: exact as in package.json
2. **Version**: exact version string from package.json (including ^, ~, or exact)
3. **Purpose**: 1-2 sentences explaining why this package is used in THIS project
4. **npm link**: `https://www.npmjs.com/package/<name>` (always include)
5. **docs link**: Official documentation URL (include if available, mark as "N/A" if none exists)

**Do NOT skip any dependencies** — every single package in package.json must be documented.

### `docs/frontend/glossary.md`
- Key terms and their definitions
- Abbreviations used in the codebase
- Technology-specific terminology

## Writing rules
- Prefer **tables** for reference data (env vars, routes, state modules, component index).
- Prefer **step-by-step** lists for procedures.
- Call out important caveats with "**Note:** ..." and "**Warning:** ...".
- If you find inconsistencies, document them and propose a cleanup (short "Future improvements" section per file).

## Definition of done (checklist)
- `docs/frontend/README.md` contains a true quickstart that matches the repo.
- Every discovered state module has its **purpose, key actions, and location** documented.
- Every discovered config key/env var is either documented or explicitly listed as *unknown*.
- Architecture docs include component hierarchy and data flow explanation.
- Routing docs include complete route tree with layout hierarchy.
- GraphQL docs include how to add new operations and regenerate types.
- **Patterns doc includes at least 8 discovered patterns** with:
  - Pattern index table at the top
  - Each pattern has: category, where it lives, file naming, canonical example, structure template
  - Each pattern has a checklist for "how to add a new one"
  - Variations documented where applicable
- Patterns were discovered by **analyzing 3+ instances** of each type (not invented or assumed).
- The docs contain **no vague claims** (e.g. "uses Mantine") without evidence (file/path, package.json, or import statements).
- Tooling docs include the module generator with usage examples.
- **Dependencies doc includes EVERY package from package.json** with:
  - Exact version from package.json
  - Purpose in this specific project
  - npm link for every package
  - Official documentation link (where available)
  - Organized by logical category (UI, State, GraphQL, Build, etc.)
  - Version notes for any packages with known constraints or update warnings
