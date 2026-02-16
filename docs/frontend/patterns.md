# Code Patterns — Developer Playbook

> **Start with [Code Generation](./codegen.md)** — This project uses schema-driven development. Most code in these patterns is auto-generated from the Hasura schema. Understanding the codegen workflow is essential before using these patterns.
>
> **See also**: [UI Hierarchy](./ui-hierarchy.md) — Component naming follows a hierarchical pattern (`[Prefix][Context...][Entity][Type]`) that enables role-based scoping and context inheritance.

## Pattern Index

| Pattern Name | Category | Canonical Example | When to Use |
|--------------|----------|-------------------|-------------|
| [State Module](#pattern-state-module) | State | `src/state/bookings/` | Adding new domain data |
| [GraphQL File](#pattern-graphql-file) | GraphQL | `src/state/bookings/bookings.graphql` | New queries/mutations |
| [Module Init](#pattern-module-init) | State | `src/state/bookings/init.ts` | Configure module defaults |
| [List Screen](#pattern-list-screen) | Screens | `src/screens/superadmin/bookings/SuperAdminBookings.tsx` | Collection/table views |
| [Detail Screen](#pattern-detail-screen) | Screens | `src/screens/superadmin/bookings/SuperAdminBooking.tsx` | Single-item views |
| [Overlay Screen](#pattern-overlay-screen) | Screens | `src/screens/superadmin/bookings/SuperAdminBookingOverlay.tsx` | Drawer/modal views |
| [Entity Layout](#pattern-entity-layout) | Components | `src/components/superadmin/bookings/SuperAdminBookingLayout.tsx` | Data loading wrappers |
| [Actions Component](#pattern-actions-component) | Components | `src/components/superadmin/bookings/SuperAdminBookingActions.tsx` | CRUD form drawers |
| [Form Schema](#pattern-form-schema) | Components | `src/components/superadmin/bookings/SuperAdminBookingSchemas.tsx` | Form field definitions |
| [View Component](#pattern-view-component) | Components | `src/components/superadmin/bookings/SuperAdminBookingView.tsx` | Detail data display |
| [View Schema](#pattern-view-schema) | Components | `src/components/superadmin/bookings/SuperAdminBookingViewSchema.ts` | View field config |
| [Breadcrumb](#pattern-breadcrumb) | Components | `src/components/superadmin/bookings/SuperAdminBookingBreadcrumb.tsx` | Dynamic breadcrumbs |
| [Tabs Component](#pattern-tabs-component) | Components | `src/components/superadmin/bookings/SuperAdminBookingTabs.tsx` | Tab navigation |
| [Route Configuration](#pattern-route-configuration) | Routes | `src/routes/SuperAdminRoutes.tsx` | Route definitions |
| [Filter Hook](#pattern-filter-hook) | Hooks | In list screens | List filtering |

---

## Pattern: State Module

**Category:** State

**When to use:** Adding a new domain/entity to the application (e.g., users, venues, bookings)

**Where it lives:** `src/state/[module]s/`

**File naming:**
- `index.ts` - Module export
- `init.ts` - Module initialization
- `actions.ts` - Custom actions
- `[module]s.graphql` - GraphQL operations
- `[module]s.module.ts` - Generated code

**Canonical example:** `src/state/bookings/`

### Structure

```typescript
// src/state/[module]s/index.ts
import { state, actions as base_actions } from "./[module]s.module"
import * as additional_actions from "./actions"

const actions = { ...base_actions, ...additional_actions }

export { state, actions }
```

```typescript
// src/state/[module]s/init.ts
import { Module } from "src/state/Module"
import * as Types from "src/state/gql/_types"

export const [Module]Module = new Module<
    Types.[Module]Fragment,
    Types.Get[Module]sQueryVariables,
    Types.[Module]s_Insert_Input
>({
    orderBy: { 'created_at': 'desc' }
})
```

```typescript
// src/state/[module]s/actions.ts
import { Action, AsyncAction } from 'src/state/_types'

export const customAction: AsyncAction<InputType, OutputType> = async (
    { state, effects, actions },
    payload
) => {
    // Implementation
}
```

### Checklist: Adding a new state module

> **See [Code Generation](./codegen.md)** for the complete workflow including backend setup.

1. Run `yarn generate:module` → Select "Module" or "Both"
2. Enter singular module name (e.g., `booking`)
3. Customize the generated `.graphql` fragment with needed fields/relations
4. Run `yarn generate:gql` — generates types AND CRUD actions
5. Add custom actions to `actions.ts` if needed (never edit `.module.ts`)
6. Export module in `src/state/index.ts`:
   ```typescript
   import * as newModule from 'src/state/newModules'
   export const AppModules = { ...existing, newModule }
   ```

---

## Pattern: GraphQL File

**Category:** GraphQL

**When to use:** Defining data queries, mutations, and subscriptions for a module

**Where it lives:** `src/state/[module]s/[module]s.graphql`

**Canonical example:** `src/state/bookings/bookings.graphql`

### Structure

```graphql
# 1. Fragment - defines the data shape
fragment [Module] on [table_name] {
  id
  created_at
  updated_at
  # ... fields
  relation_name {
    # ... nested fields
  }
}

# 2. List query with pagination
query get[Module]s(
  $limit: Int
  $offset: Int
  $order_by: [[table]_order_by!]
  $where: [table]_bool_exp
) {
  meta: [table]_aggregate(where: $where) {
    aggregate { count }
  }
  items: [table](limit: $limit, offset: $offset, order_by: $order_by, where: $where) {
    ...[Module]
  }
}

# 3. Single item query
query get[Module]($id: uuid!) {
  item: [table]_by_pk(id: $id) {
    ...[Module]
  }
}

# 4. Mutations
mutation create[Module]($object: [table]_insert_input!) {
  item: insert_[table]_one(object: $object) {
    id
  }
}

mutation update[Module]($id: uuid!, $_set: [table]_set_input!) {
  item: update_[table]_by_pk(pk_columns: { id: $id }, _set: $_set) {
    ...[Module]
  }
}

mutation delete[Module]($id: uuid!) {
  item: delete_[table]_by_pk(id: $id) {
    id
  }
}

# 5. Subscriptions
subscription syncGet[Module]s(
  $limit: Int
  $offset: Int
  $order_by: [[table]_order_by!]
  $where: [table]_bool_exp
) {
  items: [table](limit: $limit, offset: $offset, order_by: $order_by, where: $where) {
    ...[Module]
  }
}

subscription syncGet[Module]($id: uuid!) {
  item: [table]_by_pk(id: $id) {
    ...[Module]
  }
}
```

### Checklist: Adding a new GraphQL operation

1. Add operation to `[module]s.graphql` following naming conventions (see [codegen.md](./codegen.md))
2. Run `yarn generate:gql` — generates types, operations, AND module actions
3. Use generated actions directly: `actions.module.getItems(...)` or effects: `effects.gql.queries.OperationName(...)`

---

## Pattern: List Screen

**Category:** Screens

**When to use:** Displaying a collection of items with filtering, pagination, and table/card views

**Where it lives:** `src/screens/[path]/[Prefix][Module]s.tsx`

**Canonical example:** `src/screens/superadmin/bookings/SuperAdminBookings.tsx`

### Structure

```typescript
export function [Prefix][Module]s() {
    const navigate = useNavigate()
    const location = useLocation()
    
    // State
    const { itemsList, errors, meta, loading, loadingMore } = useAppState().modules
    const { subscribeToItems, unsubscribeFromItems, getMoreItems, setMeta } = useActions().modules
    const { view } = useAppState().ui
    
    // Filters
    const { filters, filterParams } = usePageFilters<FilterType, ItemType>({
        baseFilters: [],
        clickFilters: [],
        searchFilterFields: ['name', 'email'],
        clickFilterField: 'status',
        clickFilterValues: {
            active: { label: 'Active', filter: [{ status: { _eq: 'active' } }] },
        }
    })
    
    // Subscription lifecycle
    React.useEffect(() => {
        subscribeToItems(filters)
        return () => unsubscribeFromItems()
    }, [filters, meta.limit, meta.offset])
    
    // Column definitions
    const columnHelper = createColumnHelper<ItemFragment>()
    const columns = React.useMemo(() => [
        columnHelper.accessor('id', { header: 'ID' }),
        // ... more columns
    ], [])
    
    // Handlers
    const handleSelect = (id: string) => {
        navigate(`/path/${id}`, { state: { drawerFrom: location } })
    }
    
    return (
        <PageLayout header={<PageHeader title="Items" renderAction={<CreateAction />} />}>
            <PageFilters options={filterParams} />
            <ModuleErrors errors={errors} />
            {view === 'list' ? (
                <DataTable columns={columns} data={itemsList} onSelectItem={handleSelect} ... />
            ) : (
                <CardGrid items={itemsList} />
            )}
        </PageLayout>
    )
}
```

### Checklist: Adding a new list screen

1. Create file at `src/screens/[path]/[Prefix][Module]s.tsx`
2. Set up state subscription with filters
3. Define table columns
4. Implement handlers for selection
5. Add route in `SuperAdminRoutes.tsx`

---

## Pattern: Detail Screen

**Category:** Screens

**When to use:** Displaying a single item with tabs and detailed views

**Where it lives:** `src/screens/[path]/[Prefix][Module].tsx`

**Canonical example:** `src/screens/superadmin/bookings/SuperAdminBooking.tsx`

### Structure

```typescript
export function [Prefix][Module]() {
    const { currentItem } = useAppState().modules
    
    return (
        <PageLayout
            header={
                <PageHeader
                    title={currentItem?.name}
                    renderAction={
                        <Group>
                            <Edit[Module]Action />
                        </Group>
                    }
                />
            }
        >
            <[Prefix][Module]Tabs />
            <[Prefix][Module]View />
        </PageLayout>
    )
}
```

---

## Pattern: Overlay Screen

**Category:** Screens

**When to use:** Displaying detail view in a drawer overlay

**Where it lives:** `src/screens/[path]/[Prefix][Module]Overlay.tsx`

**Canonical example:** `src/screens/superadmin/bookings/SuperAdminBookingOverlay.tsx`

### Structure

```typescript
export function [Prefix][Module]Overlay() {
    const { currentItem } = useAppState().modules
    
    return (
        <DrawerPageLayout
            header={
                <DrawerPageHeader
                    title={currentItem?.name}
                    renderAction={<Edit[Module]Action />}
                />
            }
        >
            <[Prefix][Module]Tabs overlay={true} />
            <[Prefix][Module]View />
        </DrawerPageLayout>
    )
}
```

---

## Pattern: Entity Layout

**Category:** Components

**When to use:** Wrapping detail routes to handle data loading and subscription lifecycle

**Where it lives:** `src/components/[path]/[module]s/[Prefix][Module]Layout.tsx`

**Canonical example:** `src/components/superadmin/bookings/SuperAdminBookingLayout.tsx`

### Structure

```typescript
export function [Prefix][Module]Layout() {
    const { [module]Id } = useParams()
    const { loading, currentItem, errors } = useAppState().modules
    const { subscribeToItem, unsubscribeFromItem } = useActions().modules

    React.useEffect(() => {
        subscribeToItem({ id: [module]Id })
        return () => unsubscribeFromItem()
    }, [[module]Id])

    if (loading) return <Loader />
    if (!currentItem) return <Loader />

    return (
        <React.Fragment>
            <ModuleErrors errors={errors} />
            <Outlet />
        </React.Fragment>
    )
}
```

---

## Pattern: Actions Component

**Category:** Components

**When to use:** CRUD action buttons that open form drawers

**Where it lives:** `src/components/[path]/[module]s/[Prefix][Module]Actions.tsx`

**Canonical example:** `src/components/superadmin/bookings/SuperAdminBookingActions.tsx`

### Structure

```typescript
// Create drawer component
export const Create[Prefix][Module]Drawer: React.FC<{onClose(): void}> = ({ onClose }) => {
    const { createItem, updateItem, deleteItem } = useActions().modules
    const { loading, errors } = useAppState().modules
    
    return (
        <FormDrawer<FormType, ModelType, IdType>
            formSchema={[Module]CreateSchema}
            createAction={createItem}
            updateAction={updateItem}
            deleteAction={deleteItem}
            isLoading={loading}
            errors={errors}
            initialData={initialState}
            onClose={onClose}
        />
    )
}

// Create action button
export const Create[Prefix][Module]Action = () => (
    <PageDrawerAction
        title='Add [Module]'
        action={Create[Prefix][Module]Drawer}
        icon={Icons.add}
    />
)

// Edit action button
export const Edit[Prefix][Module]Action = () => (
    <PageDrawerAction
        title='Edit [Module]'
        action={Update[Prefix][Module]Drawer}
        icon={Icons.edit}
    />
)
```

---

## Pattern: Form Schema

> **See [Form Schemas](./form-schemas.md)** for complete documentation including field types, validation, multi-step forms, and customization.

**Category:** Components

**Rationale:** FormSchemas enable **code-generative CRUD forms** — define a config object and `FormDrawer` + `FieldRenderer` dynamically render validated forms. No manual form JSX coding.

**When to use:** Defining form fields for create/update operations

**Where it lives:** `src/components/[path]/[module]s/[Prefix][Module]Schemas.tsx`

**Canonical example:** `src/components/superadmin/bookings/SuperAdminBookingSchemas.tsx`

### Structure

```typescript
export type [Prefix][Module]CreateFragment = Omit<[Module]Fragment, 'id' | 'created_at' | ...>

export const [Prefix][Module]CreateSchema: FormSchema<[Prefix][Module]CreateFragment> = {
    id: "[module]",
    title: "[Module]",
    groups: {
        default: { label: 'Details' },
        advanced: { label: 'Advanced' }
    },
    fields: {
        name: {
            group: 'default',
            label: "Name",
            type: "text",
            grid: 12,
            validation: {
                required: { value: true, message: '{field} is required' }
            }
        },
        status: {
            group: 'default',
            label: "Status",
            type: "[module]-status-enum",
            grid: 6,
            validation: {
                required: { value: true, message: '{field} is required' }
            }
        },
        // ... more fields
    }
}
```

---

## Pattern: View Component

**Category:** Components

**When to use:** Displaying detail data in a structured format

**Where it lives:** `src/components/[path]/[module]s/[Prefix][Module]View.tsx`

**Canonical example:** `src/components/superadmin/bookings/SuperAdminBookingView.tsx`

### Structure

```typescript
export function [Prefix][Module]View() {
    const { currentItem } = useAppState().modules

    if (!currentItem) return null

    return (
        <Stack gap="sm">
            <Divider label={<Box ml={5}>[Module] Overview</Box>} />
            
            <Paper shadow="xs" withBorder p="sm">
                <SimpleGrid cols={5} spacing="xs">
                    {ViewSchema.enums.map((item) => (
                        <ObjectCardItem key={item.field} label={item.label} ... />
                    ))}
                    {ViewSchema.fields.map(({ label, field, type }) => (
                        <ObjectCardItem key={field} label={label} value={currentItem[field]} type={type} />
                    ))}
                </SimpleGrid>
            </Paper>
            
            {/* Relation sections */}
            {typedEntries(ViewSchema.relations).map(([relKey, relSchema]) => (
                <Paper key={relKey} ...>
                    {/* Relation fields */}
                </Paper>
            ))}
        </Stack>
    )
}
```

---

## Pattern: View Schema

> **See [View Schemas](./view-schemas.md)** for complete documentation including value types, enum handling, and customization options.

**Category:** Components

**Rationale:** ViewSchemas enable **code-generative detail views** — define a config object and the View component dynamically renders it. No manual JSX coding for basic views.

**When to use:** Configuring which fields to display in detail views

**Where it lives:** `src/components/[path]/[module]s/[Prefix][Module]ViewSchema.ts`

**Canonical example:** `src/components/superadmin/bookings/SuperAdminBookingViewSchema.ts`

### Structure

```typescript
export const [Prefix][Module]ViewSchema: ViewSchemaType<[Module]Fragment> = {
    enums: [
        { label: "Status", field: "module_status", relation_field: "display", type: "badge" }
    ],
    fields: [
        { label: "Name", field: "name", type: "text" },
        { label: "Date", field: "date", type: "date" },
        { label: "Created At", field: "created_at", type: "datetime" },
    ],
    relations: {
        relation_name: {
            relation: "relation_name",
            label: "Related Entity",
            fields: [
                { label: "Name", field: "name", type: "text" },
            ]
        }
    }
}
```

---

## Pattern: Breadcrumb

**Category:** Components

**When to use:** Dynamic breadcrumb text based on current item

**Where it lives:** `src/components/[path]/[module]s/[Prefix][Module]Breadcrumb.tsx`

**Canonical example:** `src/components/superadmin/bookings/SuperAdminBookingBreadcrumb.tsx`

### Structure

```typescript
import { BreadcrumbComponentProps } from 'use-react-router-breadcrumbs'

export function [Prefix][Module]BreadCrumb({}: BreadcrumbComponentProps) {
    const { currentItem } = useAppState().modules
    
    if (!currentItem) return <span>[Module]</span>
    
    return <span>{currentItem.name}</span>
}
```

---

## Pattern: Tabs Component

**Category:** Components

**When to use:** Tab navigation within detail views

**Where it lives:** `src/components/[path]/[module]s/[Prefix][Module]Tabs.tsx`

**Canonical example:** `src/components/superadmin/bookings/SuperAdminBookingTabs.tsx`

### Structure

```typescript
export function [Prefix][Module]Tabs({ overlay = false }: { overlay?: boolean }) {
    const { currentItemId } = useAppState().modules

    return (
        <NavTabs
            overlay={overlay}
            parentId={currentItemId}
            urlRoot='/[modules]'
            tabs={{
                details: { label: 'Overview', icon: 'home', route: '' },
                subpage: { label: 'Subpage', icon: 'icon', route: 'subpage' }
            }}
        />
    )
}
```

---

## Pattern: Route Configuration

**Category:** Routes

**When to use:** Adding routes for new screens

**Where it lives:** `src/routes/SuperAdminRoutes.tsx`

**Canonical example:** Bookings routes in `SuperAdminRoutes.tsx`

### Structure

```typescript
{
    path: "[modules]",
    element: <Portal />,
    breadcrumb: "[Modules]",
    children: [
        { index: true, element: <[Prefix][Module]s /> },
        {
            path: ":[module]Id",
            element: <[Prefix][Module]Layout />,
            children: [
                { index: true, element: <[Prefix][Module] />, breadcrumb: [Prefix][Module]BreadCrumb },
                { path: "subpage", element: <[Prefix][Module]Subpage />, breadcrumb: 'Subpage' }
            ]
        }
    ]
}

// Overlay routes
{
    path: "/[modules]/:[module]Id",
    element: <RouteDrawer />,
    children: [
        {
            element: <[Prefix][Module]Layout />,
            children: [
                { index: true, element: <[Prefix][Module]Overlay /> },
                { path: "subpage", element: <[Prefix][Module]SubpageOverlay /> }
            ]
        }
    ]
}
```

---

## Pattern: Filter Hook

**Category:** Hooks

**When to use:** List filtering with click tabs and search

**Where it lives:** Used inline in list screens

**Canonical example:** `usePageFilters` usage in `SuperAdminBookings.tsx`

### Structure

```typescript
const { filters, filterParams } = usePageFilters<FilterType, ItemType>({
    baseFilters: [],                              // Always applied
    clickFilters: [],                             // Default click filter
    searchFilterFields: ['name', 'email'],        // Searchable scalar fields
    searchFilterRelations: {                      // Searchable relation fields
        venue: ['name', 'address']
    },
    clickFilterField: 'status',                   // URL param name
    clickFilterValues: {                          // Click filter options
        active: { label: 'Active', filter: [{ status: { _eq: 'active' } }] },
        inactive: { label: 'Inactive', filter: [{ status: { _eq: 'inactive' } }] },
    },
    clickFilterDefault: 'active',                 // Default selection
})

// Use filters in subscription
React.useEffect(() => {
    subscribeToItems(filters)
    return () => unsubscribeFromItems()
}, [filters, ...])

// Render filter UI
<PageFilters options={filterParams} />
```

---

## Anti-Patterns to Avoid

### State

- **Don't** access state directly without hooks
- **Don't** mutate state outside of actions
- **Don't** forget to unsubscribe in useEffect cleanup

### Components

- **Don't** put business logic in components (use actions)
- **Don't** inline large form schemas (use separate files)
- **Don't** skip the Layout wrapper for detail routes

### GraphQL

- **Don't** manually type GraphQL responses (use codegen)
- **Don't** hardcode filter values (use generated enums from `src/state/enums.ts`)
- **Don't** forget to run `yarn generate:gql` after GraphQL changes
- **Don't** edit `.module.ts` files (they are regenerated — use `actions.ts` for custom code)

### Routing

- **Don't** forget `drawerFrom` state for overlay navigation
- **Don't** skip breadcrumb configuration
- **Don't** nest routes too deeply without layouts
