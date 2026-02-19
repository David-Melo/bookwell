# State Machines — XState

## Overview

The application uses **XState** (v5.23.0) for complex state management with finite state machines. Currently implemented for the booking status workflow (v2).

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

## Booking Status Machine (v2)

### State Diagram

```
                         ┌───────────┐
                         │   draft   │◄── REASSIGN (from declined, cancellation_approved, noshow)
                         └─────┬─────┘
                               │
                ┌──────────────┼──────────────┐
                │ OFFER                       │ CANCEL
                ▼                             ▼
          ┌─────────┐                   ┌───────────┐
          │ offered │                   │ cancelled │ (final)
          └────┬────┘                   └───────────┘
               │
         ┌─────┼─────┐
         │ ACCEPT    │ DECLINE
         ▼           ▼
   ┌──────────┐ ┌──────────┐
   │ accepted │ │ declined │── REASSIGN ──► draft
   └────┬─────┘ └──────────┘
        │
        ├── TALENT_CANCEL ──► talent_cancelled
        │                       ├── APPROVE ──► cancellation_approved ── REASSIGN ──► draft
        │                       └── DENY ──► cancellation_denied ── WILL_NOSHOW ──► noshow ── REASSIGN ──► draft
        │
        ├── VENUE_CANCEL ──► venue_cancelled
        │                       ├── CONFIRM ──► cancellation (final)
        │                       └── INVOICE ──► invoiced
        │
        └── ADVANCE ──► advanced
                          ├── TALENT_CANCEL ──► talent_cancelled
                          ├── VENUE_CANCEL ──► venue_cancelled
                          └── START ──► active ── COMPLETE ──► completed ── INVOICE ──► invoiced
                                                                                          │
                                                                                     PAY ──► paid
                                                                                               │
                                                                                          PAY_OUT ──► paid_out (final)
```

### States

| State | Description | Final? |
|-------|-------------|--------|
| `draft` | Initial state, booking created | No |
| `offered` | Offer sent to talent | No |
| `declined` | Talent declined (can reassign) | No |
| `accepted` | Talent accepted | No |
| `talent_cancelled` | Talent requested cancellation | No |
| `cancellation_approved` | Cancellation approved (can reassign) | No |
| `cancellation_denied` | Cancellation denied | No |
| `noshow` | Talent no-show (can reassign) | No |
| `venue_cancelled` | Venue cancelled (confirm or invoice) | No |
| `advanced` | Pre-event staging | No |
| `active` | Event in progress | No |
| `completed` | Event completed | No |
| `invoiced` | Invoice sent | No |
| `paid` | Payment received | No |
| `cancelled` | Cancelled from draft | Yes |
| `cancellation` | Venue cancellation confirmed | Yes |
| `paid_out` | Talent paid out | Yes |

### Events

| Event | From States | To State | Guard |
|-------|-------------|----------|-------|
| `OFFER` | draft | offered | canOfferBooking |
| `CANCEL` | draft | cancelled | canCancelBooking |
| `ACCEPT` | offered | accepted | canRespondToOffer |
| `DECLINE` | offered | declined | canRespondToOffer |
| `REASSIGN` | declined, cancellation_approved, noshow | draft | canReassign |
| `TALENT_CANCEL` | accepted, advanced | talent_cancelled | canTalentCancel |
| `VENUE_CANCEL` | accepted, advanced | venue_cancelled | canVenueCancel |
| `APPROVE` | talent_cancelled | cancellation_approved | canApproveOrDeny |
| `DENY` | talent_cancelled | cancellation_denied | canApproveOrDeny |
| `WILL_NOSHOW` | cancellation_denied | noshow | canWillNoshow |
| `ADVANCE` | accepted | advanced | canAdvance |
| `START` | advanced | active | canStart |
| `CONFIRM` | venue_cancelled | cancellation | canConfirm |
| `COMPLETE` | active | completed | canCompleteBooking |
| `INVOICE` | completed, venue_cancelled | invoiced | canInvoiceBooking |
| `PAY` | invoiced | paid | canMarkPaid |
| `PAY_OUT` | paid | paid_out | canPayOut |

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
                    { guard: ..., target: 'offered' },
                    // ... hydration for all 17 states
                    { target: 'draft' }, // default
                ],
            },

            draft: {
                on: {
                    OFFER: { target: 'offered', guard: 'canOfferBooking', actions: ... },
                    CANCEL: { target: 'cancelled', guard: 'canCancelBooking', actions: ... },
                },
            },

            // ... 14 more states + 3 finals
        },
    })
}
```

---

## Guards

Guards control when transitions are allowed based on user permissions and booking state.

### Guard Definitions

| Guard | Events | Logic |
|-------|--------|-------|
| `canOfferBooking` | OFFER | Admin/Booker + required fields |
| `canCancelBooking` | CANCEL | Admin, Booker, or Operations |
| `canRespondToOffer` | ACCEPT, DECLINE | Admin or assigned talent |
| `canTalentCancel` | TALENT_CANCEL | Admin or assigned talent |
| `canVenueCancel` | VENUE_CANCEL | Admin, Booker, or Operations |
| `canApproveOrDeny` | APPROVE, DENY | Admin, Booker, or Operations |
| `canWillNoshow` | WILL_NOSHOW | Admin only |
| `canReassign` | REASSIGN | Admin, Booker, or Operations |
| `canAdvance` | ADVANCE | Admin, Booker, or Operations |
| `canStart` | START | Admin or Operations |
| `canConfirm` | CONFIRM | Admin, Booker, or Operations |
| `canCompleteBooking` | COMPLETE | Admin or Operations |
| `canInvoiceBooking` | INVOICE | Admin or Accounting |
| `canMarkPaid` | PAY | Admin or Accounting |
| `canPayOut` | PAY_OUT | Admin or Accounting |

### Permission Tables

#### Role Permissions

```typescript
// src/machines/bookingStatus.types.ts
export const ROLE_PERMISSIONS = {
    [User_Roles_Enum.Superadmin]: { /* all 17 events */ },
    [User_Roles_Enum.Administrator]: { /* all 17 events */ },
    [User_Roles_Enum.User]: { ACCEPT: true, DECLINE: true, TALENT_CANCEL: true },
    [User_Roles_Enum.Guest]: {},
}
```

#### Type Permissions

```typescript
export const TYPE_PERMISSIONS = {
    [User_Type_Enum.Booker]: {
        OFFER: true, CANCEL: true, VENUE_CANCEL: true, APPROVE: true,
        DENY: true, REASSIGN: true, ADVANCE: true, CONFIRM: true,
    },
    [User_Type_Enum.Talent]: { ACCEPT: true, DECLINE: true, TALENT_CANCEL: true },
    [User_Type_Enum.Operations]: {
        OFFER: true, CANCEL: true, VENUE_CANCEL: true, APPROVE: true,
        DENY: true, REASSIGN: true, ADVANCE: true, START: true,
        COMPLETE: true, CONFIRM: true,
    },
    [User_Type_Enum.Accounting]: { INVOICE: true, PAY: true, PAY_OUT: true },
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

// Events (17 triggers)
export type BookingStatusEvent =
    | { type: 'OFFER' }
    | { type: 'CANCEL' }
    | { type: 'ACCEPT' }
    | { type: 'DECLINE' }
    | { type: 'TALENT_CANCEL' }
    | { type: 'VENUE_CANCEL' }
    | { type: 'APPROVE' }
    | { type: 'DENY' }
    | { type: 'WILL_NOSHOW' }
    | { type: 'REASSIGN' }
    | { type: 'ADVANCE' }
    | { type: 'START' }
    | { type: 'CONFIRM' }
    | { type: 'COMPLETE' }
    | { type: 'INVOICE' }
    | { type: 'PAY' }
    | { type: 'PAY_OUT' }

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
    OFFER: { label: 'Send Offer', color: 'blue', variant: 'filled' },
    CANCEL: { label: 'Cancel', color: 'red', variant: 'outline' },
    ACCEPT: { label: 'Accept', color: 'green', variant: 'filled' },
    DECLINE: { label: 'Decline', color: 'red', variant: 'light' },
    TALENT_CANCEL: { label: 'Talent Cancel', color: 'orange', variant: 'filled' },
    VENUE_CANCEL: { label: 'Venue Cancel', color: 'orange', variant: 'outline' },
    APPROVE: { label: 'Approve Cancellation', color: 'green', variant: 'filled' },
    DENY: { label: 'Deny Cancellation', color: 'red', variant: 'filled' },
    WILL_NOSHOW: { label: 'No Show', color: 'red', variant: 'filled' },
    REASSIGN: { label: 'Reassign', color: 'blue', variant: 'light' },
    ADVANCE: { label: 'Advance', color: 'blue', variant: 'filled' },
    START: { label: 'Start', color: 'teal', variant: 'filled' },
    CONFIRM: { label: 'Confirm Cancellation', color: 'red', variant: 'filled' },
    COMPLETE: { label: 'Mark Complete', color: 'teal', variant: 'filled' },
    INVOICE: { label: 'Send Invoice', color: 'indigo', variant: 'filled' },
    PAY: { label: 'Mark Paid', color: 'green', variant: 'filled' },
    PAY_OUT: { label: 'Pay Out', color: 'green', variant: 'filled' },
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

    const wrappedUpdateItem = React.useCallback(
        async (params) => await updateItem(params) || null,
        [updateItem]
    )

    const machine = React.useMemo(
        () => createBookingStatusMachine(wrappedUpdateItem),
        [wrappedUpdateItem, currentBooking?.id]
    )

    const [state, send] = useMachine(machine, {
        input: { currentUser, currentBooking },
    })

    // Enabled actions: transitions the user can fire right now
    const allEventTypes = [
        'OFFER', 'CANCEL', 'ACCEPT', 'DECLINE', 'TALENT_CANCEL',
        'VENUE_CANCEL', 'APPROVE', 'DENY', 'WILL_NOSHOW', 'REASSIGN',
        'ADVANCE', 'START', 'CONFIRM', 'COMPLETE', 'INVOICE', 'PAY', 'PAY_OUT',
    ]
    const nextEvents = allEventTypes.filter(eventType => state.can({ type: eventType }))

    // Blocked diagnostics: only show transitions relevant to the user's type/role.
    // Uses TYPE_PERMISSIONS and ROLE_PERMISSIONS so users never see
    // blocked actions outside their scope (e.g., talent won't see VENUE_CANCEL).
    const blockedTransitions = diagnostics.filter(d => {
        if (d.canTransition) return false
        if (!currentUser) return false
        const typePerms = TYPE_PERMISSIONS[currentUser.type]
        const rolePerms = ROLE_PERMISSIONS[currentUser.role]
        return typePerms[d.event] === true || rolePerms[d.event] === true
    })

    // Final states: cancelled, cancellation, paid_out
    const isFinalState = nextEvents.length === 0 &&
        ['cancelled', 'cancellation', 'paid_out'].includes(state.value)

    return (
        <Stack gap={spacing}>
            {showStatusBadge && <Badge color={getStatusBadgeColor(state.value)}>{state.value}</Badge>}
            {/* Render enabled action buttons + scoped blocked diagnostics */}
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
5. **Scope diagnostics to the user** - Filter blocked transition diagnostics using `TYPE_PERMISSIONS` and `ROLE_PERMISSIONS` so users only see relevant blocked actions, not every possible transition for the state

### Testing

1. **Test guards separately** - Unit test permission logic
2. **Test transitions** - Verify state changes
3. **Test action effects** - Mock external calls
