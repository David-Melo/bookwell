# Components

> **See [UI Hierarchy](./ui-hierarchy.md)** for the naming convention and how components are organized by role and context (e.g., `SuperAdminVenueBooking*` vs `SuperAdminBooking*`).

## Overview

Components are organized by function and domain:

```
src/components/
├── bookings/         # Booking-specific components (shared)
├── calendar/         # Calendar system
├── forms/            # Form components & fields
├── global/           # App-wide components
├── navigation/       # Navigation components
├── scaffold/         # Layout primitives
├── superadmin/       # Admin-specific components (role prefix)
│   ├── bookings/     # Top-level booking UI
│   ├── talent/       # Talent UI with nested blackouts/, documents/, guidelines/
│   ├── tenants/      # Tenant UI
│   ├── threads/      # Thread UI with nested messages/
│   └── venues/       # Venue UI with nested bookings/, areas/, users/
└── ui/               # Generic UI components
    ├── logos/
    └── shell/
```

---

## UI Framework

The application uses **Mantine** (v8.3.4) as the primary UI component library.

### Theme

```typescript
// src/theme/theme.ts
export const themeOverride = createTheme({
    fontFamily: 'Euclid Circular B',
    headings: { fontFamily: 'Euclid Circular B' },
    black: '#262424',
    white: '#fefefe',
    colors: {
        'brand': [...],
        yellow: [...],
        orange: [...],
        violet: [...],
        blue: [...],
        green: [...],
        pink: [...],
    },
    primaryColor: 'dark',
})
```

### Custom Fonts

```
src/theme/fonts/
├── Euclid Circular B Bold.woff
├── Euclid Circular B Light.woff
├── Euclid Circular B Medium.woff
├── Euclid Circular B Regular.woff
├── Euclid Circular B SemiBold.woff
└── (+ italic variants)
```

---

## Component Categories

### Screens vs Components

| Type | Location | Purpose |
|------|----------|---------|
| **Screens** | `src/screens/` | Page-level components for routes |
| **Components** | `src/components/` | Reusable UI building blocks |

### Domain Components

Located in `src/components/superadmin/[entity]/`:

| Component Type | Suffix | Purpose |
|----------------|--------|---------|
| Layout | `*Layout.tsx` | Data loading wrapper for detail routes |
| Actions | `*Actions.tsx` | CRUD action buttons/drawers |
| Schemas | `*Schemas.tsx` | Form field definitions |
| View | `*View.tsx` | Detail view display |
| ViewSchema | `*ViewSchema.ts` | View field configuration |
| Tabs | `*Tabs.tsx` | Tab navigation |
| Breadcrumb | `*Breadcrumb.tsx` | Dynamic breadcrumb text |

---

## Key UI Components

### PageLayout

Main layout for screen content:

```typescript
// src/components/ui/PageLayout.tsx
<PageLayout
    header={<PageHeader title="Title" renderAction={<Button />} />}
>
    {children}
</PageLayout>
```

### PageHeader

Header with title and actions:

```typescript
// src/components/ui/PageHeader.tsx
<PageHeader
    title="Bookings"
    renderAction={
        <Group>
            <CreateButton />
        </Group>
    }
/>
```

### DrawerPageLayout / DrawerPageHeader

Layout components for overlay/drawer views:

```typescript
<DrawerPageLayout
    header={<DrawerPageHeader title="..." renderAction={...} />}
>
    {children}
</DrawerPageLayout>
```

### DataTable

TanStack Table wrapper with pagination, sorting, selection:

```typescript
// src/components/ui/DataTable.tsx
<DataTable<BookingFragment>
    columns={columns}
    data={itemsList}
    loading={loading}
    meta={meta}
    onMetaChange={handleMetaChange}
    initialState={{ columnVisibility: { id: false } }}
    onSelectItem={handleSelect}
/>
```

### PageFilters

Filtering interface with click tabs and search:

```typescript
// src/components/ui/PageFilters.tsx
const { filters, filterParams } = usePageFilters({
    baseFilters: [],
    clickFilters: [],
    searchFilterFields: ['name', 'email'],
    searchFilterRelations: { venue: ['name'] },
    clickFilterField: 'status',
    clickFilterValues: {
        active: { label: 'Active', filter: [{ status: { _eq: 'active' } }] },
        // ...
    }
})

<PageFilters options={filterParams} />
```

### NavTabs

Tab navigation for detail views:

```typescript
// src/components/ui/NavTabs.tsx
<NavTabs
    overlay={false}
    parentId={currentItemId}
    urlRoot='/bookings'
    tabs={{
        details: { label: 'Overview', icon: 'home', route: '' },
        guidelines: { label: 'Guidelines', icon: 'guideline', route: 'guidelines' }
    }}
/>
```

### ModuleErrors

Display error messages from state:

```typescript
// src/components/ui/ModuleErrors.tsx
<ModuleErrors errors={errors} />
```

### ObjectCard / ObjectCardItem

Display key-value data:

```typescript
<SimpleGrid cols={5}>
    <ObjectCardItem label="Name" value={item.name} type="text" />
    <ObjectCardItem label="Date" value={item.date} type="date" />
</SimpleGrid>
```

---

## Form System

> **See [Form Schemas](./form-schemas.md)** for complete documentation on the dynamic form generation system.

The form system enables **code-generative CRUD forms** — define a FormSchema and the system dynamically renders validated forms with proper field types, validation, and submission handling.

### FormDrawer

Generic form drawer for create/update operations:

```typescript
// src/components/forms/FormDrawer.tsx
<FormDrawer<PayloadType, ModelType, IdType>
    formSchema={EntityCreateSchema}
    createAction={createItem}
    updateAction={updateItem}
    deleteAction={deleteItem}
    isLoading={loading}
    errors={errors}
    currentItemId={currentItemId}
    initialData={initialState}
    currentItemData={currentItemData}
    onClose={onClose}
/>
```

### FormSchema

Define form fields:

```typescript
// src/components/superadmin/bookings/SuperAdminBookingSchemas.tsx
export const SuperAdminBookingCreateSchema: FormSchema<CreateFragment> = {
    id: "booking",
    title: "Booking",
    groups: {
        default: { label: 'Default' },
        recurring: { label: 'Repeat' }
    },
    fields: {
        venue_id: {
            group: 'default',
            label: "Venue",
            type: "superadmin-booking-venue-select",
            grid: 6,
            validation: {
                required: { value: true, message: '{field} is required' }
            }
        },
        // ... more fields
    }
}
```

### FieldRenderer

Renders form fields based on type:

```typescript
// src/components/forms/FieldRenderer.tsx
<FieldRenderer
    formConfig={formConfig}
    formMode={formMode}
    values={values}
    errors={errors}
    setFieldValue={setFieldValue}
    handleBlur={handleBlur}
    handleChange={handleChange}
/>
```

### Field Types

| Type | Component |
|------|-----------|
| `text` | TextInput |
| `textarea` | Textarea |
| `number` | NumberInput |
| `boolean` | Checkbox |
| `toggle` | Switch |
| `date-picker` | DatePicker |
| `time-picker` | TimePicker |
| `date-time-picker` | DateTimePicker |
| `*-select` | Custom Select components |
| `*-enum` | Enum Select components |
| `asset-upload` | File upload component |

### ViewSchema (Read-Only Display)

> **See [View Schemas](./view-schemas.md)** for complete documentation.

ViewSchemas configure how data is displayed in read-only detail views:

```typescript
// src/components/superadmin/bookings/SuperAdminBookingViewSchema.ts
export const SuperAdminBookingViewSchema: ViewSchemaType<BookingFragment> = {
    enums: [
        { label: "Status", field: "booking_status", relation_field: "display", type: "badge" }
    ],
    fields: [
        { label: "Date", field: "date", type: "date" },
        { label: "Notes", field: "notes", type: "text" },
    ],
    relations: {
        venue: {
            relation: "venue",
            label: "Venue",
            fields: [{ label: "Name", field: "name", type: "text" }]
        }
    }
}
```

The companion `*View.tsx` component renders this configuration using `ObjectCardItem`.

---

## Calendar System

### Components

| Component | Location | Purpose |
|-----------|----------|---------|
| `BookingsCalendar` | `calendar/BookingsCalendar.tsx` | Main calendar view |
| `CalendarContext` | `calendar/CalendarContext.tsx` | Calendar state context |
| `CalendarToolBar` | `calendar/CalendarToolBar.tsx` | Custom toolbar |
| `CalendarSidebar` | `calendar/CalendarSidebar.tsx` | Sidebar with filters |
| `CalendarPortal` | `calendar/CalendarPortal.tsx` | Route wrapper |
| `CalendarAreaFilter` | `calendar/CalendarAreaFilter.tsx` | Area filter |
| `CalendarTalentFilter` | `calendar/CalendarTalentFilter.tsx` | Talent filter |
| `CalendarVenueFilter` | `calendar/CalendarVenueFilter.tsx` | Venue filter |

### Usage

```typescript
<CalendarContext.Provider value={{ view, setView, date, setDate, ... }}>
    <BookingsCalendar
        bookings={bookings}
        blackouts={blackouts}
        onEventClick={handleEventClick}
    />
</CalendarContext.Provider>
```

---

## Navigation Components

### NavigationWrapper

Main navigation controller:

```typescript
// src/components/navigation/NavigationWrapper.tsx
<NavContext.Provider value={routes}>
    <BrowserRouter>
        <NavigationRoutes />
    </BrowserRouter>
</NavContext.Provider>
```

### AppShellLayout

Authenticated app shell:

```typescript
// src/components/ui/AppShellLayout.tsx
<AppShell header={{ height: 80 }} navbar={{ ... }}>
    <AppShell.Header>
        {/* Navigation */}
    </AppShell.Header>
    <AppShell.Navbar>
        {/* Mobile nav */}
    </AppShell.Navbar>
    <AppShell.Main>
        <SessionAuth>
            <Outlet />
        </SessionAuth>
    </AppShell.Main>
</AppShell>
```

### BreadCrumbs

Dynamic breadcrumb trail:

```typescript
// src/components/navigation/BreadCrumbs.tsx
const breadcrumbs = useBreadcrumbs(routes, { excludePaths: ['/'] })
```

---

## Global Components

### Loader

Full-page loading indicator:

```typescript
// src/components/global/Loader.tsx
<Loader />
```

### LoaderInline

Inline loading indicator:

```typescript
// src/components/global/LoaderInline.tsx
<LoaderInline />
```

---

## Shell Components

Located in `src/components/ui/shell/`:

| Component | Purpose |
|-----------|---------|
| `TopBarNavButton` | Desktop horizontal nav item |
| `SideBarNavButton` | Mobile sidebar nav item |
| `ProfileMenu` | User profile dropdown |
| `BackButton` | Navigation back button |

---

## Icon System

Icons use **@iconify/react**:

```typescript
// src/components/ui/Icons.ts
export const Icons = {
    home: 'mdi:home',
    inbox: 'mdi:inbox',
    calendar: 'mdi:calendar',
    user: 'mdi:account',
    add: 'mdi:plus',
    edit: 'mdi:pencil',
    delete: 'mdi:delete',
    search: 'mdi:magnify',
    // ...
}

// Usage
import { Icon } from '@iconify/react'
<Icon icon={Icons.home} width={24} />
```

---

## Adding a New Component

### 1. Create Component File

```typescript
// src/components/[category]/MyComponent.tsx
import React from 'react'
import { Box } from '@mantine/core'

interface MyComponentProps {
    title: string
}

export const MyComponent: React.FC<MyComponentProps> = ({ title }) => {
    return (
        <Box>
            {title}
        </Box>
    )
}
```

### 2. Export (if needed)

```typescript
// src/components/[category]/index.ts
export { MyComponent } from './MyComponent'
```

### 3. Use in Screen

```typescript
import { MyComponent } from 'src/components/[category]'

<MyComponent title="Hello" />
```
