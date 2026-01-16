# Code Generation — Schema-Driven Development

## Overview

**This project is built on a schema-driven development workflow.** The frontend is designed to automatically generate most boilerplate code from the Hasura GraphQL schema. Understanding this workflow is essential for productive development.

### The Development Pipeline

```
┌─────────────────────────────────────────────────────────────────────────┐
│                           BACKEND                                        │
│  1. Create Hasura migration (SQL schema)                                │
│  2. Create/update Hasura metadata (permissions, relationships)          │
│  3. Apply migrations: hasura migrate apply                              │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│              INITIAL SCHEMA INTROSPECTION (yarn generate:gql)            │
│  Creates graphql.schema.json for module generator to read               │
│  (Run once after backend schema changes before generating new modules)  │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                   MODULE GENERATOR (yarn generate:module)                │
│  Reads graphql.schema.json to understand table structure                │
│  Scaffolds new state modules and UI components:                         │
│    ├── [module].graphql         (fragment + CRUD operations) ◄── KEY!   │
│    ├── State module (init.ts, index.ts, actions.ts)                     │
│    ├── UI screens (List, Detail, Overlay)                               │
│    └── UI components (Layout, Actions, Schemas, View, Tabs)             │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                     GRAPHQL CODEGEN (yarn generate:gql)                  │
│  Reads .graphql files created by module generator                       │
│  Generates TypeScript from fragments and operations:                    │
│    ├── src/state/gql/_types.ts  (TypeScript types for fragments)        │
│    ├── src/state/gql/_operations.ts (query/mutation/subscription docs)  │
│    ├── src/state/[module]/[module].module.ts (CRUD actions)             │
│    └── src/state/enums.ts       (enum type arrays)                      │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                         DEVELOPMENT                                      │
│  - Customize GraphQL fragment fields in .graphql files                  │
│  - Re-run yarn generate:gql after .graphql changes                      │
│  - Add custom actions to actions.ts (not the generated .module.ts)      │
│  - Customize UI components for specific needs                           │
│  - Add routes to SuperAdminRoutes.tsx                                   │
└─────────────────────────────────────────────────────────────────────────┘
```

**Key insight:** The `.graphql` files are the **source of truth** for what types and actions get generated. The module generator creates them, then GraphQL codegen reads them.

---

## Command Reference

| Command | Purpose | When to Run |
|---------|---------|-------------|
| `yarn generate:module` | Scaffold new state module and/or UI components (creates `.graphql` files) | **First** — when adding a new domain entity |
| `yarn generate:gql` | Generate TypeScript types and module actions from `.graphql` files | **After** `generate:module`, or after modifying `.graphql` files |

### Typical Workflow

```bash
# 1. After backend schema changes, update schema.json
yarn generate:gql

# 2. Scaffold new module (creates .graphql file)
yarn generate:module

# 3. Generate types and actions from the new .graphql file
yarn generate:gql

# 4. Customize the .graphql fragment, then regenerate
yarn generate:gql
```

---

## Step 1: Module Generator (`yarn generate:module`)

> **Run this first** when creating a new entity. It creates the `.graphql` file that GraphQL codegen needs.

See [Part 2: Module Generator Details](#part-2-module-generator-details) for full documentation.

---

## Step 2: GraphQL Codegen (`yarn generate:gql`)

### What It Does

The GraphQL codegen:
1. Introspects the Hasura schema (creates `graphql.schema.json`)
2. Reads your `.graphql` files (created by module generator)
3. Generates TypeScript types, operations, and module actions

### Prerequisites

```bash
# Hasura must be running at localhost:8080
# The hasura admin secret must be 'hasura' (configured in graphql.codegen.yml)
```

### Configuration

```yaml
# graphql.codegen.yml
overwrite: true
schema:
  - "http://localhost:8080/v1/graphql":
      headers:
        x-hasura-admin-secret: hasura
documents: "src/state/**/*.graphql"

generates:
  # 1. Schema introspection (for module generator)
  ./graphql.schema.json:
    plugins:
      - "introspection"

  # 2. TypeScript types (fragments, queries, mutations, enums)
  ./src/state/gql/_types.ts:
    plugins:
      - typescript 
      - typescript-operations
    config:
      skipTypename: true

  # 3. Operation documents (gql`` tagged templates)
  ./src/state/gql/_operations.ts:
    plugins:
      - ./codegen/plugin.cjs
    config: 
      importOperationTypesFrom: "./_types"

  # 4. Per-module CRUD actions (*.module.ts files)
  src/state:    
    preset: near-operation-file
    presetConfig:
      baseTypesPath: gql/_types
      extension: .module.ts
    plugins:
      - ./codegen/module-plugin.cjs

  # 5. Enum arrays for dropdowns/selects
  ./src/state/enums.ts:
    plugins:
      - ./codegen/enum.cjs
    config:
      importFrom: src/state/gql/_types
```

### Generated Files

#### `graphql.schema.json`

Full GraphQL schema introspection. Used by:
- The module generator (`yarn generate:module`)
- IDE GraphQL plugins for autocomplete

#### `src/state/gql/_types.ts`

All TypeScript types derived from the schema:

```typescript
// Fragment types (data shapes)
export type BookingFragment = {
    id: string;
    status: Booking_Status_Enum;
    date: string;
    venue?: { name: string; ... } | null;
    talent?: { name: string; ... } | null;
    // ...all fields from your fragment
}

// Query/Mutation result types
export type GetBookingsQuery = {
    meta: { aggregate: { count: number } | null };
    items: BookingFragment[];
}

// Query/Mutation variable types
export type GetBookingsQueryVariables = {
    limit?: number;
    offset?: number;
    order_by?: Bookings_Order_By[];
    where?: Bookings_Bool_Exp;
}

// Hasura enums
export enum Booking_Status_Enum {
    Draft = 'draft',
    Offered = 'offered',
    Accepted = 'accepted',
    Completed = 'completed',
    Cancelled = 'cancelled',
    // ...
}

// Input types for mutations
export type Bookings_Insert_Input = {
    id?: string;
    status?: Booking_Status_Enum;
    date?: string;
    venue_id?: string;
    // ...
}

export type Bookings_Set_Input = {
    status?: Booking_Status_Enum;
    date?: string;
    // ...
}
```

#### `src/state/gql/_operations.ts`

Exports query/mutation/subscription documents organized by type:

```typescript
export const queries = {
    GetAreas,
    GetArea,
    GetBookings,
    GetBooking,
    GetUsers,
    GetUser,
    // ...all queries from .graphql files
};

export const mutations = {
    CreateArea,
    UpdateArea,
    DeleteArea,
    CreateBooking,
    UpdateBooking,
    DeleteBooking,
    // ...all mutations
};

export const subscriptions = {
    SyncGetAreasMeta,
    SyncGetAreas,
    SyncGetArea,
    SyncGetBookingsMeta,
    SyncGetBookings,
    SyncGetBooking,
    // ...all subscriptions
};
```

#### `src/state/[module]/[module].module.ts`

**This is the most powerful generated file.** For each `.graphql` file, it generates a complete set of CRUD actions:

```typescript
// src/state/bookings/bookings.module.ts (GENERATED - DO NOT EDIT)

export const state = Module;

// ===== QUERY ACTIONS =====
export const getItems: AsyncAction<...>      // Paginated list fetch
export const getAllItems: AsyncAction<...>   // Fetch all (no pagination)
export const getItem: AsyncAction<...>       // Fetch single by ID
export const loadItem: AsyncAction<...>      // Fetch and set as currentItem
export const getMoreItems: AsyncAction<...>  // Load next page

// ===== MUTATION ACTIONS =====
export const createItem: AsyncAction<...>    // Create new
export const updateItem: AsyncAction<...>    // Update by ID
export const deleteItem: AsyncAction<...>    // Delete by ID

// ===== SUBSCRIPTION ACTIONS =====
export const subscribeToItems: Action<...>      // Start list subscription
export const unsubscribeFromItems: Action<...>  // Stop list subscription
export const subscribeToItem: Action<...>       // Start single item subscription
export const unsubscribeFromItem: Action<...>   // Stop single item subscription
export const syncGetItems: Action<...>          // Raw subscription setup
export const syncGetItem: Action<...>           // Raw single subscription
export const syncGetItemsMeta: Action<...>      // Count subscription
export const onItemsData: Action<...>           // Data handler
export const onItemData: Action<...>            // Single data handler
export const onItemsMeta: Action<...>           // Count handler

// ===== STATE MANAGEMENT =====
export const selectItem: Action<...>      // Set currentItemId
export const deselectItem: Action<...>    // Clear currentItemId
export const resetState: Action           // Reset items and errors
export const resetMeta: Action            // Reset pagination
export const resetModule: AsyncAction     // Full reset
export const setMeta: Action<...>         // Update pagination

export const actions = {
    getItems, getAllItems, getItem, loadItem, createItem, updateItem,
    deleteItem, subscribeToItems, unsubscribeFromItems, ...
};
```

#### `src/state/enums.ts`

Exports enum values as arrays (useful for select dropdowns):

```typescript
export const BOOKING_STATUS_ENUM: Booking_Status_Enum[] = [
    Booking_Status_Enum.Accepted,
    Booking_Status_Enum.Cancelled,
    Booking_Status_Enum.Completed,
    Booking_Status_Enum.Declined,
    Booking_Status_Enum.Draft,
    Booking_Status_Enum.Offered,
    // ...
];

export const USER_ROLES_ENUM: User_Roles_Enum[] = [
    User_Roles_Enum.Administrator,
    User_Roles_Enum.Guest,
    User_Roles_Enum.Superadmin,
    User_Roles_Enum.User,
];
```

### Custom Codegen Plugins

The project has three custom codegen plugins in `bw-app/codegen/`:

| Plugin | Output | Purpose |
|--------|--------|---------|
| `plugin.cjs` | `_operations.ts` | Generates typed gql`` documents for overmind-graphql |
| `module-plugin.cjs` | `*.module.ts` | Generates CRUD actions from GraphQL operations |
| `enum.cjs` | `enums.ts` | Generates enum value arrays for UI dropdowns |

### How Module Generation Works

The `module-plugin.cjs` plugin analyzes your `.graphql` file and generates actions based on operation naming conventions:

| GraphQL Operation | Generated Action | What It Does |
|-------------------|------------------|--------------|
| `query getBookings(...)` | `getItems()` | Paginated list query |
| `query getBooking($id: uuid!)` | `getItem()`, `loadItem()` | Single item query |
| `mutation createBooking(...)` | `createItem()` | Insert mutation |
| `mutation updateBooking(...)` | `updateItem()` | Update mutation |
| `mutation deleteBooking(...)` | `deleteItem()` | Delete mutation |
| `subscription syncGetBookings(...)` | `syncGetItems()`, `subscribeToItems()` | List subscription |
| `subscription syncGetBookingsMeta(...)` | `syncGetItemsMeta()` | Count subscription |
| `subscription syncGetBooking($id: ...)` | `syncGetItem()`, `subscribeToItem()` | Single subscription |

---

## Part 2: Module Generator Details

### What It Does

Interactive CLI that scaffolds new state modules and/or UI components from templates. **This is the starting point** when creating a new entity — it generates the `.graphql` file that GraphQL codegen reads.

### Running the Generator

```bash
yarn generate:module
```

### Generator Prompts

```
? Generate Module, UI, or Both (Use arrow keys)
❯ Both      # State module + UI screens/components
  Module    # State module only
  Ui        # UI screens/components only
  View      # View components only (uses existing GraphQL)

? Singular Module Name: booking

? Singular Module Alias: (leave empty to use module name)

? Path For Screens: superadmin

? Path For Components: superadmin

? Singular Module Prefix (PascalCase): SuperAdmin
```

> **The `Path` and `Prefix` are critical for the UI hierarchy.** See [UI Hierarchy](./ui-hierarchy.md) for how these create role-based and context-scoped UI variations.

### Generated File Structure

#### Mode: "Module" or "Both"

Creates state module in `src/state/[module]s/`:

```
src/state/bookings/
├── index.ts              # Module export (merges generated + custom actions)
├── init.ts               # Module initialization with defaults
├── actions.ts            # Custom actions (empty, you fill in)
├── bookings.graphql      # GraphQL operations (fragment + CRUD)
└── bookings.module.ts    # GENERATED by codegen (do not edit)
```

#### Mode: "UI" or "Both"

Creates screens in `src/screens/[path]/[module]s/`:

```
src/screens/superadmin/bookings/
├── SuperAdminBookings.tsx    # List screen
└── SuperAdminBooking.tsx     # Detail screen
```

Creates components in `src/components/[path]/[module]s/`:

```
src/components/superadmin/bookings/
├── SuperAdminBookingLayout.tsx      # Data loading wrapper
├── SuperAdminBookingActions.tsx     # Create/Edit drawer actions
├── SuperAdminBookingSchemas.tsx     # Form field definitions
├── SuperAdminBookingTabs.tsx        # Tab navigation
└── SuperAdminBookingBreadcrumb.tsx  # Dynamic breadcrumb
```

> **See [Form Schemas](./form-schemas.md)** for complete documentation on FormSchema structure, field types, and customization. The Actions and Schemas files work together to provide **code-generative CRUD forms** with zero manual form coding.

#### Mode: "View"

Generates view components using existing GraphQL fragment.

**Why use this?** View mode creates a **complete, functional detail view with zero manual UI coding**. The generator reads your GraphQL fragment, extracts all fields and relations, and creates a ViewSchema that the View component dynamically renders. You get a properly-formatted detail page automatically.

```
src/components/superadmin/bookings/
├── SuperAdminBookingView.tsx        # Detail view component (dynamically renders schema)
└── SuperAdminBookingViewSchema.ts   # View field configuration (generated from fragment)
```

> **See [View Schemas](./view-schemas.md)** for complete documentation on ViewSchema structure, value types, and customization.

### Template Files

Templates live in `bw-app/tools/templates/`:

```
tools/templates/
├── state/
│   ├── index.ts              # Module export
│   ├── init.ts               # Module initialization
│   ├── actions.ts            # Custom actions placeholder
│   └── __name__s.graphql     # GraphQL operations template
└── ui/
    ├── screens/
    │   ├── __prefix____alias__PascalCase__s.tsx   # List screen
    │   └── __prefix____alias__PascalCase__.tsx    # Detail screen
    ├── components/
    │   ├── __prefix____alias__PascalCase__Layout.tsx
    │   ├── __prefix____alias__PascalCase__Actions.tsx
    │   ├── __prefix____alias__PascalCase__Schemas.tsx
    │   ├── __prefix____alias__PascalCase__Tabs.tsx
    │   └── __prefix____alias__PascalCase__Breadcrumb.tsx
    └── views/
        ├── __prefix____alias__PascalCase__View.tsx
        └── __prefix____alias__PascalCase__ViewSchema.ts
```

### GraphQL Template

The generated `.graphql` file follows Hasura conventions:

```graphql
# Generated: src/state/bookings/bookings.graphql

fragment Booking on bookings {
  id
  # ... fields from database introspection
}

query getBookings(
  $distinct_on: [bookings_select_column!]
  $limit: Int
  $offset: Int
  $order_by: [bookings_order_by!]
  $where: bookings_bool_exp
) {
  meta: bookings_aggregate(where: $where) {
    aggregate { count }
  }
  items: bookings(...) {
    ...Booking
  }
}

query getBooking($id: uuid!) {
  item: bookings_by_pk(id: $id) {
    ...Booking
  }
}

mutation createBooking($object: bookings_insert_input!) {
  item: insert_bookings_one(object: $object) { id }
}

mutation updateBooking($id: uuid!, $_set: bookings_set_input!) {
  item: update_bookings_by_pk(pk_columns: { id: $id }, _set: $_set) {
    ...Booking
  }
}

mutation deleteBooking($id: uuid!) {
  item: delete_bookings_by_pk(id: $id) { id }
}

subscription syncGetBookingsMeta($where: bookings_bool_exp) {
  meta: bookings_aggregate(where: $where) {
    aggregate { count }
  }
}

subscription syncGetBookings(...) {
  items: bookings(...) { ...Booking }
}

subscription syncGetBooking($id: uuid!) {
  item: bookings_by_pk(id: $id) { ...Booking }
}
```

---

## Complete Workflow: Adding a New Entity

### Step 1: Backend — Create Migration and Metadata

```bash
cd bw-api/data

# Create migration
hasura migrate create create_widgets_table --up-sql "
CREATE TABLE public.widgets (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL REFERENCES tenants(id),
    name text NOT NULL,
    status text NOT NULL DEFAULT 'active',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid REFERENCES users(id),
    updated_by uuid REFERENCES users(id)
);
"

# Apply migration
hasura migrate apply

# Track table and set up permissions in Hasura console
# Add relationships, enum table if needed
hasura metadata apply
```

### Step 2: Frontend — Generate Module

```bash
cd bw-app

yarn generate:module
# Select: Both
# Singular Module Name: widget
# Path For Screens: superadmin
# Path For Components: superadmin
# Prefix: SuperAdmin
```

### Step 3: Frontend — Customize GraphQL Fragment

Edit `src/state/widgets/widgets.graphql`:

```graphql
fragment Widget on widgets {
  id
  tenant_id
  name
  status
  created_at
  updated_at
  # Add relations
  tenant {
    id
    name
  }
  widget_status {
    value
    display
  }
}
```

### Step 4: Frontend — Run Codegen

```bash
yarn generate:gql
```

This generates:
- Types in `_types.ts`
- Operations in `_operations.ts`
- CRUD actions in `widgets.module.ts`

### Step 5: Frontend — Register Module

Add to `src/state/index.ts`:

```typescript
import * as widgets from 'src/state/widgets'

export const AppModules = {
    // ...existing
    widgets,
}
```

### Step 6: Frontend — Add Routes

Add to `src/routes/SuperAdminRoutes.tsx`:

```typescript
{
    path: "widgets",
    element: <Portal />,
    breadcrumb: "Widgets",
    children: [
        { index: true, element: <SuperAdminWidgets /> },
        {
            path: ":widgetId",
            element: <SuperAdminWidgetLayout />,
            children: [
                { index: true, element: <SuperAdminWidget />, breadcrumb: SuperAdminWidgetBreadCrumb }
            ]
        }
    ]
}
```

### Step 7: Frontend — Customize as Needed

- Edit form schemas in `SuperAdminWidgetSchemas.tsx`
- Add custom actions to `src/state/widgets/actions.ts`
- Customize view schema in `SuperAdminWidgetViewSchema.ts`

---

## Key Principles

### 1. Never Edit Generated Files

Files ending in `.module.ts` are regenerated on every `yarn generate:gql`. Put custom code in:
- `actions.ts` — custom Overmind actions
- The module `index.ts` merges generated + custom actions

### 2. Fragment Defines Your Data Shape

The GraphQL fragment determines:
- What data is fetched
- What types are generated
- What fields appear in `_types.ts`

Always start by customizing the fragment in your `.graphql` file.

### 3. Naming Conventions Matter

The module plugin generates actions based on operation names:
- `get[Module]s` → `getItems`
- `get[Module]` → `getItem`
- `create[Module]` → `createItem`
- etc.

Follow the naming pattern for automatic action generation.

### 4. Run Codegen After Backend Changes

Any time you:
- Add a new table
- Add/modify columns
- Add relationships
- Change permissions

Run `yarn generate:gql` to update frontend types.

### 5. The Module Generator Reads the Schema

The module generator (`yarn generate:module`) uses `graphql.schema.json` to:
- Introspect table fields
- Generate form schemas with correct types
- Create view schemas with field labels

---

## Troubleshooting

### "Cannot find module '_types'"

Run `yarn generate:gql` — types haven't been generated yet.

### "Connection refused" on codegen

Hasura isn't running at `localhost:8080`. Start the backend stack:

```bash
cd bw-api/docker
docker compose up -d
```

### Generated types are stale

The schema may have changed. Run:

```bash
yarn generate:gql
```

### Module actions not working

Check that:
1. GraphQL operations follow naming conventions
2. Fragment includes the fields you need
3. Module is exported in `src/state/index.ts`

### Form fields don't match schema

After changing the fragment, regenerate:

```bash
yarn generate:gql
yarn generate:module  # Select "View" mode
```
