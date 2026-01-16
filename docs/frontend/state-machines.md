# State Machines — XState

## Overview

The application uses **XState** (v5.23.0) for complex state management with finite state machines. Currently implemented for the booking status workflow.

---

## Architecture

### Location

```
src/machines/
├── bookingStatus.machine.ts   # Machine definition
├── bookingStatus.types.ts     # Types and metadata
└── README.md                  # Machine documentation
```

### React Integration

Uses `@xstate/react` (v6.0.0) for React hooks:

```typescript
import { useMachine } from '@xstate/react'
```

---

## Booking Status Machine

### State Diagram

```
                    ┌───────────┐
                    │   draft   │
                    └─────┬─────┘
                          │
           ┌──────────────┼──────────────┐
           │ OFFER        │              │ CANCEL
           ▼              │              ▼
     ┌─────────┐          │        ┌───────────┐
     │ offered │          │        │ cancelled │ (final)
     └────┬────┘          │        └───────────┘
          │               │
    ┌─────┼─────┐         │
    │ ACCEPT    │ DECLINE │
    ▼           ▼         │
┌──────────┐ ┌──────────┐ │
│ accepted │ │ declined │ │ (final)
└────┬─────┘ └──────────┘ │
     │                    │
     │ COMPLETE           │ CANCEL
     ▼                    ▼
┌───────────┐       ┌─────────────┐
│ completed │       │ cancellation│ (final)
└─────┬─────┘       └─────────────┘
      │
      │ INVOICE
      ▼
┌──────────┐
│ invoiced │
└────┬─────┘
     │
     │ PAY
     ▼
┌────────┐
│  paid  │ (final)
└────────┘
```

### States

| State | Description | Final? |
|-------|-------------|--------|
| `draft` | Initial state, booking created | No |
| `offered` | Offer sent to talent | No |
| `accepted` | Talent accepted | No |
| `declined` | Talent declined | Yes |
| `cancelled` | Cancelled before acceptance | Yes |
| `cancellation` | Cancelled after acceptance | Yes |
| `completed` | Event completed | No |
| `invoiced` | Invoice sent | No |
| `paid` | Payment received | Yes |

### Events

| Event | From States | To State | Guard |
|-------|-------------|----------|-------|
| `OFFER` | draft | offered | canOfferBooking |
| `CANCEL` | draft, accepted | cancelled/cancellation | canCancelBooking |
| `ACCEPT` | offered | accepted | canRespondToOffer |
| `DECLINE` | offered | declined | canRespondToOffer |
| `COMPLETE` | accepted | completed | canCompleteBooking |
| `INVOICE` | completed | invoiced | canInvoiceBooking |
| `PAY` | invoiced | paid | canMarkPaid |

---

## Machine Definition

```typescript
// src/machines/bookingStatus.machine.ts
import { setup } from 'xstate'
import { Booking_Status_Enum } from '../state/gql/_types'

export function createBookingStatusMachine(updateBooking: UpdateBookingFn) {
    return setup({
        types: {
            context: {} as BookingStatusContext,
            events: {} as BookingStatusEvent,
            input: {} as BookingStatusInput,
        },
        guards,
        actions: {
            updateBookingStatus: async ({ context }, params) => {
                await updateBooking({
                    id: context.currentBooking.id,
                    _set: { status: params.newStatus },
                })
            },
        },
    }).createMachine({
        id: 'bookingStatus',
        
        context: ({ input }) => ({
            currentUser: input.currentUser,
            currentBooking: input.currentBooking,
        }),
        
        initial: 'getInitialState',
        
        states: {
            getInitialState: {
                always: [
                    { guard: ({ context }) => context.currentBooking?.status === 'offered', target: 'offered' },
                    // ... more guards
                    { target: 'draft' },
                ],
            },
            
            draft: {
                on: {
                    OFFER: {
                        target: 'offered',
                        guard: 'canOfferBooking',
                        actions: { type: 'updateBookingStatus', params: { newStatus: 'offered' } },
                    },
                    CANCEL: { ... },
                },
            },
            
            // ... more states
        },
    })
}
```

---

## Guards

Guards control when transitions are allowed based on user permissions and booking state.

### Guard Definitions

```typescript
// src/machines/bookingStatus.machine.ts
const guards = {
    canOfferBooking: ({ context }) => {
        if (!context.currentBooking) return false
        const booking = context.currentBooking
        const hasRequiredFields = !!(booking.venue_id && booking.area_id && booking.talent_id && booking.date)
        
        if (!context.currentUser) return false
        const isAdminOrBooker = (
            context.currentUser.role === 'administrator' ||
            context.currentUser.role === 'superadmin' ||
            context.currentUser.type === 'booker'
        )
        
        return hasRequiredFields && isAdminOrBooker
    },
    
    canRespondToOffer: ({ context }) => {
        // Admin or assigned talent
        const isAdmin = context.currentUser.role === 'superadmin' || context.currentUser.role === 'administrator'
        const isTalent = context.currentUser.id === context.currentBooking.talent_id
        return isAdmin || isTalent
    },
    
    // ... more guards
}
```

### Permission Tables

#### Role Permissions

```typescript
// src/machines/bookingStatus.types.ts
export const ROLE_PERMISSIONS = {
    [User_Roles_Enum.Superadmin]: {
        OFFER: true, CANCEL: true, ACCEPT: true, DECLINE: true,
        COMPLETE: true, INVOICE: true, PAY: true,
    },
    [User_Roles_Enum.Administrator]: {
        OFFER: true, CANCEL: true, ACCEPT: true, DECLINE: true,
        COMPLETE: true, INVOICE: true, PAY: true,
    },
    [User_Roles_Enum.User]: {
        ACCEPT: true, DECLINE: true,
    },
    [User_Roles_Enum.Guest]: {},
}
```

#### Type Permissions

```typescript
export const TYPE_PERMISSIONS = {
    [User_Type_Enum.Booker]: { OFFER: true, CANCEL: true },
    [User_Type_Enum.Talent]: { ACCEPT: true, DECLINE: true },
    [User_Type_Enum.Operations]: { OFFER: true, CANCEL: true, COMPLETE: true },
    [User_Type_Enum.Accounting]: { INVOICE: true, PAY: true },
    [User_Type_Enum.Marketing]: {},
    [User_Type_Enum.Door]: {},
}
```

---

## Types

```typescript
// src/machines/bookingStatus.types.ts

// Context (machine state data)
export interface BookingStatusContext {
    currentUser: UserFragment | null
    currentBooking: BookingFragment | null
}

// Events (triggers)
export type BookingStatusEvent =
    | { type: 'OFFER' }
    | { type: 'CANCEL' }
    | { type: 'ACCEPT' }
    | { type: 'DECLINE' }
    | { type: 'COMPLETE' }
    | { type: 'INVOICE' }
    | { type: 'PAY' }

// Input (initialization)
export interface BookingStatusInput {
    currentUser: UserFragment | null
    currentBooking: BookingFragment | null
}

// Update function type
export type UpdateBookingFn = (params: {
    id: string
    _set: { status: Booking_Status_Enum }
}) => Promise<BookingFragment | null>
```

---

## Transition Metadata

UI metadata for rendering transition buttons:

```typescript
// src/machines/bookingStatus.types.ts
export const TRANSITION_METADATA = {
    OFFER: {
        event: 'OFFER',
        label: 'Send Offer',
        color: 'blue',
        variant: 'filled',
        description: 'Send booking offer to talent',
    },
    CANCEL: {
        event: 'CANCEL',
        label: 'Cancel',
        color: 'red',
        variant: 'outline',
        description: 'Cancel this booking',
    },
    // ... more
}
```

---

## React Component

```typescript
// src/components/bookings/BookingStatusMachine.tsx
import { useMachine } from '@xstate/react'
import { createBookingStatusMachine } from '../../machines/bookingStatus.machine'

export const BookingStatusMachine: React.FC<Props> = ({
    onTransition,
    spacing = 'sm',
    buttonSize = 'sm',
    showStatusBadge = true,
    showDescriptions = false,
}) => {
    const currentUser = useAppState(state => state.profile)
    const { currentItem: currentBooking } = useAppState().bookings
    const { updateItem } = useActions().bookings
    
    // Wrap update action
    const wrappedUpdateItem = React.useCallback(
        async (params) => await updateItem(params) || null,
        [updateItem]
    )
    
    // Create machine
    const machine = React.useMemo(
        () => createBookingStatusMachine(wrappedUpdateItem),
        [wrappedUpdateItem, currentBooking?.id]
    )
    
    // Initialize machine
    const [state, send] = useMachine(machine, {
        input: { currentUser, currentBooking },
    })
    
    // Get available transitions
    const allEventTypes = ['OFFER', 'CANCEL', 'ACCEPT', 'DECLINE', 'COMPLETE', 'INVOICE', 'PAY']
    const nextEvents = allEventTypes.filter(eventType => state.can({ type: eventType }))
    
    // Render transition buttons
    return (
        <Stack gap={spacing}>
            {showStatusBadge && (
                <Group>
                    <Text>Current Status:</Text>
                    <Badge>{state.value}</Badge>
                </Group>
            )}
            
            <Group gap={spacing}>
                {nextEvents.map(eventType => {
                    const metadata = TRANSITION_METADATA[eventType]
                    return (
                        <Button
                            key={eventType}
                            color={metadata.color}
                            variant={metadata.variant}
                            onClick={() => send({ type: eventType })}
                        >
                            {metadata.label}
                        </Button>
                    )
                })}
            </Group>
        </Stack>
    )
}
```

---

## Usage

```typescript
// In a booking detail screen
import { BookingStatusMachine } from 'src/components/bookings'

<BookingStatusMachine
    showStatusBadge={true}
    showDescriptions={true}
    buttonSize="md"
    spacing="md"
/>
```

---

## Adding a New State Machine

### 1. Create Types File

```typescript
// src/machines/[name].types.ts
export interface [Name]Context {
    // Context data
}

export type [Name]Event =
    | { type: 'EVENT_A' }
    | { type: 'EVENT_B' }

export interface [Name]Input {
    // Initialization data
}
```

### 2. Create Machine File

```typescript
// src/machines/[name].machine.ts
import { setup } from 'xstate'

export function create[Name]Machine(/* dependencies */) {
    return setup({
        types: {
            context: {} as [Name]Context,
            events: {} as [Name]Event,
            input: {} as [Name]Input,
        },
        guards: { /* ... */ },
        actions: { /* ... */ },
    }).createMachine({
        id: '[name]',
        initial: 'initial',
        context: ({ input }) => ({ /* ... */ }),
        states: {
            initial: { /* ... */ },
            // ... more states
        },
    })
}
```

### 3. Create React Component

```typescript
// src/components/[domain]/[Name]Machine.tsx
import { useMachine } from '@xstate/react'
import { create[Name]Machine } from '../../machines/[name].machine'

export const [Name]Machine: React.FC = () => {
    const machine = React.useMemo(() => create[Name]Machine(/* ... */), [])
    const [state, send] = useMachine(machine, { input: { /* ... */ } })
    
    return (
        // Render based on state
    )
}
```

---

## Best Practices

### Machine Design

1. **Keep machines focused** - One concern per machine
2. **Use descriptive state names** - `loadingData` vs `loading`
3. **Define all transitions explicitly** - No implicit transitions
4. **Use guards for conditional logic** - Don't check conditions in actions

### React Integration

1. **Memoize machine creation** - Recreate only when necessary
2. **Pass dependencies as machine input** - Not through closures
3. **Use `state.can()` to check transitions** - Before rendering buttons
4. **Handle errors in actions** - Show notifications on failure

### Testing

1. **Test guards separately** - Unit test permission logic
2. **Test transitions** - Verify state changes
3. **Test action effects** - Mock external calls
