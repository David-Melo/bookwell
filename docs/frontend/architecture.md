# Frontend Architecture — `bw-app`

> **This is a schema-driven codebase.** Most frontend code is auto-generated from the Hasura GraphQL schema. See [Code Generation](./codegen.md) for the complete development workflow.

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         Browser                                  │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────────────────────────────────────────────────┐   │
│  │                    React Application                      │   │
│  │  ┌─────────────────────────────────────────────────────┐ │   │
│  │  │              Supertokens Auth Wrapper               │ │   │
│  │  │  ┌───────────────────────────────────────────────┐ │ │   │
│  │  │  │            Mantine Provider                   │ │ │   │
│  │  │  │  ┌─────────────────────────────────────────┐ │ │ │   │
│  │  │  │  │         Overmind State Provider         │ │ │ │   │
│  │  │  │  │  ┌───────────────────────────────────┐ │ │ │ │   │
│  │  │  │  │  │      React Router (BrowserRouter) │ │ │ │ │   │
│  │  │  │  │  │  ┌─────────────────────────────┐ │ │ │ │ │   │
│  │  │  │  │  │  │      Screens / Components   │ │ │ │ │ │   │
│  │  │  │  │  │  └─────────────────────────────┘ │ │ │ │ │   │
│  │  │  │  │  └───────────────────────────────────┘ │ │ │ │   │
│  │  │  │  └─────────────────────────────────────────┘ │ │ │   │
│  │  │  └───────────────────────────────────────────────┘ │ │   │
│  │  └─────────────────────────────────────────────────────┘ │   │
│  └─────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                       External Services                          │
├───────────────────┬───────────────────┬─────────────────────────┤
│   Hasura GraphQL  │  NestJS API       │  Supertokens Auth       │
│   (Data Layer)    │  (Business Logic) │  (Sessions/Tokens)      │
│                   │                   │                          │
│   - Queries       │  - File uploads   │  - Sign up/in           │
│   - Mutations     │  - Event handlers │  - Session management   │
│   - Subscriptions │  - Auth endpoints │  - JWT claims           │
└───────────────────┴───────────────────┴─────────────────────────┘
```

---

## Component Hierarchy

### Provider Stack

```typescript
// main.tsx
<StateProvider value={overmind}>      // Overmind state
    <App />                            // Root component
</StateProvider>

// App.tsx
<SuperTokensWrapper>                   // Auth provider
    <MantineProvider theme={...}>      // UI theme
        <Notifications />              // Toast notifications
        <ModalsProvider>               // Modal dialogs
            <NavigationWrapper />      // Routes + nav context
        </ModalsProvider>
    </MantineProvider>
</SuperTokensWrapper>
```

### Screen Structure

```
AppShellLayout (authenticated)
├── Header (TopBarNavButton menu)
├── Navbar (mobile SideBarNavButton menu)
└── Main
    └── SessionAuth
        └── AnimatePresence
            └── Outlet (route content)
                ├── Portal (section wrapper)
                │   └── [List Screen] (e.g., SuperAdminBookings)
                │       └── PageLayout
                │           ├── PageHeader
                │           └── DataTable / Cards
                └── [Entity]Layout (data loading)
                    └── [Detail Screen] (e.g., SuperAdminBooking)
                        └── PageLayout
                            ├── PageHeader
                            ├── Tabs
                            └── View
```

---

## Data Flow

### State Management Flow

```
┌──────────────┐    ┌──────────────┐    ┌──────────────┐
│   Component  │───▶│    Action    │───▶│   Effect     │
│   (UI)       │    │   (Logic)    │    │   (Side      │
│              │    │              │    │   Effects)   │
└──────────────┘    └──────────────┘    └──────────────┘
       ▲                   │                   │
       │                   ▼                   ▼
       │            ┌──────────────┐    ┌──────────────┐
       │            │    State     │    │  GraphQL API │
       │            │   (Module)   │    │  (Hasura)    │
       │            └──────────────┘    └──────────────┘
       │                   │                   │
       └───────────────────┴───────────────────┘
              (Reactive updates via Overmind)
```

### GraphQL Data Flow

```
Component
    │
    ├─▶ useAppState().module        // Read state
    │
    └─▶ useActions().module.action  // Trigger action
              │
              ├─▶ effects.gql.queries.*    // HTTP query
              ├─▶ effects.gql.mutations.*  // HTTP mutation
              └─▶ effects.subscriptions.*  // WebSocket subscription
                        │
                        ▼
              ┌─────────────────┐
              │  Hasura GraphQL │
              │      API        │
              └─────────────────┘
```

---

## Routing Architecture

### Route Configuration Pattern

```typescript
// Routes are defined as config objects with overlay support
{
    routes: [
        {
            path: '/',
            element: <AppShellLayout />,
            children: [
                { index: true, element: <Home /> },
                {
                    path: "entities",
                    element: <Portal />,          // Wrapper
                    children: [
                        { index: true, element: <EntityList /> },
                        {
                            path: ":entityId",
                            element: <EntityLayout />,  // Data loading
                            children: [
                                { index: true, element: <EntityDetail /> }
                            ]
                        }
                    ]
                }
            ]
        }
    ],
    overlays: [
        {
            path: "/entities/:entityId",
            element: <RouteDrawer />,            // Drawer wrapper
            children: [
                {
                    element: <EntityLayout />,
                    children: [
                        { index: true, element: <EntityOverlay /> }
                    ]
                }
            ]
        }
    ]
}
```

### Navigation Flow

```
User clicks row in DataTable
         │
         ▼
navigate(`/path/${id}`, { state: { drawerFrom: location } })
         │
         ├─▶ If drawerFrom exists:
         │       Render background route at drawerFrom
         │       Render overlay route at current location
         │
         └─▶ If no drawerFrom:
                 Render main route normally
```

---

## Authentication Architecture

```
┌────────────────────────────────────────────────────────────┐
│                    Supertokens Flow                         │
├────────────────────────────────────────────────────────────┤
│                                                             │
│  1. User visits app                                         │
│         │                                                   │
│         ▼                                                   │
│  2. SuperTokensWrapper checks session                       │
│         │                                                   │
│         ├─▶ No session: Show GuestRoutes (login)           │
│         │                                                   │
│         └─▶ Has session: Load user profile                  │
│                 │                                           │
│                 ▼                                           │
│  3. Overmind action loads profile via GraphQL               │
│         │                                                   │
│         ▼                                                   │
│  4. Profile determines route set:                           │
│         │                                                   │
│         ├─▶ role='superadmin': SuperAdminRoutes            │
│         └─▶ other: GuestRoutes (or role-specific)          │
│                                                             │
└────────────────────────────────────────────────────────────┘
```

---

## State Machine Architecture (XState)

```
┌─────────────────────────────────────────────────────────────┐
│                  Booking Status Machine                      │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌─────────┐  OFFER   ┌─────────┐  ACCEPT  ┌──────────┐    │
│  │  draft  │─────────▶│ offered │─────────▶│ accepted │    │
│  └─────────┘          └─────────┘          └──────────┘    │
│       │                    │                    │           │
│       │ CANCEL             │ DECLINE            │ CANCEL    │
│       ▼                    ▼                    ▼           │
│  ┌───────────┐       ┌──────────┐       ┌─────────────┐    │
│  │ cancelled │       │ declined │       │ cancellation│    │
│  └───────────┘       └──────────┘       └─────────────┘    │
│                                               │             │
│                            ┌──────────────────┘             │
│                            │ COMPLETE                       │
│                            ▼                                │
│                      ┌───────────┐  INVOICE  ┌──────────┐  │
│                      │ completed │──────────▶│ invoiced │  │
│                      └───────────┘           └──────────┘  │
│                                                    │        │
│                                                    │ PAY    │
│                                                    ▼        │
│                                              ┌────────┐     │
│                                              │  paid  │     │
│                                              └────────┘     │
│                                                              │
│  Guards: canOfferBooking, canRespondToOffer, canComplete... │
│  Actions: updateBookingStatus (calls GraphQL mutation)       │
└─────────────────────────────────────────────────────────────┘
```

---

## Key Invariants and Assumptions

### State Invariants

1. **Module pattern**: All domain state uses the `Module` base class
2. **Current item**: `currentItemId` + `items[id]` pattern for selected entities
3. **Loading states**: `loading` (initial), `loadingMore` (pagination)
4. **Error handling**: `errors: GenericError[]` array on each module

### Routing Invariants

1. **Layout wrapping**: All authenticated routes wrapped in `AppShellLayout`
2. **Data loading**: Entity detail routes use `*Layout` components for data fetching
3. **Overlay pattern**: Drawer views use `drawerFrom` location state

### GraphQL Invariants

1. **Fragment-first**: All types defined via GraphQL fragments
2. **Generated types**: Never manually define GraphQL types
3. **Subscription lifecycle**: Subscribe on mount, unsubscribe on unmount

### Component Invariants

1. **Screens vs Components**: Screens are page-level, components are reusable
2. **Naming convention**: `[Prefix][Entity][Suffix]` (e.g., `SuperAdminBookingActions`)
3. **State access**: Always use `useAppState()` and `useActions()` hooks
