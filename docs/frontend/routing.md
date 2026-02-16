# Routing — React Router v7

> **See also**: [UI Hierarchy](./ui-hierarchy.md) for how route structure maps to role-based UI scoping and context inheritance.

## Overview

The application uses **React Router v7** (`react-router-dom ^7.6.0`) with a custom routing architecture that supports:

- Role-based route switching
- Overlay/drawer pattern for detail views
- Dynamic breadcrumbs
- Nested layouts for data loading
- Hierarchical context inheritance (parent IDs in nested routes)

---

## Route Configuration

### Route Types

Routes are defined as configuration objects in `src/routes/`:

```typescript
// src/components/navigation/NavContext.tsx
export type NavContextType = {
    routes: NavRoute[];       // Main routes
    overlays?: NavRoute[];    // Drawer overlay routes
    menu: RouteMenuItem[];    // Desktop navigation
    mobile: RouteMenuItem[];  // Mobile navigation
}
```

### Route Files

| File | Purpose |
|------|---------|
| `src/routes/GuestRoutes.tsx` | Unauthenticated routes (login, reset password) |
| `src/routes/SuperAdminRoutes.tsx` | Admin authenticated routes |

---

## Navigation Wrapper

The `NavigationWrapper` component handles route selection based on user role:

```typescript
// src/components/navigation/NavigationWrapper.tsx
export const NavigationWrapper: React.FC = () => {
    const reaction = useReaction()
    
    React.useEffect(() => {
        const dispose = reaction(
            (state) => state.profile,
            (profile) => {
                if (profile && profile.status === User_Status_Enum.Active) {
                    switch (profile.role) {
                        case 'superadmin':
                            setRoutes(superAdminRoutes)
                            break
                        default:
                            setRoutes(guestRoutes)
                            break
                    }
                } else {
                    setRoutes(guestRoutes)
                }
            },
            { immediate: true }
        )
        return dispose
    }, [])
    
    return (
        <NavContext.Provider value={routes}>
            <BrowserRouter>
                <NavigationRoutes />
            </BrowserRouter>
        </NavContext.Provider>
    )
}
```

---

## Route Tree

### SuperAdmin Routes

```
/
├── index → SuperAdminHome
├── users/ → SuperAdminUsers
├── calendar/ → SuperAdminBookingsCalendar
├── inbox/
│   ├── index → SuperAdminThreads
│   └── :threadId → SuperAdminThread
├── talent/
│   ├── index → SuperAdminTalents
│   └── :talentId/
│       ├── index → SuperAdminTalent
│       ├── guidelines → SuperAdminTalentGuidelines
│       ├── blackouts → SuperAdminTalentBlackouts
│       └── documents → SuperAdminTalentDocuments
├── bookings/
│   ├── index → SuperAdminBookings
│   └── :bookingId/
│       ├── index → SuperAdminBooking
│       └── guidelines → SuperAdminBookingGuidelines
├── tenants/
│   ├── index → SuperAdminTenants
│   └── :id → SuperAdminTenant
├── venues/
│   ├── index → SuperAdminVenues
│   └── :venueId/
│       ├── index → SuperAdminVenue
│       ├── users → SuperAdminVenueUsers
│       ├── guidelines → SuperAdminVenueGuidelines
│       ├── bookings/
│       │   ├── index → SuperAdminVenueBookings
│       │   └── :bookingId/
│       │       ├── index → SuperAdminVenueBooking
│       │       └── guidelines → SuperAdminVenueBookingGuidelines
│       └── areas/
│           ├── index → SuperAdminVenueAreas
│           └── :areaId/
│               ├── index → SuperAdminVenueArea
│               └── guidelines → SuperAdminVenueAreaGuidelines
└── * → NotFound
```

### Guest Routes

```
/
├── index → GuestHome (Login)
├── auth → GuestHome
├── auth/reset-password → ResetPassword
├── auth/verify-email → CustomEmailVerification
└── * → NotFound
```

---

## Layout Components

### AppShellLayout

Main authenticated layout wrapping all admin routes:

```typescript
// src/components/ui/AppShellLayout.tsx
<AppShell header={{ height: 80 }} navbar={{ ... }}>
    <AppShell.Header>
        {/* Logo, navigation, profile menu */}
    </AppShell.Header>
    
    <AppShell.Navbar>
        {/* Mobile navigation */}
    </AppShell.Navbar>
    
    <AppShell.Main>
        <SessionAuth>
            <AnimatePresence>
                <Outlet />
            </AnimatePresence>
        </SessionAuth>
    </AppShell.Main>
</AppShell>
```

### Portal

Wrapper for route sections (passes through children):

```typescript
// src/components/navigation/Portal.tsx
export const Portal = () => <Outlet />
```

### Entity Layouts

Data-loading wrappers for detail views:

```typescript
// src/components/superadmin/bookings/SuperAdminBookingLayout.tsx
export function SuperAdminBookingLayout() {
    const { bookingId } = useParams()
    const { loading, currentItem, errors } = useAppState().bookings
    const { subscribeToItem, unsubscribeFromItem } = useActions().bookings

    React.useEffect(() => {
        subscribeToItem({ id: bookingId })
        return () => unsubscribeFromItem()
    }, [bookingId])

    if (loading || !currentItem) return <Loader />

    return (
        <React.Fragment>
            <ModuleErrors errors={errors} />
            <Outlet />
        </React.Fragment>
    )
}
```

---

## Overlay/Drawer Pattern

### How It Works

1. **List view click** navigates with `drawerFrom` state:
   ```typescript
   navigate(`/bookings/${id}`, { state: { drawerFrom: location } })
   ```

2. **NavigationRoutes** checks for `drawerFrom`:
   ```typescript
   const state = location.state as LocationState
   const hasBackground = !!state?.drawerFrom
   
   const background = useRoutes(routes, state?.drawerFrom ?? location)
   const overlay = useRoutes(overlays || [], location)
   
   return (
       <>
           {background}
           {hasBackground ? overlay : null}
       </>
   )
   ```

3. **Result**: List stays visible behind drawer

### RouteDrawer Component

```typescript
// src/components/navigation/RouteDrawer.tsx
export const RouteDrawer = () => {
    const navigate = useNavigate()
    const location = useLocation()
    
    const handleClose = () => {
        const drawerFrom = location.state?.drawerFrom
        if (drawerFrom) {
            navigate(drawerFrom)
        } else {
            navigate(-1)
        }
    }
    
    return (
        <Drawer opened onClose={handleClose}>
            <Outlet />
        </Drawer>
    )
}
```

### Overlay Route Configuration

```typescript
// In SuperAdminRoutes.tsx
overlays: [
    {
        path: "/bookings/:bookingId",
        element: <RouteDrawer />,
        children: [
            {
                element: <SuperAdminBookingLayout />,
                children: [
                    { index: true, element: <SuperAdminBookingOverlay /> },
                    { path: "guidelines", element: <SuperAdminBookingGuidelinesOverlay /> },
                ]
            }
        ],
    },
    // ... more overlays
]
```

---

## Breadcrumbs

### Configuration

Routes can specify breadcrumb text or components:

```typescript
{
    path: ":bookingId",
    element: <SuperAdminBookingLayout />,
    children: [
        { 
            index: true, 
            element: <SuperAdminBooking />, 
            breadcrumb: SuperAdminBookingBreadCrumb  // Component
        },
        { 
            path: "guidelines", 
            element: <SuperAdminBookingGuidelines />, 
            breadcrumb: 'Guidelines'  // String
        }
    ]
}
```

### Dynamic Breadcrumb Component

```typescript
// src/components/superadmin/bookings/SuperAdminBookingBreadcrumb.tsx
import { useAppState } from 'src/state'
import { BreadcrumbComponentProps } from 'use-react-router-breadcrumbs'

export function SuperAdminBookingBreadCrumb({}: BreadcrumbComponentProps) {
    const { currentItem } = useAppState().bookings
    
    if (!currentItem) return <span>Booking</span>
    
    return (
        <span>
            {`${currentItem.talent?.name || 'Unassigned'} ${formatDate(currentItem.date)}`}
        </span>
    )
}
```

### BreadCrumbs Component

```typescript
// src/components/navigation/BreadCrumbs.tsx
import useBreadcrumbs from 'use-react-router-breadcrumbs'

export const BreadCrumbs = () => {
    const { routes } = React.useContext(NavContext)
    const breadcrumbs = useBreadcrumbs(routes, {
        excludePaths: ['/']
    })
    
    return (
        <MantineBreadcrumbs>
            {breadcrumbs.map(({ match, breadcrumb }) => (
                <Link key={match.pathname} to={match.pathname}>
                    {breadcrumb}
                </Link>
            ))}
        </MantineBreadcrumbs>
    )
}
```

---

## Navigation Menu

### Menu Configuration

```typescript
// In route config
menu: [
    { to: '/', label: 'Home', icon: Icons.home },
    { to: '/inbox', label: 'Inbox', icon: Icons.inbox },
    { to: '/bookings', label: 'Bookings', icon: Icons.location },
    { to: '/calendar', label: 'Calendar', icon: Icons.calendar },
    { to: '/venues', label: 'Venues', icon: Icons.tenants },
    { to: '/talent', label: 'Talent', icon: Icons.user },
    { to: '/users', label: 'Users', icon: Icons.user },
],
mobile: [
    { to: '/', label: 'Home', icon: Icons.home },
    { to: '/bookings', label: 'Bookings', icon: Icons.location },
    { to: '/users', label: 'Users', icon: Icons.user },
]
```

### Navigation Components

| Component | Location | Description |
|-----------|----------|-------------|
| `TopBarNavButton` | `src/components/ui/shell/TopBarNavButton.tsx` | Desktop horizontal nav |
| `SideBarNavButton` | `src/components/ui/shell/SideBarNavButton.tsx` | Mobile sidebar nav |

---

## Protected Routes

### SessionAuth

Supertokens provides route protection:

```typescript
// In AppShellLayout
<AppShell.Main>
    <SessionAuth
        onSessionExpired={() => {
            alert('SessionExpired')
        }}
    >
        <Outlet />
    </SessionAuth>
</AppShell.Main>
```

### Role-Based Routes

Route switching happens at the `NavigationWrapper` level based on `profile.role`.

---

## Adding a New Route

### 1. Create Screen Component

```typescript
// src/screens/superadmin/entities/SuperAdminEntities.tsx
export function SuperAdminEntities() {
    return (
        <PageLayout header={<PageHeader title="Entities" />}>
            {/* Content */}
        </PageLayout>
    )
}
```

### 2. Create Layout (for detail routes)

```typescript
// src/components/superadmin/entities/SuperAdminEntityLayout.tsx
export function SuperAdminEntityLayout() {
    const { entityId } = useParams()
    const { subscribeToItem, unsubscribeFromItem } = useActions().entities
    
    React.useEffect(() => {
        subscribeToItem({ id: entityId })
        return () => unsubscribeFromItem()
    }, [entityId])
    
    // ...loading checks
    
    return <Outlet />
}
```

### 3. Add Route Configuration

```typescript
// In SuperAdminRoutes.tsx
{
    path: "entities",
    element: <Portal />,
    breadcrumb: "Entities",
    children: [
        { index: true, element: <SuperAdminEntities /> },
        {
            path: ":entityId",
            element: <SuperAdminEntityLayout />,
            children: [
                { index: true, element: <SuperAdminEntity />, breadcrumb: SuperAdminEntityBreadCrumb }
            ]
        }
    ]
}
```

### 4. Add Overlay Route (optional)

```typescript
// In overlays array
{
    path: "/entities/:entityId",
    element: <RouteDrawer />,
    children: [
        {
            element: <SuperAdminEntityLayout />,
            children: [
                { index: true, element: <SuperAdminEntityOverlay /> }
            ]
        }
    ],
}
```

### 5. Add Menu Item

```typescript
menu: [
    // ...existing
    { to: '/entities', label: 'Entities', icon: Icons.entity },
]
```
