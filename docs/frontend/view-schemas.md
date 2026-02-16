# View & ViewSchema — Read-Only Detail Display

## Overview

**ViewSchemas** provide a declarative, type-safe way to display entity details in read-only views. They complement **FormSchemas** (used for editing) by defining how data should be rendered for viewing.

### Why ViewSchemas?

> **The core rationale:** ViewSchemas enable **code-generative, zero-manual-coding detail views**. Instead of writing custom JSX for every entity's detail page, you define a configuration object and the View component dynamically renders it.

**Benefits:**

| Without ViewSchemas | With ViewSchemas |
|---------------------|------------------|
| Write custom JSX for each entity | Define a config object |
| Manually format dates, currencies, etc. | Automatic type-based formatting |
| Copy/paste code between entities | Generate from GraphQL fragment |
| Inconsistent styling across views | Consistent rendering everywhere |
| Update UI code when fields change | Update config, re-render automatically |

**How it works:**

```
┌─────────────────────────────────────────────────────────────────────────┐
│                     CODE-GENERATIVE VIEW PATTERN                        │
│                                                                         │
│   1. Run `yarn generate:module` with "View" mode                       │
│   2. Generator reads your GraphQL fragment                             │
│   3. Generator creates ViewSchema with all fields + relations          │
│   4. View component dynamically renders the schema                     │
│                                                                         │
│   Result: Complete detail view with ZERO manual UI coding              │
└─────────────────────────────────────────────────────────────────────────┘
```

This means you can add a new entity to the system and have a fully-functional, properly-formatted detail view **without writing any display logic** — just customize the generated schema if needed.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          DATA DISPLAY PATTERNS                          │
│                                                                         │
│   FormSchema    →  For creating/editing data (forms, inputs)           │
│   ViewSchema    →  For displaying data (read-only, formatted)          │
│                                                                         │
│   Both are driven by the GraphQL fragment and typed against it         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## Core Components

### Files

| File | Purpose |
|------|---------|
| `*ViewSchema.ts` | Configuration object defining fields, enums, and relations to display |
| `*View.tsx` | React component that renders the schema |
| `ObjectCard.tsx` | UI component for rendering individual field items |
| `Value.tsx` | Formatting component that handles type-specific display |

### File Locations

```
src/components/
├── superadmin/
│   ├── bookings/
│   │   ├── SuperAdminBookingView.tsx          # View component
│   │   └── SuperAdminBookingViewSchema.ts     # View configuration
│   └── venues/
│       ├── SuperAdminVenueView.tsx
│       └── SuperAdminVenueViewSchema.ts
├── scaffold/
│   └── Value.tsx                              # Type-specific formatters
└── ui/
    └── ObjectCard.tsx                         # Field item display component
```

---

## ViewSchema Structure

### Type Definition

```typescript
// src/state/_types.ts

export type ViewValueType =
    | "text" | "number" | "boolean" | "date" | "datetime" | "time"
    | "enum" | "json" | "currency" | "email" | "phone" | "url" 
    | "badge" | "rrule" | "multi-select";

export type ViewSchemaType<T> = {
    enums: ViewEnumItem<T>[];           // Enum/status fields (badges)
    fields: ViewSchemaFieldItem<T>[];   // Scalar fields
    relations: {                         // Related entity data
        [K in RelKeys<T>]?: {
            relation: K;
            label: string;
            fields: ViewSchemaFieldItem<NonNullable<T[K]>>[];
        }
    };
};
```

### Schema Example

```typescript
// src/components/superadmin/bookings/SuperAdminBookingViewSchema.ts

import * as Types from "src/state/_types"
import * as GQL from "src/state/gql/_types"

export const SuperAdminBookingViewSchema: Types.ViewSchemaType<GQL.BookingFragment> = {
    // 1. Enum fields — displayed as badges at the top
    enums: [
        {
            label: "Status",
            field: "booking_status",      // Relation to enum table
            relation_field: "display",    // Field within the enum relation
            type: "badge"
        }
    ],
    
    // 2. Scalar fields — main entity data
    fields: [
        { label: "Date", field: "date", type: "date" },
        { label: "Event Start Time", field: "event_start_time", type: "time" },
        { label: "Event End Time", field: "event_end_time", type: "time" },
        { label: "Notes", field: "notes", type: "text" },
        { label: "Rate", field: "rate", type: "number" },
        { label: "Created At", field: "created_at", type: "datetime" },
        { label: "Recurring", field: "recurring", type: "boolean" },
    ],
    
    // 3. Relations — related entity sections
    relations: {
        venue: {
            relation: "venue",
            label: "Venue",
            fields: [
                { label: "Name", field: "name", type: "text" },
                { label: "City", field: "city", type: "text" },
                { label: "Phone", field: "phone", type: "text" },
            ]
        },
        talent: {
            relation: "talent",
            label: "Talent",
            fields: [
                { label: "First Name", field: "first_name", type: "text" },
                { label: "Last Name", field: "last_name", type: "text" },
                { label: "Email", field: "email", type: "text" },
            ]
        }
    }
}
```

---

## View Component

### Dynamic Rendering — No Hardcoded Fields

The View component **dynamically renders** whatever is in the schema — it has **no hardcoded field references**. This is the key to the code-generative pattern:

```typescript
// The View component doesn't know about specific fields like "date" or "venue"
// It just iterates over the schema and renders whatever it finds:

schema.enums.map(...)      // Render all enums
schema.fields.map(...)     // Render all fields  
schema.relations.map(...)  // Render all relations
```

**This means:**
- Add a field to the schema → it appears in the UI automatically
- Remove a field from the schema → it disappears from the UI
- Change a field's type → formatting updates automatically
- No JSX changes needed when the data model changes

### Implementation

```typescript
// src/components/superadmin/bookings/SuperAdminBookingView.tsx

import { SuperAdminBookingViewSchema } from "./SuperAdminBookingViewSchema";
import { ObjectCardItem } from "src/components/ui/ObjectCard";
import { typedEntries } from "src/state/_types";

export function SuperAdminBookingView() {
    const { currentItem } = useAppState().bookings;
    
    if (!currentItem) return null;

    return (
        <Stack gap="sm">
            {/* Section: Entity Overview */}
            <Divider label="Booking Overview" />
            
            <Paper shadow="xs" withBorder p="sm">
                <SimpleGrid cols={5} spacing="xs">
                    
                    {/* Enum badges (status, type, etc.) */}
                    {SuperAdminBookingViewSchema.enums.map((item) => {
                        const value = "relation_field" in item
                            ? currentItem[item.field]?.[item.relation_field]
                            : currentItem[item.field];
                        return (
                            <ObjectCardItem 
                                key={item.field} 
                                label={item.label} 
                                value={value} 
                                type={item.type} 
                            />
                        )
                    })}

                    {/* Scalar fields */}
                    {SuperAdminBookingViewSchema.fields.map(({ label, field, type }) => (
                        <ObjectCardItem 
                            key={field} 
                            label={label} 
                            value={currentItem[field]} 
                            type={type} 
                        />
                    ))}
                    
                </SimpleGrid>
            </Paper>

            {/* Relation sections */}
            {typedEntries(SuperAdminBookingViewSchema.relations).map(([relKey, relSchema]) => {
                const rel = currentItem[relKey];
                if (!rel || !relSchema) return null;

                return (
                    <React.Fragment key={String(relKey)}>
                        <Divider label={relSchema.label} />
                        <Paper shadow="xs" withBorder p="sm">
                            <SimpleGrid cols={5} spacing="xs">
                                {relSchema.fields.map(({ label, field, type }) => (
                                    <ObjectCardItem 
                                        key={label} 
                                        label={label} 
                                        value={rel[field]} 
                                        type={type} 
                                    />
                                ))}
                            </SimpleGrid>
                        </Paper>
                    </React.Fragment>
                );
            })}
        </Stack>
    );
}
```

---

## Value Types & Formatting

The `Value` component handles type-specific formatting:

```typescript
// src/components/scaffold/Value.tsx

export function Value({ type, value, format }: ValueProps) {
    if (value == null || value === "") return '-';

    switch (type) {
        case "boolean":    return value ? "Yes" : "No";
        case "number":     return Number(value).toLocaleString();
        case "currency":   return new Intl.NumberFormat(undefined, {
                              style: "currency", currency: "USD"
                           }).format(Number(value));
        case "date":       return dayjs(value).format(format || "MMM D, YYYY");
        case "datetime":   return dayjs(value).format(format || "MMM D, YYYY h:mm A");
        case "time":       return dayjs(value, ["HH:mm:ss","HH:mm"]).format("h:mm A");
        case "rrule":      return capitalizeWords(prettyRecurrence(value));
        case "multi-select": return value.split(',').join(', ');
        default:           return String(value);
    }
}
```

### Available Value Types

| Type | Output Example | Use Case |
|------|----------------|----------|
| `text` | `"John Doe"` | Plain text |
| `number` | `"1,234"` | Formatted numbers |
| `boolean` | `"Yes"` / `"No"` | Boolean flags |
| `date` | `"Jan 15, 2026"` | Date without time |
| `datetime` | `"Jan 15, 2026 3:30 PM"` | Date with time |
| `time` | `"3:30 PM"` | Time only |
| `currency` | `"$1,234.56"` | Money amounts |
| `email` | `"user@example.com"` | Email addresses |
| `phone` | `"+1 (555) 123-4567"` | Phone numbers |
| `url` | Link text | URLs |
| `badge` | Colored badge | Enum status values |
| `rrule` | `"Weekly on Monday"` | Recurrence rules |
| `multi-select` | `"Rock, Jazz, Blues"` | Comma-separated arrays |
| `json` | Formatted JSON | JSON objects |

---

## Enum Fields

Enums are handled specially because they often come from related "status" tables (e.g., `booking_status`):

### Case A: Scalar Enum (stored directly)

```typescript
// The status is a string/enum stored on the entity itself
{
    label: "Status",
    field: "status",        // keyof BookingFragment (scalar)
    type: "badge"
}
```

### Case B: Relation Enum (from related table)

```typescript
// The status comes from a related enum table (e.g., booking_status.display)
{
    label: "Status",
    field: "booking_status",     // Relation name
    relation_field: "display",   // Field on the related enum table
    type: "badge"
}
```

The View component handles both cases:

```typescript
const value = "relation_field" in item
    ? currentItem[item.field]?.[item.relation_field]  // Case B
    : currentItem[item.field];                         // Case A
```

---

## Code Generation

### Generator Mode: "View"

The module generator has a "View" mode that creates only the View components:

```bash
yarn generate:module

? Generate Module, UI, or Both: View
? Singular Module Name: booking
? GQL File: (select existing .graphql file)
? Path For Components: superadmin
? Singular Module Prefix: SuperAdmin
```

### Generated Files

```
src/components/superadmin/bookings/
├── SuperAdminBookingView.tsx        # View component
└── SuperAdminBookingViewSchema.ts   # View configuration
```

### How the Generator Works

1. **Reads the GraphQL fragment** from the existing `.graphql` file
2. **Extracts field types** using the `graphql.schema.json` introspection
3. **Identifies relations** from nested selections in the fragment
4. **Detects enums** by finding relations ending in `_status`, `_type`, or `_role`
5. **Generates the schema** with proper type mappings

The `relationBlock()` function in `generate-module.mjs`:
- Filters out common ID fields (`id`, `tenant_id`, `venue_id`, etc.)
- Maps database types to display types (`timestamptz` → `datetime`)
- Groups fields into `enums`, `fields`, and `relations`

---

## Integration with Detail Screens

Views are typically used in detail pages and overlays:

```typescript
// src/screens/superadmin/bookings/SuperAdminBooking.tsx

export function SuperAdminBooking() {
    return (
        <PageLayout
            header={<PageHeader title="Booking Details" />}
        >
            <SuperAdminBookingTabs />
            
            {/* The View component displays all booking data */}
            <SuperAdminBookingView />
            
            {/* Action buttons for editing */}
            <EditSuperAdminBookingAction />
        </PageLayout>
    )
}
```

---

## ViewSchema vs FormSchema

| Aspect | ViewSchema | FormSchema |
|--------|------------|------------|
| **Purpose** | Display data (read-only) | Edit data (forms) |
| **File suffix** | `*ViewSchema.ts` | `*Schemas.tsx` |
| **Sections** | `enums`, `fields`, `relations` | `groups`, `fields` |
| **Field config** | `{ label, field, type }` | `{ label, type, grid, validation }` |
| **Shows relations** | Yes (nested sections) | No (uses select inputs) |
| **Validation** | None | Yes (`required`, `pattern`, etc.) |
| **Used by** | `*View.tsx` | `FormDrawer.tsx` |

### When to Use Which

```
User clicks "View Booking"  →  SuperAdminBookingView (ViewSchema)
User clicks "Edit Booking"  →  FormDrawer (FormSchema)
```

---

## Customization

### Adding Custom Elements

You can pass custom React elements for special rendering:

```typescript
// In the View component
<ObjectCardItem 
    key={item.field} 
    label={item.label} 
    value={value} 
    type={item.type}
    element={<BookingStatusTag status={value!} />}  // Custom badge
/>
```

### Conditional Fields

Control which fields appear based on data:

```typescript
{SuperAdminBookingViewSchema.fields
    .filter(f => {
        // Only show recurring fields if booking is recurring
        if (f.field === 'is_master') return currentItem.recurring;
        return true;
    })
    .map(({ label, field, type }) => (
        <ObjectCardItem key={field} label={label} value={currentItem[field]} type={type} />
    ))
}
```

### Custom Sections

Add sections not defined in the schema:

```typescript
<Divider label="Custom Section" />
<Paper shadow="xs" withBorder p="sm">
    <SomeCustomComponent data={currentItem} />
</Paper>
```

---

## Best Practices

### 1. Keep Schemas Focused

Only include fields that are meaningful for display:

```typescript
// Good - relevant fields
fields: [
    { label: "Name", field: "name", type: "text" },
    { label: "Status", field: "status", type: "badge" },
]

// Avoid - internal/system fields
fields: [
    { label: "ID", field: "id", type: "text" },           // Not useful for users
    { label: "Tenant ID", field: "tenant_id", type: "text" }, // Internal
]
```

### 2. Order Fields Logically

```typescript
fields: [
    // Primary identifying info first
    { label: "Name", field: "name", type: "text" },
    { label: "Status", field: "status", type: "badge" },
    
    // Domain-specific fields
    { label: "Date", field: "date", type: "date" },
    { label: "Rate", field: "rate", type: "currency" },
    
    // Metadata last
    { label: "Created At", field: "created_at", type: "datetime" },
    { label: "Updated At", field: "updated_at", type: "datetime" },
]
```

### 3. Use Appropriate Types

```typescript
// Good
{ label: "Rate", field: "rate", type: "currency" }     // $100.00
{ label: "Active", field: "active", type: "boolean" }  // Yes/No

// Less good
{ label: "Rate", field: "rate", type: "text" }         // 100
{ label: "Active", field: "active", type: "text" }     // true
```

### 4. Include Useful Relations

```typescript
relations: {
    // Good - shows relevant info about the venue
    venue: {
        relation: "venue",
        label: "Venue",
        fields: [
            { label: "Name", field: "name", type: "text" },
            { label: "City", field: "city", type: "text" },
        ]
    },
    
    // Avoid - just IDs aren't useful
    // tenant: {
    //     fields: [{ label: "ID", field: "id", type: "text" }]
    // }
}
```

---

## Workflow: Adding a View

### For an Existing Module

```bash
# 1. Use View mode
yarn generate:module
# Select: View
# Name: booking
# GQL File: (select bookings.graphql)
# Prefix: SuperAdmin

# 2. Customize the generated ViewSchema
# Edit src/components/superadmin/bookings/SuperAdminBookingViewSchema.ts

# 3. Use in your detail screen
# Import and render <SuperAdminBookingView />
```

### For a New Scoped Variation

```bash
# Create a scoped view (e.g., venue-specific booking view)
yarn generate:module
# Select: View
# Name: booking
# GQL File: bookings.graphql
# Path: superadmin/venues
# Prefix: SuperAdminVenue

# This creates:
# src/components/superadmin/venues/bookings/
# ├── SuperAdminVenueBookingView.tsx
# └── SuperAdminVenueBookingViewSchema.ts
```

---

## Related Documentation

- [Code Generation](./codegen.md) — Generator modes including "View"
- [UI Hierarchy](./ui-hierarchy.md) — How Views fit into the component hierarchy
- [Patterns](./patterns.md) — Detail page patterns that use Views
- [Components](./components.md) — Component organization
