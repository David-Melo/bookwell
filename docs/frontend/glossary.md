# Glossary

## Application Terms

| Term | Definition |
|------|------------|
| **Booking** | A scheduled event with a venue, talent, and time slot |
| **Talent** | A performer or service provider who fulfills bookings |
| **Venue** | A location where bookings take place |
| **Area** | A specific space within a venue (e.g., stage, room) |
| **Tenant** | An organization/account in the multi-tenant system |
| **Thread** | A message conversation between users |
| **Guideline** | Rules or notes associated with a venue, area, or booking |
| **Blackout** | A date range when talent is unavailable |
| **Series** | A recurring booking pattern |

---

## User Roles

| Role | Description |
|------|-------------|
| **Superadmin** | Full system access, manages all tenants |
| **Administrator** | Full access within a tenant |
| **User** | Standard user with role-specific permissions |
| **Guest** | Unauthenticated or limited access user |

---

## User Types

| Type | Description |
|------|-------------|
| **Booker** | Creates and manages bookings |
| **Talent** | Receives and responds to booking offers |
| **Operations** | Manages day-of-event operations |
| **Accounting** | Handles invoicing and payments |
| **Marketing** | Marketing and promotional access |
| **Door** | Event entry/check-in access |

---

## Booking Statuses

| Status | Description |
|--------|-------------|
| **Draft** | Initial state, not yet offered |
| **Offered** | Sent to talent, awaiting response |
| **Accepted** | Talent confirmed the booking |
| **Declined** | Talent rejected the booking |
| **Cancelled** | Cancelled before acceptance |
| **Cancellation** | Cancelled after acceptance |
| **Completed** | Event has occurred |
| **Invoiced** | Invoice sent for payment |
| **Paid** | Payment received |

---

## Technical Terms

### State Management

| Term | Definition |
|------|------------|
| **Overmind** | The state management library used in the app |
| **Module** | A domain-specific state container (e.g., bookings, users) |
| **Action** | A function that modifies state or triggers side effects |
| **Effect** | An external operation like API calls |
| **Derived State** | Computed values that update automatically |
| **Subscription** | A real-time data connection via WebSocket |

### Components

| Term | Definition |
|------|------------|
| **Screen** | A page-level component tied to a route |
| **Layout** | A wrapper component for data loading |
| **Portal** | A route wrapper that passes children through |
| **Overlay** | A drawer/modal view overlaid on existing content |
| **Schema** | Configuration object for forms or views |

### Routing

| Term | Definition |
|------|------------|
| **Route** | A URL path mapped to a component |
| **Nested Route** | A route rendered inside a parent route |
| **Index Route** | The default route for a path |
| **Dynamic Route** | A route with URL parameters (`:id`) |
| **Breadcrumb** | Navigation trail showing current location |
| **drawerFrom** | Location state indicating overlay source |

### GraphQL

| Term | Definition |
|------|------------|
| **Fragment** | Reusable field selection for a type |
| **Query** | Read operation to fetch data |
| **Mutation** | Write operation to modify data |
| **Subscription** | Real-time data stream |
| **Codegen** | Automatic type generation from schema |
| **Hasura** | The GraphQL engine/backend |

### Forms & Views

| Term | Definition |
|------|------------|
| **FormSchema** | Configuration object defining form fields (for editing) — see [Form Schemas](./form-schemas.md) |
| **ViewSchema** | Configuration object defining view fields (for read-only display) — see [View Schemas](./view-schemas.md) |
| **FormDrawer** | Generic form component that handles create/update/delete modes |
| **FieldRenderer** | Component that dynamically renders form fields by type |
| **FormFieldType** | Enum of 40+ supported form input types |
| **buildFormConfig** | Utility that generates Yup validation from FormSchema |
| **Value** | Component that formats values by type for display |
| **ObjectCardItem** | Component that displays a label/value pair in views |
| **Formik** | The form library used for form state |
| **Yup** | Validation library for form schemas |

### Utilities

> **See [Utilities](./utils.md)** for complete function reference.

| Term | Definition |
|------|------------|
| **dayjs** | Date manipulation library (with timezone support) |
| **sanitize*** | Functions that clean/validate user input |
| **formatDate/Time** | Date/time formatting functions |
| **extractCurrentItemData** | Extracts form data from current item |
| **enumToOptions** | Converts TypeScript enums to select options |
| **mapRecurrenceToMutation** | Converts recurring config to database format |
| **uuidToHexColor** | Generates consistent colors from UUIDs |

### State Machines

| Term | Definition |
|------|------------|
| **XState** | State machine library |
| **Machine** | A finite state machine definition |
| **State** | A node in the state machine |
| **Event** | A trigger that may cause a transition |
| **Transition** | Movement from one state to another |
| **Guard** | A condition that must be true for a transition |
| **Action** | Side effect executed during a transition |
| **Final State** | A terminal state with no outgoing transitions |

---

## UI Framework Terms

| Term | Definition |
|------|------------|
| **Mantine** | The React UI component library |
| **AppShell** | Mantine layout component for app structure |
| **Paper** | Mantine container with elevation/border |
| **Stack** | Vertical flex container |
| **Group** | Horizontal flex container |
| **Grid** | Responsive grid layout |
| **SimpleGrid** | Fixed-column grid |
| **DataTable** | Custom table component with TanStack Table |

---

## File Naming Conventions

| Pattern | Meaning | Example |
|---------|---------|---------|
| `*Layout.tsx` | Data loading wrapper | `SuperAdminBookingLayout.tsx` |
| `*Actions.tsx` | CRUD form buttons/drawers | `SuperAdminBookingActions.tsx` |
| `*Schemas.tsx` | Form field definitions | `SuperAdminBookingSchemas.tsx` |
| `*View.tsx` | Detail display component | `SuperAdminBookingView.tsx` |
| `*ViewSchema.ts` | View field configuration | `SuperAdminBookingViewSchema.ts` |
| `*Tabs.tsx` | Tab navigation | `SuperAdminBookingTabs.tsx` |
| `*Breadcrumb.tsx` | Dynamic breadcrumb | `SuperAdminBookingBreadcrumb.tsx` |
| `*Overlay.tsx` | Drawer version of screen | `SuperAdminBookingOverlay.tsx` |
| `*.module.ts` | Generated state actions | `bookings.module.ts` |
| `*.graphql` | GraphQL operations | `bookings.graphql` |

---

## Abbreviations

| Abbrev. | Full Term |
|---------|-----------|
| **GQL** | GraphQL |
| **API** | Application Programming Interface |
| **CRUD** | Create, Read, Update, Delete |
| **UI** | User Interface |
| **UX** | User Experience |
| **HMR** | Hot Module Replacement |
| **SSL** | Secure Sockets Layer |
| **JWT** | JSON Web Token |
| **WS** | WebSocket |
| **POC** | Point of Contact |
| **TS** | TypeScript |
| **TSX** | TypeScript JSX |

---

## Environment Variables

| Variable | Purpose |
|----------|---------|
| `VITE_APP_NAME` | Application display name |
| `VITE_AUTH_API_HOST` | Supertokens auth endpoint |
| `VITE_APP_HOST` | Frontend application URL |
| `VITE_GQL_API_URL` | GraphQL HTTP endpoint |
| `VITE_GQL_API_WS_URL` | GraphQL WebSocket endpoint |
| `VITE_UPLOAD_API_URL` | File upload endpoint |

---

## Common Patterns

| Pattern | Description |
|---------|-------------|
| **Subscription lifecycle** | Subscribe on mount, unsubscribe on unmount |
| **Overlay navigation** | Navigate with `drawerFrom` state for drawer views |
| **Module pattern** | State + actions + effects organized by domain |
| **Form schema pattern** | Declarative field definitions for dynamic forms |
| **View schema pattern** | Declarative field definitions for detail views |
| **Filter hook pattern** | `usePageFilters` for list filtering |
