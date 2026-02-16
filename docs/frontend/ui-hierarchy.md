# UI Hierarchy & Role-Based Scoping

## Overview

This application uses a **hierarchical UI architecture** that allows the same state modules to be reused across different contexts while providing role-specific and context-specific UI variations. This pattern is essential for:

- **Role-based access control** — Different users see different UI
- **Contextual inheritance** — Child views inherit parent IDs
- **Code reuse** — Same state module, different form fields and columns
- **Scalable authorization** — Hasura permissions match UI structure

---

## Core Concept

```
┌────────────────────────────────────────────────────────────────────────┐
│                          STATE MODULES                                  │
│  (Flat, shared across all UI variations)                               │
│                                                                         │
│   bookings/  →  useAppState().bookings  →  actions.bookings.*          │
│   users/     →  useAppState().users     →  actions.users.*             │
│   tenants/   →  useAppState().tenants   →  actions.tenants.*           │
│   guidelines/→  useAppState().guidelines→  actions.guidelines.*        │
│   areas/     →  useAppState().areas     →  actions.areas.*             │
│   blackouts/ →  useAppState().blackouts →  actions.blackouts.*         │
│   documents/ →  useAppState().documents →  actions.documents.*         │
└────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌────────────────────────────────────────────────────────────────────────┐
│                          UI COMPONENTS                                  │
│  (Hierarchically named, role-specific, context-aware)                  │
│                                                                         │
│   SuperAdminBooking*                  ← Top-level booking UI           │
│   SuperAdminVenueBooking*             ← Booking UI scoped to a venue   │
│   SuperAdminTalentBlackout*           ← Blackout UI scoped to talent   │
│   SuperAdminVenueAreaGuideline*       ← Guideline under venue→area     │
│                                                                         │
│   (Future roles could have:)                                           │
│   VenueManagerBooking*                ← Same module, different UI      │
│   TalentBooking*                      ← Same module, even simpler UI   │
└────────────────────────────────────────────────────────────────────────┘
```

---

## Naming Convention

### Component Naming Pattern

```
[Prefix][ParentContext...][Entity][ComponentType]
```

| Segment | Description | Examples |
|---------|-------------|----------|
| **Prefix** | Role or user type | `SuperAdmin`, `VenueManager`, `Talent`, `Guest` |
| **ParentContext** | Hierarchy chain (optional, can be multiple) | `Venue`, `VenueArea`, `Talent`, `Booking` |
| **Entity** | The core domain entity | `Booking`, `Guideline`, `User`, `Blackout`, `Document` |
| **ComponentType** | The type of component | `Actions`, `Schemas`, `Layout`, `View`, `ViewSchema`, `Tabs`, `Breadcrumb` |

### Examples

| Component Name | Prefix | Context | Entity | Type | Meaning |
|---------------|--------|---------|--------|------|---------|
| `SuperAdminBookingSchemas` | SuperAdmin | — | Booking | Schemas | SuperAdmin's top-level booking forms |
| `SuperAdminBookingViewSchema` | SuperAdmin | — | Booking | ViewSchema | SuperAdmin's booking detail display config |
| `SuperAdminVenueBookingSchemas` | SuperAdmin | Venue | Booking | Schemas | SuperAdmin's booking forms under a venue |
| `SuperAdminVenueAreaGuidelineActions` | SuperAdmin | VenueArea | Guideline | Actions | SuperAdmin's guideline actions under venue→area |
| `SuperAdminTalentBlackoutSchemas` | SuperAdmin | Talent | Blackout | Schemas | SuperAdmin's blackout forms under a talent |
| `SuperAdminTalentDocumentActions` | SuperAdmin | Talent | Document | Actions | SuperAdmin's document actions under a talent |

---

## Folder Structure

### Screens

```
src/screens/
├── superadmin/                           # Role prefix
│   ├── SuperAdminHome.tsx
│   ├── bookings/                         # Top-level entity
│   │   ├── SuperAdminBookings.tsx        # List screen
│   │   ├── SuperAdminBooking.tsx         # Detail screen
│   │   ├── SuperAdminBookingOverlay.tsx  # Drawer screen
│   │   └── guidelines/                   # Nested entity
│   │       ├── SuperAdminBookingGuidelines.tsx
│   │       └── SuperAdminBookingGuidelinesOverlay.tsx
│   ├── venues/                           # Parent entity
│   │   ├── SuperAdminVenues.tsx
│   │   ├── SuperAdminVenue.tsx
│   │   ├── bookings/                     # Child entity under parent
│   │   │   ├── SuperAdminVenueBookings.tsx
│   │   │   ├── SuperAdminVenueBooking.tsx
│   │   │   └── guidelines/               # Nested under parent→child
│   │   │       └── SuperAdminVenueBookingGuidelines.tsx
│   │   ├── areas/
│   │   │   ├── SuperAdminVenueAreas.tsx
│   │   │   ├── SuperAdminVenueArea.tsx
│   │   │   └── guidelines/
│   │   │       └── SuperAdminVenueAreaGuidelines.tsx
│   │   └── users/
│   │       └── SuperAdminVenueUsers.tsx
│   └── talent/
│       ├── SuperAdminTalents.tsx
│       ├── SuperAdminTalent.tsx
│       ├── blackouts/
│       │   └── SuperAdminTalentBlackouts.tsx
│       ├── documents/
│       │   └── SuperAdminTalentDocuments.tsx
│       └── guidelines/
│           └── SuperAdminTalentGuidelines.tsx
└── guest/
    └── GuestHome.tsx
```

### Components

```
src/components/
├── superadmin/
│   ├── bookings/                         # Top-level booking components
│   │   ├── SuperAdminBookingActions.tsx
│   │   ├── SuperAdminBookingSchemas.tsx
│   │   ├── SuperAdminBookingLayout.tsx
│   │   ├── SuperAdminBookingView.tsx
│   │   ├── SuperAdminBookingViewSchema.ts
│   │   ├── SuperAdminBookingTabs.tsx
│   │   ├── SuperAdminBookingBreadcrumb.tsx
│   │   └── guidelines/
│   │       ├── SuperAdminBookingGuidelineActions.tsx
│   │       └── SuperAdminBookingGuidelineSchemas.tsx
│   ├── venues/
│   │   ├── SuperAdminVenueActions.tsx
│   │   ├── SuperAdminVenueSchemas.tsx
│   │   ├── SuperAdminVenueLayout.tsx     # Loads venue data for children
│   │   ├── bookings/                     # Venue-scoped booking components
│   │   │   ├── SuperAdminVenueBookingActions.tsx
│   │   │   ├── SuperAdminVenueBookingSchemas.tsx  # Different from top-level!
│   │   │   ├── SuperAdminVenueBookingLayout.tsx
│   │   │   └── guidelines/
│   │   │       └── SuperAdminVenueBookingGuidelineSchemas.tsx
│   │   └── areas/
│   │       ├── SuperAdminVenueAreaSchemas.tsx
│   │       └── guidelines/
│   │           └── SuperAdminVenueAreaGuidelineSchemas.tsx
│   └── talent/
│       ├── SuperAdminTalentLayout.tsx
│       ├── blackouts/
│       │   └── SuperAdminTalentBlackoutSchemas.tsx
│       └── documents/
│           └── SuperAdminTalentDocumentSchemas.tsx
```

---

## How Context Changes the UI

### Example: Booking Forms

The **same `bookings` state module** is used, but the forms differ based on context:

#### Top-Level: `SuperAdminBookingSchemas.tsx`

```typescript
// SuperAdmin creating a booking at top level - must select everything
export const SuperAdminBookingCreateSchema: FormSchema<...> = {
    fields: {
        venue_id: {                           // ✅ Must select venue
            type: "superadmin-booking-venue-select",
            validation: { required: { value: true, ... } }
        },
        area_id: {                            // Optional area
            type: "superadmin-venue-area-select",
            validation: { required: { value: false, ... } }
        },
        talent_id: { ... },                   // Optional talent
        date: { ... },
        event_start_time: { ... },
        event_end_time: { ... },
        // ... all time fields
        recurring: {                          // ✅ Can create recurring
            type: "recurring-booking-config",
            ...
        },
        // ... recurring config fields
    }
}
```

#### Venue-Scoped: `SuperAdminVenueBookingSchemas.tsx`

```typescript
// SuperAdmin creating a booking under a specific venue - venue_id is inherited
export const SuperAdminVenueBookingCreateSchema: FormSchema<...> = {
    fields: {
        // ❌ NO venue_id field - inherited from parent route
        area_id: {                            // Select from THIS venue's areas
            type: "venue-area-select",        // Different select component!
            validation: { required: { value: true, ... } }
        },
        talent_id: { ... },
        date: { ... },
        event_start_time: { ... },
        event_end_time: { ... },
        // ... time fields
        // ❌ NO recurring fields - simpler form
    }
}
```

### Key Differences

| Aspect | Top-Level (`SuperAdminBooking*`) | Venue-Scoped (`SuperAdminVenueBooking*`) |
|--------|----------------------------------|------------------------------------------|
| **venue_id** | User selects | Inherited from URL param |
| **area_id select** | Shows all areas | Shows only this venue's areas |
| **Recurring** | Yes, full config | No |
| **Form complexity** | High | Lower |
| **Route** | `/bookings/:id` | `/venues/:venueId/bookings/:id` |
| **State module** | `bookings` | `bookings` (same!) |

---

## Route Structure

Routes mirror the UI hierarchy:

```typescript
// SuperAdminRoutes.tsx
{
    path: "bookings",                       // Top-level bookings
    children: [
        { index: true, element: <SuperAdminBookings /> },
        {
            path: ":bookingId",
            element: <SuperAdminBookingLayout />,
            children: [
                { index: true, element: <SuperAdminBooking /> },
                { path: "guidelines", element: <SuperAdminBookingGuidelines /> }
            ]
        }
    ]
},
{
    path: "venues",
    children: [
        { index: true, element: <SuperAdminVenues /> },
        {
            path: ":venueId",
            element: <SuperAdminVenueLayout />,  // Loads venue data
            children: [
                { index: true, element: <SuperAdminVenue /> },
                {
                    path: "bookings",            // Venue-scoped bookings
                    children: [
                        { index: true, element: <SuperAdminVenueBookings /> },
                        {
                            path: ":bookingId",
                            element: <SuperAdminVenueBookingLayout />,
                            children: [
                                { index: true, element: <SuperAdminVenueBooking /> },
                                { path: "guidelines", element: <SuperAdminVenueBookingGuidelines /> }
                            ]
                        }
                    ]
                },
                {
                    path: "areas",               // Venue-scoped areas
                    children: [
                        { index: true, element: <SuperAdminVenueAreas /> },
                        {
                            path: ":areaId",
                            element: <SuperAdminVenueAreaLayout />,
                            children: [
                                { index: true, element: <SuperAdminVenueArea /> },
                                { path: "guidelines", element: <SuperAdminVenueAreaGuidelines /> }
                            ]
                        }
                    ]
                }
            ]
        }
    ]
}
```

### URL Examples

| URL | What It Shows | Context |
|-----|---------------|---------|
| `/bookings` | All bookings | No parent context |
| `/bookings/123` | Booking #123 | No parent context |
| `/venues/abc/bookings` | Venue ABC's bookings | Venue ABC is parent |
| `/venues/abc/bookings/123` | Booking #123 under Venue ABC | Venue ABC is parent |
| `/venues/abc/areas/xyz/guidelines` | Area XYZ's guidelines | Venue ABC → Area XYZ |
| `/talent/def/blackouts` | Talent DEF's blackouts | Talent DEF is parent |

---

## Layout Components & Context Inheritance

Layout components are critical — they:
1. Load parent entity data
2. Make it available to child routes
3. Provide context for child forms

### Parent Layout Example

```typescript
// SuperAdminVenueLayout.tsx — loads venue data
export function SuperAdminVenueLayout() {
    const { venueId } = useParams()  // Get from URL
    
    const { currentItem } = useAppState().tenants  // Venue data
    const { subscribeToItem, unsubscribeFromItem } = useActions().tenants

    React.useEffect(() => {
        subscribeToItem({ id: venueId })  // Load venue
        return () => unsubscribeFromItem()
    }, [venueId])

    if (!currentItem) return <Loader />

    return <Outlet />  // Children can access useAppState().tenants.currentItem
}
```

### Child Component Using Parent Context

```typescript
// SuperAdminVenueBookingActions.tsx
export const CreateSuperAdminVenueBookingDrawer = ({ onClose }) => {
    const { createItem } = useActions().bookings
    const { currentItem: venue } = useAppState().tenants  // ← Parent context!

    const handleCreate = (payload) => {
        return createItem({
            ...payload,
            venue_id: venue.id,      // ← Automatically inject parent ID
            tenant_id: venue.tenant_id  // ← Can also inherit grandparent IDs
        })
    }
    // ...
}
```

---

## Table Columns by Context

Different contexts show different columns:

### Top-Level: `SuperAdminBookings.tsx`

```typescript
const columns = [
    columnHelper.accessor('id', { header: 'Id' }),
    columnHelper.accessor('status', { header: 'Status' }),
    columnHelper.accessor(row => row.venue?.name, {  // ✅ Show venue
        header: 'Venue'
    }),
    columnHelper.accessor(row => row.area?.name, {
        header: 'Area'
    }),
    columnHelper.accessor(row => row.talent?.name, {
        header: 'Talent'
    }),
    columnHelper.accessor('date', { header: 'Date' }),
    // ...
]
```

### Venue-Scoped: `SuperAdminVenueBookings.tsx`

```typescript
const columns = [
    columnHelper.accessor('id', { header: 'Id' }),
    columnHelper.accessor('status', { header: 'Status' }),
    // ❌ NO venue column - we're already viewing a venue's bookings
    columnHelper.accessor(row => row.area?.name, {
        header: 'Area'
    }),
    columnHelper.accessor(row => row.talent?.name, {
        header: 'Talent'
    }),
    columnHelper.accessor('date', { header: 'Date' }),
    // ...
]
```

---

## Creating New Scoped UI

### When to Create a Scoped Variation

Create a scoped variation when:

1. **Parent ID should be inherited** — User shouldn't select it
2. **Fewer fields are needed** — Simpler form for the context
3. **Different columns** — Don't show the parent in the table
4. **Different actions** — Some actions don't make sense in context
5. **Different validation** — Required fields change by context

### Using the Code Generator

```bash
yarn generate:module

# Prompts:
? Generate Module, UI, or Both: Ui           # Just UI, state exists
? Singular Module Name: booking              # Same as existing
? Path For Screens: superadmin/venues        # Parent context path
? Path For Components: superadmin/venues     # Parent context path
? Singular Module Prefix: SuperAdminVenue    # Prefix + Parent context
```

This creates:

```
src/screens/superadmin/venues/bookings/
├── SuperAdminVenueBookings.tsx
└── SuperAdminVenueBooking.tsx

src/components/superadmin/venues/bookings/
├── SuperAdminVenueBookingActions.tsx
├── SuperAdminVenueBookingSchemas.tsx
├── SuperAdminVenueBookingLayout.tsx
├── SuperAdminVenueBookingTabs.tsx
└── SuperAdminVenueBookingBreadcrumb.tsx
```

### Post-Generation Steps

1. **Modify schemas** — Remove inherited fields (like `venue_id`)
2. **Update actions** — Inject parent IDs from context
3. **Update columns** — Remove parent entity column from tables
4. **Update routes** — Add nested routes under parent
5. **Update navigation** — Add tabs or links to parent view

---

## Relationship to Hasura Permissions

This UI hierarchy maps to Hasura role-based permissions:

| Role | Route Access | Data Access (Hasura) |
|------|--------------|----------------------|
| `superadmin` | All routes | All data |
| `venue_manager` | `/venues/:myVenueId/*` | Only their venue's data |
| `talent` | `/talent/:myTalentId/*` | Only their own data |

### Hasura Permission Example

```yaml
# Venue manager can only see bookings for their venue
- table: bookings
  role: venue_manager
  permission:
    filter:
      venue_id:
        _eq: X-Hasura-Venue-Id  # From JWT claim
```

The UI prefix (e.g., `VenueManager*`) would then show only the fields and actions appropriate for that permission level.

---

## Summary

| Concept | Implementation |
|---------|----------------|
| **State modules** | Flat, shared (`bookings`, `users`, etc.) |
| **UI components** | Hierarchically named (`SuperAdminVenueBooking*`) |
| **Naming** | `[Prefix][Context...][Entity][Type]` |
| **Folders** | Mirror the hierarchy |
| **Routes** | Nested under parent entities |
| **Layouts** | Load parent data for children |
| **Forms** | Fewer fields in nested contexts |
| **Tables** | Omit parent column when nested |
| **Codegen** | `Prefix` and `Path` create the hierarchy |

---

## Related Documentation

- [Code Generation](./codegen.md) — The `Prefix` and `Path` options create this hierarchy
- [View Schemas](./view-schemas.md) — How ViewSchemas display data in detail views
- [Routing](./routing.md) — How routes are structured
- [Patterns](./patterns.md) — Component patterns that support this architecture
- [State Management](./state-management.md) — How state modules are shared
