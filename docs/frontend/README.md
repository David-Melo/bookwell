# Frontend Documentation — `bw-app`

## Overview

**Rockwell Frontend** (`bw-app`) is a React-based booking/scheduling application built with:

- **React 19** + **TypeScript** + **Vite** for the core framework and build tooling
- **Mantine UI** for component library and theming
- **Overmind** for global state management with GraphQL integration
- **XState** for complex state machines (booking status workflows)
- **React Router v7** for routing with overlay/drawer patterns
- **Supertokens** for authentication

The app is a multi-tenant scheduling platform with role-based access control. It communicates with a Hasura GraphQL backend for data operations.

---

## Quickstart

### Prerequisites

- Node.js 18+ (recommended: 20+)
- Yarn package manager
- Local SSL certificates (for HTTPS dev server)
- Running backend stack (Hasura + API)

### Installation

```bash
cd bw-app

# Install dependencies
yarn install

# Copy environment template
cp example.env .env

# Start development server
yarn dev
```

### Development URLs

| Service | URL |
|---------|-----|
| **Dev Server** | `https://app.rockwellapp.com:5173` |
| **GraphQL API** | `https://api.rockwellapp.com/v1/graphql` |
| **Auth API** | `https://ops.rockwellapp.com` |

> **Note**: The dev server requires local SSL certificates in `./dev/` directory. See `vite.config.ts` for certificate paths.

### Available Scripts

| Command | Description |
|---------|-------------|
| `yarn dev` | Start Vite dev server with HMR |
| `yarn build` | TypeScript compile + Vite production build |
| `yarn preview` | Preview production build locally |
| `yarn lint` | Run ESLint |
| `yarn generate:gql` | Regenerate GraphQL types from schema |
| `yarn generate:module` | Generate new state/UI module scaffolding |
| `yarn devtool` | Open Overmind devtools |

---

## Key URLs and Ports

| Environment | Host | Port | Protocol |
|-------------|------|------|----------|
| Development | `app.rockwellapp.com` | 5173 | HTTPS |
| Production | Vercel deployment | 443 | HTTPS |

---

## Repository Structure

```
bw-app/
├── src/
│   ├── main.tsx           # Application entry point
│   ├── App.tsx            # Root component with providers
│   ├── components/        # Reusable UI components
│   │   ├── bookings/      # Booking-specific components
│   │   ├── calendar/      # Calendar system
│   │   ├── forms/         # Form components & fields
│   │   ├── global/        # App-wide components (Loader)
│   │   ├── navigation/    # Nav wrapper, breadcrumbs
│   │   ├── scaffold/      # Layout primitives
│   │   ├── superadmin/    # Admin-specific components
│   │   └── ui/            # Generic UI components
│   ├── machines/          # XState state machines
│   ├── routes/            # Route configurations
│   ├── screens/           # Page-level components
│   │   ├── global/        # Shared screens (NotFound)
│   │   ├── guest/         # Unauthenticated screens
│   │   └── superadmin/    # Admin screens
│   ├── state/             # Overmind state modules
│   │   ├── app/           # Core app state
│   │   ├── gql/           # GraphQL client & types
│   │   └── [module]/      # Feature modules
│   ├── theme/             # Mantine theme & styles
│   └── utils/             # Utility functions
├── tools/                 # Code generation tools
├── codegen/               # GraphQL codegen plugins
├── public/                # Static assets
└── dev/                   # Dev SSL certificates
```

---

## Where to Look First

| Task | Location |
|------|----------|
| **Add a new screen** | `src/screens/` + `src/routes/` |
| **Add a new state module** | `src/state/` + run `yarn generate:module` |
| **Add a new GraphQL operation** | `src/state/[module]/[module].graphql` |
| **Modify theme/styling** | `src/theme/theme.ts` + `src/theme/scss/` |
| **Add a new component** | `src/components/` |
| **Modify routing** | `src/routes/SuperAdminRoutes.tsx` |
| **Work with forms** | `src/components/forms/` + `*Schemas.tsx` files |

---

## Common Workflows

> **Important**: This project uses schema-driven development. See **[Code Generation](./codegen.md)** for the complete workflow.

### Add a new entity (full workflow)

1. **Backend**: Create Hasura migration and metadata
2. **Frontend**: Run `yarn generate:module` → select "Both"
3. **Frontend**: Customize the `.graphql` fragment
4. **Frontend**: Run `yarn generate:gql` to generate types and actions
5. **Frontend**: Export module in `src/state/index.ts`
6. **Frontend**: Add routes to `SuperAdminRoutes.tsx`

### Add a new state module

1. Run `yarn generate:module` and select "Module" or "Both"
2. Enter singular module name (e.g., "booking")
3. Customize the generated `.graphql` fragment with needed fields/relations
4. Run `yarn generate:gql` to generate types and CRUD actions
5. Add module export to `src/state/index.ts`

### Add a new screen

1. Run `yarn generate:module` and select "Ui" or "Both"
2. Enter module name, prefix (e.g., "SuperAdmin"), and paths
3. Generated screens appear in `src/screens/[path]/`
4. Add route to `src/routes/SuperAdminRoutes.tsx`

### Add a new GraphQL operation

1. Add query/mutation/subscription to `src/state/[module]/[module].graphql`
2. Run `yarn generate:gql`
3. Use generated operations via `effects.gql.queries.*` or `effects.gql.mutations.*`

### Modify the theme

1. Edit `src/theme/theme.ts` for Mantine theme overrides
2. Edit `src/theme/scss/` for global SCSS styles
3. Custom fonts are in `src/theme/fonts/`

---

## Documentation Index

| Document | Description |
|----------|-------------|
| **[Code Generation](./codegen.md)** | **START HERE** — Schema-driven development workflow |
| **[UI Hierarchy](./ui-hierarchy.md)** | Role-based scoping and context inheritance |
| [Architecture](./architecture.md) | System architecture and data flows |
| [State Management](./state-management.md) | Overmind state patterns |
| [Routing](./routing.md) | Route configuration and navigation |
| [GraphQL](./graphql.md) | GraphQL client and operations |
| [Auth](./auth.md) | Supertokens authentication |
| [Components](./components.md) | Component organization and UI framework |
| [Form Schemas](./form-schemas.md) | Dynamic CRUD form generation |
| [View Schemas](./view-schemas.md) | Read-only detail display configuration |
| [Patterns](./patterns.md) | Code patterns and conventions |
| [Utilities](./utils.md) | Utility functions reference |
| [Config & Environment](./config-and-env.md) | Environment variables |
| [Tooling](./tooling.md) | Development tools |
| [Dependencies](./dependencies.md) | Complete dependency documentation |
| [State Machines](./state-machines.md) | XState machine patterns |
| [Glossary](./glossary.md) | Terminology definitions |

---

## Key Technologies Quick Reference

| Technology | Version | Purpose |
|------------|---------|---------|
| React | ^19.1.0 | UI framework |
| TypeScript | ~5.8.3 | Type safety |
| Vite | ^6.3.5 | Build tool & dev server |
| Mantine | ^8.3.4 | UI component library |
| Overmind | ^28.0.4 | State management |
| XState | ^5.23.0 | State machines |
| React Router | ^7.6.0 | Client-side routing |
| GraphQL | ^15.8.0 | API query language |
| Supertokens | ^0.49.1 | Authentication |
