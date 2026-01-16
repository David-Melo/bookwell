# Authentication — Supertokens

## Overview

The application uses **Supertokens** for authentication:

- `supertokens-auth-react`: ^0.49.1 (React integration)
- `supertokens-web-js`: ^0.15.0 (Core web SDK)

Authentication is handled via the backend NestJS API, which manages Supertokens sessions and JWT tokens.

---

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Frontend (bw-app)                         │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  SuperTokensWrapper                                          │
│       │                                                      │
│       ├─▶ Checks session on load                            │
│       │                                                      │
│       ├─▶ No session: Show GuestRoutes                      │
│       │       └─▶ GuestHome (Login form)                    │
│       │                                                      │
│       └─▶ Has session: Show authenticated routes            │
│               └─▶ SessionAuth guards protected content       │
│                                                              │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    Backend (bw-api)                          │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  NestJS API                                                  │
│       │                                                      │
│       ├─▶ /auth/* endpoints (Supertokens)                   │
│       │       ├─▶ Sign up                                    │
│       │       ├─▶ Sign in                                    │
│       │       ├─▶ Sign out                                   │
│       │       └─▶ Session refresh                            │
│       │                                                      │
│       └─▶ Returns JWT with Hasura claims                    │
│               ├─▶ x-hasura-user-id                          │
│               ├─▶ x-hasura-default-role                     │
│               └─▶ x-hasura-allowed-roles                    │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

---

## Configuration

### Environment Variables

```env
# .env
VITE_AUTH_API_HOST=https://ops.rockwellapp.com
VITE_APP_HOST=https://app.rockwellapp.com:5173
```

---

## Provider Setup

### App.tsx

```typescript
// src/App.tsx
import { SuperTokensWrapper } from "supertokens-auth-react"

function App() {
    const { loading } = useAppState(state => state)

    if (loading) return <Loader />

    return (
        <SuperTokensWrapper>
            <MantineProvider theme={DefaultTheme}>
                <Notifications position="top-right" />
                <ModalsProvider>
                    <NavigationWrapper />
                </ModalsProvider>
            </MantineProvider>
        </SuperTokensWrapper>
    )
}
```

### SessionAuth

Protected routes are wrapped with `SessionAuth`:

```typescript
// src/components/ui/AppShellLayout.tsx
import { SessionAuth } from "supertokens-auth-react/recipe/session"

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

---

## Auth State

### State Shape

```typescript
// src/state/app/state.ts
auth: {
    auhthorized: derived((state) => !!state.session_id),
    session_id: null,
    token: null,
    user_id: null,
    user_role: null,
}
```

### Profile State

```typescript
profile: null,  // UserFragment | null
user_name: derived((state) => 
    state.profile?.first_name 
        ? `${state.profile.first_name} ${state.profile.last_name}` 
        : 'Guest'
)
```

---

## Auth Flow

### Login Flow

1. User visits app → `SuperTokensWrapper` checks session
2. No session → Show `GuestRoutes` with login form
3. User submits credentials → Supertokens handles auth
4. On success → Session created, redirect to app
5. `NavigationWrapper` reacts to profile change
6. Profile loaded → Switch to `SuperAdminRoutes`

### Session Initialization

```typescript
// src/state/app/actions/initializeSubscriptions.ts
export const initializeSubscriptions: AsyncAction = async ({state, effects}) => {
    if (state.auth.user_id && state.auth.session_id) {
        effects.subscriptions.initialize({ auth: state.auth })
        state.online = true
    }
}
```

### Route Selection

```typescript
// src/components/navigation/NavigationWrapper.tsx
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
```

---

## Guest Screens

### GuestHome

Login/signup form component.

**Location**: `src/screens/guest/GuestHome.tsx`

### ResetPassword

Password reset flow.

**Location**: `src/screens/guest/ResetPassword.tsx`

### VerifyEmail

Email verification after signup.

**Location**: `src/screens/guest/VerifyEmail.tsx`

---

## Role-Based Access

### User Roles (from GraphQL types)

```typescript
export enum User_Roles_Enum {
    Superadmin = 'superadmin',
    Administrator = 'administrator',
    User = 'user',
    Guest = 'guest',
}
```

### User Types

```typescript
export enum User_Type_Enum {
    Booker = 'booker',
    Talent = 'talent',
    Operations = 'operations',
    Accounting = 'accounting',
    Marketing = 'marketing',
    Door = 'door',
}
```

### Route Sets by Role

| Role | Route Set |
|------|-----------|
| `superadmin` | `SuperAdminRoutes` |
| `administrator` | `SuperAdminRoutes` (or role-specific) |
| `user` | Role-specific routes (TBD) |
| `guest` / unauthenticated | `GuestRoutes` |

---

## Profile Menu

```typescript
// src/components/ui/shell/ProfileMenu.tsx
<Menu>
    <Menu.Target>
        <Avatar>{userName.charAt(0)}</Avatar>
    </Menu.Target>
    <Menu.Dropdown>
        <Menu.Label>{userName}</Menu.Label>
        <Menu.Item onClick={handleSignOut}>
            Sign Out
        </Menu.Item>
    </Menu.Dropdown>
</Menu>
```

---

## JWT Token Flow

### Token in GraphQL Requests

The JWT token is included in GraphQL WebSocket connections:

```typescript
// src/state/gql/index.ts
client = new SubscriptionClient(wsUrl, {
    reconnect: true,
    connectionParams: {
        headers: {
            'Authorization': `Bearer ${auth.token}`
        }
    }
})
```

### Token Update

When auth state changes, subscriptions are updated:

```typescript
updateClientAuth(newAuth: AppState['auth']) {
    // Check if auth changed
    if (Object.keys(updatedAuth).length) {
        auth = { ...auth, ...updatedAuth }
        this.updateClient()  // Reconnect with new token
    }
}
```

---

## Error Handling

### Session Expiry

```typescript
<SessionAuth
    onSessionExpired={() => {
        // Handle expired session
        // Could redirect to login or show modal
    }}
>
```

### Auth Errors

Auth errors are typically handled by Supertokens components. For custom error handling, check the Supertokens documentation.

---

## Testing Auth Locally

1. Ensure backend stack is running with Supertokens
2. Access app at `https://app.rockwellapp.com:5173`
3. Login with test credentials (see backend docs)
4. Check browser dev tools for session cookies

### Dev Notes

- SSL certificates required for local development
- Auth API runs on `https://ops.rockwellapp.com`
- Sessions are stored in HTTP-only cookies
