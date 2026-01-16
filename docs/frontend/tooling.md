# Tooling — Developer Tools

> **See [Code Generation](./codegen.md)** for the complete schema-driven development workflow. This document covers tool usage; codegen.md explains the full pipeline from backend to frontend.

---

## Module Generator

The module generator creates scaffolding for new state modules and UI components.

### Location

```
tools/
├── generate-module.mjs    # Main generator script
└── templates/
    ├── state/             # State module templates
    │   ├── __name__s.graphql
    │   ├── __name__s.module.ts
    │   ├── actions.ts
    │   ├── index.ts
    │   └── init.ts
    └── ui/                # UI component templates
        ├── components/
        │   ├── __prefix____alias__PascalCase__Actions.tsx
        │   ├── __prefix____alias__PascalCase__Breadcrumb.tsx
        │   ├── __prefix____alias__PascalCase__Layout.tsx
        │   ├── __prefix____alias__PascalCase__Schemas.tsx
        │   └── __prefix____alias__PascalCase__Tabs.tsx
        ├── screens/
        │   ├── __prefix____alias__PascalCase__.tsx
        │   └── __prefix____alias__PascalCase__s.tsx
        └── views/
            ├── __prefix____alias__PascalCase__View.tsx
            └── __prefix____alias__PascalCase__ViewSchema.ts
```

### Usage

```bash
yarn generate:module
```

### Interactive Prompts

```
? Generate Module, UI, or Both (Both, Module, Ui, View)
? Singular Module Name (e.g., "booking")
? Singular Module Alias (optional)
? GQL File (for View mode - existing GraphQL file)
? Path For Screens (e.g., "superadmin")
? Path For Components (e.g., "superadmin")
? Singular Module Prefix (PascalCase, e.g., "SuperAdmin")
```

### Modes

| Mode | Description | Generated Files |
|------|-------------|-----------------|
| **Module** | State module only | `src/state/[name]s/` files |
| **UI** | UI components only | `src/screens/` and `src/components/` files |
| **Both** | State + UI | All files |
| **View** | View components only | View and ViewSchema files |

> **View mode is powerful:** It generates a complete, functional detail view with **zero manual UI coding**. The ViewSchema is auto-generated from your GraphQL fragment, and the View component dynamically renders it. See [View Schemas](./view-schemas.md).

> **The `Path` and `Prefix` options are critical for the UI hierarchy pattern.** See [UI Hierarchy](./ui-hierarchy.md) for how to create scoped variations like `SuperAdminVenueBooking*` (booking UI under a venue) vs `SuperAdminBooking*` (top-level booking UI).

### Example: Creating a "product" module

```bash
yarn generate:module

# Prompts:
? Generate Module, UI, or Both: Both
? Singular Module Name: product
? Singular Module Alias: (leave empty)
? Path For Screens: superadmin
? Path For Components: superadmin
? Singular Module Prefix: SuperAdmin
```

**Generated files:**

```
src/state/products/
├── index.ts
├── init.ts
├── actions.ts
├── products.graphql
└── products.module.ts (after codegen)

src/screens/superadmin/products/
├── SuperAdminProducts.tsx
└── SuperAdminProduct.tsx

src/components/superadmin/products/
├── SuperAdminProductActions.tsx
├── SuperAdminProductBreadcrumb.tsx
├── SuperAdminProductLayout.tsx
├── SuperAdminProductSchemas.tsx
└── SuperAdminProductTabs.tsx
```

### Post-Generation Steps

1. **Customize the GraphQL fragment** in `products.graphql` with needed fields and relations
2. **Run codegen**: `yarn generate:gql` — this generates types AND CRUD actions
3. **Customize FormSchemas** in `*Schemas.tsx` — set field types, validation, and grid layout
4. **Export module** in `src/state/index.ts`
5. **Add routes** in `src/routes/SuperAdminRoutes.tsx`
6. **Add menu item** if needed

> **The generated `*Actions.tsx` and `*Schemas.tsx` files provide code-generative CRUD forms** — see [Form Schemas](./form-schemas.md) for customization options.
>
> **See [Code Generation](./codegen.md)** for the complete workflow including backend setup.

---

## GraphQL Code Generation

**This is the most important tool in the project.** It generates TypeScript types, operations, and complete CRUD actions from the Hasura GraphQL schema.

> **See [Code Generation](./codegen.md)** for comprehensive documentation on what gets generated and how to use it.

### Command

```bash
yarn generate:gql
```

### Prerequisites

- Hasura running at `http://localhost:8080`
- GraphQL files in `src/state/**/*.graphql`

### What It Generates

| File | Contents |
|------|----------|
| `graphql.schema.json` | Introspected schema (used by module generator) |
| `src/state/gql/_types.ts` | All TypeScript types (fragments, queries, mutations, enums) |
| `src/state/gql/_operations.ts` | Query/mutation/subscription documents |
| `src/state/[module]/[module].module.ts` | **Complete CRUD actions** (getItems, createItem, subscribeToItems, etc.) |
| `src/state/enums.ts` | Enum value arrays for dropdowns |

### Custom Codegen Plugins

```
codegen/
├── plugin.cjs        # Operations export (queries, mutations, subscriptions)
├── module-plugin.cjs # Per-module CRUD actions generator
└── enum.cjs          # Enum arrays generator
```

### Important Notes

- **Never edit `.module.ts` files** — they are regenerated on every run
- Put custom actions in `actions.ts` instead
- Run after any backend schema change
- Run after modifying any `.graphql` file

---

## Overmind DevTools

Visual debugging tool for Overmind state.

### Command

```bash
yarn devtool
```

### Features

- State tree visualization
- Action history
- Time-travel debugging
- State mutation tracking

### Configuration

DevTools enabled in `main.tsx`:

```typescript
const overmind = createOvermind(AppStateConfig, {
    devtools: true
})
```

---

## ESLint

Code linting with TypeScript and React rules.

### Command

```bash
yarn lint
```

### Configuration

```javascript
// eslint.config.js
export default tseslint.config(
    { ignores: ['dist'] },
    {
        extends: [js.configs.recommended, ...tseslint.configs.recommended],
        files: ['**/*.{ts,tsx}'],
        plugins: {
            'react-hooks': reactHooks,
            'react-refresh': reactRefresh,
        },
        rules: {
            ...reactHooks.configs.recommended.rules,
            'react-refresh/only-export-components': ['warn', { allowConstantExport: true }],
        },
    }
)
```

---

## TypeScript

### Configuration Files

| File | Purpose |
|------|---------|
| `tsconfig.json` | Base config |
| `tsconfig.app.json` | App-specific config |
| `tsconfig.node.json` | Node scripts config |

### Key Settings

```json
{
    "compilerOptions": {
        "strict": true,
        "baseUrl": ".",
        "paths": {
            "src/*": ["src/*"]
        }
    }
}
```

### Type Checking

```bash
# Included in build
yarn build  # Runs tsc -b && vite build
```

---

## Vite

Build tool and dev server.

### Commands

| Command | Description |
|---------|-------------|
| `yarn dev` | Start dev server with HMR |
| `yarn build` | Production build |
| `yarn preview` | Preview production build |

### Features

- Fast Hot Module Replacement (HMR)
- Path aliases (`src/*`)
- HTTPS dev server with custom certificates

---

## Release-It

Release management and versioning.

### Configuration

```json
// package.json
{
    "release-it": {
        "github": {
            "release": true,
            "changelog": "git log --pretty=format:\"* %s (%h)\" ${from}...${to}"
        },
        "npm": false,
        "plugins": {
            "@release-it/bumper": {
                "out": ["README.md", "package.json"]
            }
        }
    }
}
```

---

## Common Developer Workflows

### Start Development

```bash
cd bw-app
yarn install
cp example.env .env
yarn dev
```

### Add New Entity (Full Stack)

> **See [Code Generation](./codegen.md)** for the complete workflow including backend setup.

```bash
# 1. (Backend) Create Hasura migration and metadata

# 2. Generate module
yarn generate:module
# Select: Both
# Name: entity

# 3. Customize the .graphql fragment with needed fields/relations

# 4. Generate types AND actions
yarn generate:gql

# 5. Export module in src/state/index.ts

# 6. Add routes in SuperAdminRoutes.tsx

# 7. Test in browser
yarn dev
```

### Update GraphQL Types

```bash
# After modifying .graphql files
yarn generate:gql
```

### Check for Lint Errors

```bash
yarn lint
```

### Build for Production

```bash
yarn build
yarn preview  # Test locally
```

---

## File Watchers

### Recommended VS Code Extensions

- ESLint
- TypeScript Vue Plugin (Volar)
- GraphQL (for syntax highlighting)

### Auto-Save with Format

```json
// .vscode/settings.json
{
    "editor.formatOnSave": true,
    "editor.codeActionsOnSave": {
        "source.fixAll.eslint": true
    }
}
```

---

## Troubleshooting

### "Cannot find module" errors

1. Check path alias in `tsconfig.json`
2. Restart TypeScript server
3. Run `yarn install`

### GraphQL codegen fails

1. Ensure Hasura is running
2. Check `graphql.codegen.yml` schema URL
3. Verify admin secret in config

### Dev server won't start

1. Check SSL certificates exist in `./dev/`
2. Verify `.env` file exists
3. Check port 5173 is available

### Hot reload not working

1. Check for syntax errors
2. Restart Vite dev server
3. Clear browser cache
