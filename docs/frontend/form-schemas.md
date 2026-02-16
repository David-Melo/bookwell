# Form Schemas — Dynamic CRUD Forms

## Overview

**FormSchemas** provide a declarative, type-safe way to build forms for creating and editing data. Combined with `FormDrawer` and `FieldRenderer`, they enable **code-generative CRUD operations** where you define a configuration object and the system dynamically renders validated forms.

### Why FormSchemas?

> **The core rationale:** FormSchemas enable **code-generative CRUD forms with zero manual form coding**. Instead of writing custom form JSX with individual field components, validation logic, and submission handlers, you define a schema and let the system handle everything.

**Benefits:**

| Without FormSchemas | With FormSchemas |
|---------------------|------------------|
| Write custom JSX for each form | Define a config object |
| Manually wire up validation | Automatic Yup validation from schema |
| Handle create/update modes separately | Single schema, auto mode detection |
| Custom submission handlers per form | Generic handlers in FormDrawer |
| Inconsistent form styling | Consistent rendering everywhere |
| Duplicate code for similar forms | Reusable field type components |

**How it works:**

```
┌─────────────────────────────────────────────────────────────────────────┐
│                   CODE-GENERATIVE FORM PATTERN                          │
│                                                                         │
│   1. Define FormSchema with fields, validation, and groups             │
│   2. FormDrawer auto-detects create vs update mode                     │
│   3. buildFormConfig() generates Yup validation from schema            │
│   4. FieldRenderer dynamically renders all field types                 │
│   5. FormDrawer handles submission, errors, and notifications          │
│                                                                         │
│   Result: Complete CRUD forms with ZERO manual form coding             │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          FORM SYSTEM LAYERS                             │
│                                                                         │
│   *Schemas.tsx     →  FormSchema definition (fields, validation)       │
│   *Actions.tsx     →  Drawer wrappers with state module integration    │
│   FormDrawer.tsx   →  Generic form container (Formik, modes, submit)   │
│   FieldRenderer.tsx→  Dynamic field rendering by type                  │
│   forms.ts         →  Utilities (buildFormConfig, validation)          │
└─────────────────────────────────────────────────────────────────────────┘
```

### File Locations

```
src/
├── components/
│   ├── forms/
│   │   ├── FormDrawer.tsx          # Generic form container
│   │   ├── FieldRenderer.tsx       # Dynamic field rendering
│   │   ├── Forms.module.css        # Form styling
│   │   ├── GenericUserSelect.tsx   # Custom select component
│   │   ├── SuperAdminVenueSelect.tsx
│   │   ├── VenueAreaSelect.tsx
│   │   ├── RecurringBookingConfig.tsx
│   │   ├── AssetUpload.tsx
│   │   └── DateTimePickerInput.tsx
│   └── superadmin/
│       └── bookings/
│           ├── SuperAdminBookingActions.tsx   # Create/Edit drawers
│           └── SuperAdminBookingSchemas.tsx   # Form field definitions
├── utils/
│   └── forms.ts                    # FormSchema types and utilities
```

---

## FormSchema Structure

### Type Definition

```typescript
// src/utils/forms.ts

export type FormFieldType =
    | 'text' | 'textarea' | 'email' | 'number' | 'boolean' | 'toggle'
    | 'date-picker' | 'time-picker' | 'date-time-picker'
    | 'tenant-status-enum' | 'superadmin-booking-status-enum' | '...-enum'
    | 'superadmin-venue-select' | 'venue-area-select' | '...-select'
    | 'multi-select' | 'color-picker' | 'asset-upload'
    // ... 40+ field types

export type FormSchemaField = {
    label: string;              // Display label
    type: FormFieldType;        // Input component type
    grid?: number;              // Grid column span (1-12)
    group?: string;             // Group for multi-step forms
    validation: {               // Yup validation config
        required?: { value: boolean; message: string };
        type?: { value: 'string' | 'number'; message: string };
        email?: { message: string };
        // ...other validators
    };
    default?: string | number;  // Default value
    editable?: boolean;         // Can edit in update mode?
    disabled?: boolean;         // Always disabled?
    help?: string;              // Help text
    divider?: boolean;          // Show divider after field
    hideLabel?: boolean;        // Hide label (for custom UIs)
    skipRender?: boolean;       // Skip in renderer (hidden fields)
}

export type FormSchema<T> = {
    id: string;                 // Schema identifier
    title: string;              // Form title (for notifications)
    groups?: {                  // Multi-step form groups
        [key: string]: { label: string }
    };
    fields: {                   // Field definitions
        [key in keyof T]: FormSchemaField
    };
}
```

### Schema Example

```typescript
// src/components/superadmin/bookings/SuperAdminBookingSchemas.tsx

import { FormSchema } from "src/utils/forms"
import { BookingFragment } from "src/state/gql/_types"

// Type for create payload (omit auto-generated fields)
export type SuperAdminBookingCreateFragment = Omit<BookingFragment, 
    'id' | 'status' | 'created_at' | 'updated_at' | 'created_by_user' | 'updated_by_user'
>

export const SuperAdminBookingCreateSchema: FormSchema<SuperAdminBookingCreateFragment> = {
    id: "booking",
    title: "Booking",
    groups: {
        default: { label: 'Details' },
        recurring: { label: 'Repeat' }
    },
    fields: {
        venue_id: {
            group: 'default',
            label: "Venue",
            type: "superadmin-booking-venue-select",  // Custom select component
            grid: 6,
            validation: {
                required: { value: true, message: '{field} is required' }
            }
        },
        area_id: {
            group: 'default',
            label: "Area",
            type: "superadmin-venue-area-select",     // Dependent on venue_id
            grid: 6,
            validation: {
                required: { value: false, message: '{field} is required' }
            }
        },
        date: {
            group: 'default',
            label: "Date",
            type: "date-picker",
            grid: 12,
            validation: {
                required: { value: true, message: '{field} is required' }
            }
        },
        event_start_time: {
            group: 'default',
            label: "Event Start Time",
            type: "time-picker",
            grid: 6,
            validation: {
                required: { value: true, message: '{field} is required' }
            }
        },
        event_end_time: {
            group: 'default',
            label: "Event End Time",
            type: "time-picker",
            grid: 6,
            validation: {
                required: { value: true, message: '{field} is required' }
            }
        },
        rate: {
            group: 'default',
            label: "Rate",
            type: "number",
            grid: 6,
            validation: {
                required: { value: false, message: '{field} is required' }
            }
        },
        notes: {
            group: 'default',
            label: "Notes",
            type: "textarea",
            grid: 12,
            validation: {
                required: { value: false, message: '{field} is required' }
            }
        },
        recurring: {
            group: 'recurring',
            label: "Repeat Booking",
            type: "recurring-booking-config",  // Complex sub-form component
            grid: 12,
            validation: {
                required: { value: false, message: '{field} is required' }
            }
        }
    }
}
```

---

## FormDrawer — Generic Form Container

### Purpose

`FormDrawer` is a **generic form component** that handles:
- Create vs Update vs BulkUpdate mode detection
- Formik form state and submission
- Yup validation (auto-generated from schema)
- Multi-step form support (groups)
- Delete confirmation modal
- Success/error notifications
- Navigation after actions

### Usage

```typescript
// src/components/superadmin/bookings/SuperAdminBookingActions.tsx

import { FormDrawer } from "src/components/forms/FormDrawer"
import { 
    SuperAdminBookingCreateSchema, 
    SuperAdminBookingCreateFragment 
} from "./SuperAdminBookingSchemas"

export const CreateSuperAdminBookingDrawer: React.FC<{onClose():void}> = ({ onClose }) => {
    const { createItem, updateItem, deleteItem } = useActions().bookings
    const { loading, errors } = useAppState().bookings

    // Initial empty state
    const initialState: SuperAdminBookingCreateFragment = {
        venue_id: '',
        area_id: '',
        date: '',
        event_start_time: '',
        event_end_time: '',
        rate: '',
        notes: '',
        recurring: false,
    }

    return (
        <FormDrawer<SuperAdminBookingCreateFragment, BookingFragment, string>
            formSchema={SuperAdminBookingCreateSchema}
            createAction={createItem}          // State module action
            updateAction={updateItem}
            deleteAction={deleteItem}
            isLoading={loading}
            errors={errors}
            currentItemId={null}               // null = create mode
            initialData={initialState}
            currentItemData={null}             // null = create mode
            onClose={onClose}
        />
    )
}
```

### Props

| Prop | Type | Description |
|------|------|-------------|
| `formSchema` | `FormSchema<T>` | Schema definition |
| `createAction` | `(value) => Promise` | Create mutation action |
| `updateAction` | `(value) => Promise` | Update mutation action |
| `deleteAction` | `(value) => Promise` | Delete mutation action |
| `bulkUpdateAction` | `(value) => Promise` | Bulk update action |
| `isLoading` | `boolean` | Loading state |
| `errors` | `GenericError[]` | Error array |
| `currentItemId` | `string | null` | ID for update mode |
| `currentItemData` | `T | null` | Current data for update mode |
| `initialData` | `T` | Default values for create mode |
| `onClose` | `() => void` | Close handler |
| `hideDelete` | `boolean` | Hide delete button |
| `requiredDirty` | `boolean` | Require changes before submit |
| `redirectPath` | `string` | Path to redirect after action |
| `validators` | `object` | Custom async validators |

### Mode Detection

```typescript
// FormDrawer automatically detects mode:
if (currentItemData) {
    // UPDATE mode - populate form with existing data
    setFormMode('update')
} else if (bulkUpdateAction) {
    // BULK UPDATE mode
    setFormMode('bulkUpdate')
} else {
    // CREATE mode - use initialData
    setFormMode('create')
}
```

---

## FieldRenderer — Dynamic Field Rendering

### Purpose

`FieldRenderer` **dynamically renders form fields** based on the `type` property in the schema. It supports 40+ field types and handles all Formik integration.

### How It Works

```typescript
// FieldRenderer iterates over schema fields and renders by type:
{Object.keys(formConfig.fields).map((fieldId) => {
    const fieldSchema = formConfig.fields[fieldId]
    
    switch (fieldSchema.type) {
        case 'text':
            return <TextInput {...props} />
        case 'number':
            return <NumberInput {...props} />
        case 'boolean':
            return <Switch {...props} />
        case 'date-picker':
            return <DateInput {...props} />
        case 'superadmin-venue-select':
            return <SuperAdminVenueSelect {...props} />
        // ... 40+ field types
    }
})}
```

### Available Field Types

#### Basic Inputs

| Type | Component | Description |
|------|-----------|-------------|
| `text` | `TextInput` | Standard text input |
| `textarea` | `Textarea` | Multi-line text |
| `email` | `TextInput` | Email with validation |
| `number` | `NumberInput` | Numeric input |
| `boolean` | `Switch` | Toggle switch |
| `toggle` | `Chip` | Chip toggle |
| `color-picker` | `ColorInput` | Color selection |

#### Date/Time

| Type | Component | Description |
|------|-----------|-------------|
| `date-picker` | `DateInput` | Date selection |
| `time-picker` | `TimePicker` | Time selection |
| `date-time-picker` | `DateTimePickerInput` | Date + time |

#### Enum Selects

| Type | Component | Description |
|------|-----------|-------------|
| `tenant-status-enum` | `NativeSelect` | Tenant status dropdown |
| `superadmin-booking-status-enum` | `NativeSelect` | Booking status dropdown |
| `area-type-select` | `NativeSelect` | Area type dropdown |
| `guideline-status-select` | `NativeSelect` | Guideline status dropdown |
| `user-status-select` | `NativeSelect` | User status dropdown |

#### Relation Selects

| Type | Component | Description |
|------|-----------|-------------|
| `superadmin-booking-venue-select` | `SuperAdminVenueSelect` | Venue searchable select |
| `superadmin-booking-talent-select` | `SuperAdminTalentSelect` | Talent searchable select |
| `venue-area-select` | `VenueAreaSelect` | Area select (scoped to venue) |
| `superadmin-venue-area-select` | `SuperAdminVenueAreaSelect` | Area select with venue dependency |
| `generic-user-select` | `GenericUserSelect` | User searchable select |

#### Complex Components

| Type | Component | Description |
|------|-----------|-------------|
| `multi-select` | `MultiSelect` | Multi-value selection |
| `recurring-booking-config` | `RecurringBookingConfig` | Complex recurrence UI |
| `add-thread-recipients` | `AddThreadRecipients` | User multi-select |
| `asset-upload` | `AssetUpload` | File upload |
| `message-textarea` | `Textarea` | Styled for messages |

---

## Actions Components

### Purpose

Actions components **wrap FormDrawer** with state module integration and drawer UI:

```typescript
// src/components/superadmin/bookings/SuperAdminBookingActions.tsx

// 1. Create Drawer - wraps FormDrawer for create mode
export const CreateSuperAdminBookingDrawer: React.FC<{onClose():void}> = ({ onClose }) => {
    const { createItem } = useActions().bookings
    const { loading, errors } = useAppState().bookings
    
    return (
        <FormDrawer<...>
            formSchema={SuperAdminBookingCreateSchema}
            createAction={createItem}
            currentItemId={null}        // null = create mode
            currentItemData={null}
            // ...
        />
    )
}

// 2. Create Action Button - triggers the drawer
export const CreateSuperAdminBookingAction = () => {
    return (
        <PageDrawerAction<BookingFragment>
            title='Add Booking'
            action={CreateSuperAdminBookingDrawer}
            icon={Icons.add}
        />
    )
}

// 3. Update Drawer - wraps FormDrawer for update mode
export const UpdateSuperAdminBookingDrawer: React.FC<{
    onClose():void,
    deselect: boolean  // Whether to deselect item on close
}> = ({ onClose, deselect = true }) => {
    const { updateItem, deleteItem, deselectItem } = useActions().bookings
    const { currentItem, loading, errors } = useAppState().bookings
    
    if (loading || !currentItem) return <Loader />
    
    // Extract current data into form format
    const currentItemData = extractCurrentItemData<UpdateFragment>(
        initialStateUpdate, 
        currentItem
    )

    const handleClose = () => {
        if (deselect) deselectItem()  // Clear selection if needed
        onClose()
    }
    
    return (
        <FormDrawer<...>
            formSchema={SuperAdminBookingUpdateSchema}
            updateAction={updateItem}
            deleteAction={deleteItem}
            currentItemId={currentItem.id}
            currentItemData={currentItemData}
            onClose={handleClose}
            // ...
        />
    )
}

// 4a. Auto-Open Update Action - opens when item is selected (for list views)
export const UpdateSuperAdminBookingAction = () => {
    const reaction = useReaction()
    const { deselectItem } = useActions().bookings
    const [opened, setOpened] = React.useState(false)
    
    // React to selection changes in state
    React.useEffect(() => reaction(
        (state) => state.bookings.currentItemId,
        (selectedID) => setOpened(!!selectedID),
        { immediate: false }
    ))

    const handleClose = () => deselectItem()
    
    return (
        <PageDrawerAction<BookingFragment>
            title='Edit Booking'
            action={UpdateSuperAdminBookingDrawer}
            icon={Icons.edit}
            startOpened={opened}
            onClose={handleClose}
            hidden  // Hidden - opens programmatically when item selected
        />
    )
}

// 4b. Manual Edit Action - visible button user clicks (for detail views)
export const EditSuperAdminBookingAction = () => {
    return (
        <PageDrawerAction<BookingFragment>
            title='Edit Booking'
            action={UpdateSuperAdminBookingDrawer}
            icon={Icons.edit}
            props={{
                deselect: false  // Don't deselect - we're on detail page
            }}
        />
    )
}
```

### Two Update Patterns

| Pattern | Component | Use Case |
|---------|-----------|----------|
| **Auto-Open** | `UpdateEntityAction` | List views — drawer opens when row is clicked |
| **Manual Button** | `EditEntityAction` | Detail views — user clicks Edit button |

The key differences:

1. **Auto-Open** (`UpdateSuperAdminBookingAction`):
   - Uses `useReaction()` to watch for selection changes
   - `hidden` prop — no visible button
   - `startOpened` controlled by state
   - Deselects item on close

2. **Manual Button** (`EditSuperAdminBookingAction`):
   - No state watching — user controls opening
   - Visible Edit button with icon
   - Passes `deselect: false` — stays on detail page after close

---

## Form Utilities

### `buildFormConfig()`

Transforms a FormSchema into a FormConfig with Yup validation:

```typescript
// src/utils/forms.ts

export function buildFormConfig<T>(
    schemaInput: FormSchema<T>,
    customValidators: CustomValidators,
    mode: 'update' | 'create'
): FormConfig<T> {
    return {
        ...schemaInput,
        validationSchema: buildValidationSchema(schemaInput.fields, customValidators, mode),
        editable: getEditableFields(schemaInput.fields)
    }
}
```

### `buildValidationSchema()`

Auto-generates Yup schema from field validation configs:

```typescript
// Generates Yup schema like:
yup.object().shape({
    venue_id: yup.mixed().required('Venue is required'),
    date: yup.mixed().required('Date is required'),
    email: yup.string().email('Invalid email').required('Email is required'),
    // ...
})
```

### `extractCurrentItemData()`

Extracts current item data into form-compatible format:

```typescript
export const extractCurrentItemData = <T>(
    initialState: GenericDictionary, 
    currentItem: GenericDictionary
): T => {
    return Object.keys(initialState).reduce((data, key) => {
        return {
            ...data,
            [key]: currentItem[key] ?? ''
        }
    }, {} as T)
}
```

### `enumToOptions()`

Converts TypeScript enums to select options:

```typescript
import { Booking_Status_Enum } from "src/state/gql/_types"

const options = enumToOptions(Booking_Status_Enum, ['cancelled'])
// Returns: [{ value: 'accepted', label: 'Accepted' }, ...]
```

---

## Multi-Step Forms

FormSchemas support **multi-step forms** using groups:

```typescript
const MultiStepSchema: FormSchema<...> = {
    id: "booking",
    title: "Booking",
    groups: {
        details: { label: 'Basic Details' },
        schedule: { label: 'Schedule' },
        options: { label: 'Options' }
    },
    fields: {
        name: {
            group: 'details',  // Step 1
            label: "Name",
            type: "text",
            // ...
        },
        date: {
            group: 'schedule',  // Step 2
            label: "Date",
            type: "date-picker",
            // ...
        },
        recurring: {
            group: 'options',   // Step 3
            label: "Recurring",
            type: "boolean",
            // ...
        }
    }
}
```

FormDrawer automatically renders as a stepper:

```
[ Step 1: Details ] → [ Step 2: Schedule ] → [ Step 3: Options ] → [ Save ]
```

---

## Code Generation

### Generator Output

When you run `yarn generate:module`, the generator creates:

```
src/components/superadmin/bookings/
├── SuperAdminBookingActions.tsx   # Generated create/update drawers
└── SuperAdminBookingSchemas.tsx   # Generated form schemas
```

### Generated Schema Template

```typescript
// Generated from database introspection
export const SuperAdminBookingCreateSchema: FormSchema<...> = {
    id: "booking",
    title: "Booking",
    groups: {
        default: { label: 'Default' }
    },
    fields: {
        // Auto-generated from table columns
        venue_id: {
            group: 'default',
            label: "Venue Id",
            type: "text",
            grid: 12,
            validation: {
                required: { value: false, message: '{field} is required' }
            }
        },
        // ... all fields
    }
}
```

### Post-Generation Customization

After generation, customize:

1. **Field types** — Change from `text` to appropriate type:
   ```typescript
   venue_id: {
       type: "superadmin-booking-venue-select",  // Custom select
       // ...
   }
   ```

2. **Validation** — Add required fields:
   ```typescript
   date: {
       validation: {
           required: { value: true, message: '{field} is required' }
       }
   }
   ```

3. **Grid layout** — Adjust column spans:
   ```typescript
   first_name: { grid: 6 },  // Half width
   last_name: { grid: 6 },   // Half width
   bio: { grid: 12 }         // Full width
   ```

4. **Groups** — Organize into steps:
   ```typescript
   groups: {
       basic: { label: 'Basic Info' },
       contact: { label: 'Contact Details' }
   }
   ```

---

## Adding Custom Field Types

### 1. Add Type to FormFieldType

```typescript
// src/utils/forms.ts
export type FormFieldType =
    | 'text'
    // ...existing types
    | 'my-custom-select'  // Add new type
```

### 2. Create Component

```typescript
// src/components/forms/MyCustomSelect.tsx
export function MyCustomSelect({ 
    label, 
    value, 
    onChange, 
    error, 
    required, 
    disabled 
}: Props) {
    // Custom implementation
    return <Select ... />
}
```

### 3. Add to FieldRenderer

```typescript
// src/components/forms/FieldRenderer.tsx
case 'my-custom-select':
    return (
        <MyCustomSelect
            label={fieldSchema.label}
            value={values[formFieldId]}
            onChange={(v) => setFieldValue(formFieldId, v)}
            error={errors[formFieldId]}
            required={isFieldRequired}
            disabled={!isFieldEditable}
        />
    )
```

### 4. Use in Schema

```typescript
fields: {
    my_field: {
        label: "My Field",
        type: "my-custom-select",
        validation: { required: { value: true, message: '...' } }
    }
}
```

---

## FormSchema vs ViewSchema

| Aspect | FormSchema | ViewSchema |
|--------|------------|------------|
| **Purpose** | Edit data (forms) | Display data (read-only) |
| **File suffix** | `*Schemas.tsx` | `*ViewSchema.ts` |
| **Structure** | `groups`, `fields` | `enums`, `fields`, `relations` |
| **Field config** | `label`, `type`, `grid`, `validation` | `label`, `field`, `type` |
| **Validation** | Yes (Yup) | None |
| **Shows relations** | No (uses select inputs) | Yes (nested sections) |
| **Used by** | `FormDrawer` | `*View.tsx` |

---

## Best Practices

### 1. Separate Create and Update Schemas

```typescript
// Create schema - fewer fields, different validation
export const CreateSchema: FormSchema<CreateFragment> = { ... }

// Update schema - more fields, different required fields
export const UpdateSchema: FormSchema<UpdateFragment> = { ... }
```

### 2. Use Appropriate Field Types

```typescript
// Good - specific types
venue_id: { type: "superadmin-booking-venue-select" }
status: { type: "superadmin-booking-status-enum" }
date: { type: "date-picker" }

// Less good - generic text
venue_id: { type: "text" }  // User must type UUID!
```

### 3. Leverage Grid Layout

```typescript
fields: {
    first_name: { grid: 6, ... },    // Left half
    last_name: { grid: 6, ... },     // Right half
    email: { grid: 12, ... },        // Full width
    city: { grid: 4, ... },          // Third
    state: { grid: 4, ... },         // Third
    zip: { grid: 4, ... },           // Third
}
```

### 4. Group Related Fields

```typescript
groups: {
    basic: { label: 'Basic Information' },
    contact: { label: 'Contact Details' },
    settings: { label: 'Settings' }
}
```

### 5. Use `editable: false` for Read-Only Fields

```typescript
created_at: {
    type: "text",
    editable: false,  // Can't edit in update mode
    disabled: true,   // Always disabled
}
```

---

## Related Documentation

- [View Schemas](./view-schemas.md) — Read-only display (complement to FormSchemas)
- [Utilities](./utils.md) — Form utilities (`buildFormConfig`, `extractCurrentItemData`, etc.)
- [Code Generation](./codegen.md) — Schema generation workflow
- [UI Hierarchy](./ui-hierarchy.md) — How forms vary by context
- [Patterns](./patterns.md) — Form drawer patterns
- [Components](./components.md) — Form component reference
