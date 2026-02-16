# Utilities Reference

This document covers all utility functions available in `src/utils/`. These utilities provide common operations for strings, dates, numbers, objects, forms, and more.

---

## Overview

```
src/utils/
├── forms.ts       # Form schema types and validation builders
├── string.ts      # String manipulation and sanitization
├── dates.ts       # Date formatting and calculations
├── objects.ts     # Object manipulation and deep operations
├── numbers.ts     # Number sanitization and formatting
├── calendar.ts    # UUID-to-color conversion for calendar events
├── series.ts      # Recurring event/series utilities
├── badges.ts      # Enum-to-color mapping for badges
├── users.ts       # User role display mapping
├── state.ts       # State management helpers
└── logger.ts      # Console logging with colors
```

---

## Forms (`forms.ts`)

> **See [Form Schemas](./form-schemas.md)** for complete documentation on the form system.

### Types

```typescript
// Field type union (40+ types)
export type FormFieldType =
    | 'text' | 'textarea' | 'email' | 'number' | 'boolean' | 'toggle'
    | 'date-picker' | 'time-picker' | 'date-time-picker'
    | 'superadmin-venue-select' | 'venue-area-select'
    | 'tenant-status-enum' | 'superadmin-booking-status-enum'
    // ... many more

// Individual field configuration
export type FormSchemaField = {
    label: string;
    type: FormFieldType;
    grid?: number;              // Grid column span (1-12)
    group?: string;             // For multi-step forms
    validation: { ... };        // Yup validation config
    default?: string | number;
    editable?: boolean;
    disabled?: boolean;
    help?: string;
    divider?: boolean;
    hideLabel?: boolean;
    skipRender?: boolean;
}

// Complete form schema
export type FormSchema<T> = {
    id: string;
    title: string;
    groups?: { [key: string]: { label: string } };
    fields: { [key in keyof T]: FormSchemaField };
}

// Processed form config with Yup validation
export type FormConfig<T> = FormSchema<T> & {
    validationSchema: any;      // Generated Yup schema
    editable: string[];         // Editable field names
}
```

### Functions

#### `buildFormConfig<T>(schema, validators, mode)`

Transforms a FormSchema into a FormConfig with Yup validation.

```typescript
import { buildFormConfig } from 'src/utils/forms'

const config = buildFormConfig<BookingFragment>(
    BookingCreateSchema,
    { email_available: async (v) => checkEmail(v) },  // Custom validators
    'create'  // or 'update'
)

// Returns: { ...schema, validationSchema: yupSchema, editable: ['field1', 'field2'] }
```

#### `buildValidationSchema<T>(fields, validators, mode)`

Auto-generates Yup schema from field validation configs.

```typescript
// Internal use - called by buildFormConfig
// Generates:
yup.object().shape({
    email: yup.string().email('Invalid').required('Required'),
    name: yup.string().required('Name is required'),
    // ...
})
```

#### `extractCurrentItemData<T>(initialState, currentItem)`

Extracts current item data into form-compatible format.

```typescript
import { extractCurrentItemData } from 'src/utils/forms'

const formData = extractCurrentItemData<BookingUpdateFragment>(
    initialState,    // Default empty values
    currentItem      // Data from state/API
)
// Returns object with all initialState keys, values from currentItem (or '' if null)
```

#### `enumToOptions<E>(enum, exclude?)`

Converts TypeScript enum to select options array.

```typescript
import { enumToOptions } from 'src/utils/forms'
import { Booking_Status_Enum } from 'src/state/gql/_types'

const options = enumToOptions(Booking_Status_Enum, ['cancelled'])
// Returns: [{ value: 'draft', label: 'Draft' }, { value: 'accepted', label: 'Accepted' }, ...]
```

#### `checkIfFieldHasRequiredValidation(fieldSchema)`

Checks if a field has required validation.

```typescript
const isRequired = checkIfFieldHasRequiredValidation(schema.fields.email)
// Returns: true/false
```

#### `IsValid<T>(key, touched, errors)`

Formik helper to check if a field is valid.

```typescript
const isEmailValid = IsValid<FormType>('email', touched, errors)
```

### Constants

```typescript
export const statesList = [
    { value: 'AL', label: 'Alabama' },
    { value: 'AK', label: 'Alaska' },
    // ... all US states
]

export const FORM_PHONE_VALIDATION_REGEX = /^(\+?\d{0,4})?\s?-?\s?(\(?\d{3}\)?)\s?-?\s?(\(?\d{3}\)?)\s?-?\s?(\(?\d{4}\)?)?$/
```

---

## Strings (`string.ts`)

### Text Formatting

#### `capitalizeWord(value)`

Capitalizes the first letter of a string.

```typescript
capitalizeWord('hello')  // 'Hello'
```

#### `capitalizeWords(input)`

Capitalizes the first letter of each word.

```typescript
capitalizeWords('hello world')  // 'Hello World'
capitalizeWords('HELLO WORLD')  // 'Hello World'
```

#### `pluralizeWord(word, count)`

Returns plural form based on count.

```typescript
pluralizeWord('item', 1)   // 'item'
pluralizeWord('item', 5)   // 'items'
pluralizeWord('item', 0)   // 'items'
```

#### `formatSnakeCase(value)`

Converts snake_case to Title Case.

```typescript
formatSnakeCase('booking_status')  // 'Booking Status'
```

#### `formatAddress(address, city, state, zip, country)`

Formats address components into a string.

```typescript
formatAddress('123 Main St', 'Austin', 'TX', '78701', 'USA')
// '123 Main St, Austin, TX 78701, USA'
```

### Sanitization

#### `sanitizeURL(str)`

Removes invalid URL characters.

```typescript
sanitizeURL('hello world!')  // 'helloworld'
```

#### `sanitizeEmail(str)`

Removes invalid email characters.

```typescript
sanitizeEmail('user @example.com')  // 'user@example.com'
```

#### `sanitizeString(str)`

General string sanitization (allows common punctuation).

```typescript
sanitizeString('Hello <script>!')  // 'Hello !'
```

#### `sanitizeStringAllowSpace(str)`

Like `sanitizeString` but preserves leading/trailing spaces.

```typescript
sanitizeStringAllowSpace(' hello ')  // ' hello '
```

### Utility

#### `getFirstLetters(str, num)`

Gets first N characters of a string.

```typescript
getFirstLetters('Hello World', 5)  // 'Hello'
```

#### `toPgUuidArrayLiteral(input)`

Converts comma-separated UUIDs to PostgreSQL array literal.

```typescript
toPgUuidArrayLiteral('uuid1, uuid2, uuid3')  // '{uuid1,uuid2,uuid3}'
toPgUuidArrayLiteral('')                      // '{}'
```

#### `formatFileSize(bytes, decimals)`

Converts bytes to human-readable size.

```typescript
formatFileSize(1024)         // '1 KB'
formatFileSize(1048576)      // '1 MB'
formatFileSize(1536, 2)      // '1.50 KB'
```

---

## Dates (`dates.ts`)

Uses `dayjs` with plugins: `utc`, `timezone`, `relativeTime`, `customParseFormat`, `isToday`, `isYesterday`, `isSameOrAfter`.

### Formatting

#### `formatDate(date, format?)`

Formats a date string.

```typescript
formatDate('2024-03-15')                    // '03/15/2024'
formatDate('2024-03-15', 'MMMM D, YYYY')    // 'March 15, 2024'
```

#### `formatTime(time, format?)`

Formats a time string.

```typescript
formatTime('14:30:00')           // '2:30 PM'
formatTime('14:30:00', 'HH:mm')  // '14:30'
```

#### `formatInboxDate(date)`

Smart date formatting for inbox/message lists.

```typescript
formatInboxDate('2024-03-15T09:15:00')  // '9:15 AM' (if today)
formatInboxDate('2024-03-14T09:15:00')  // 'Yesterday'
formatInboxDate('2024-03-12T09:15:00')  // 'Tue' (same week)
formatInboxDate('2024-02-15T09:15:00')  // 'Feb 15' (same year)
formatInboxDate('2023-02-15T09:15:00')  // 'Feb 15, 2023'
```

#### `timeAgo(ts)`

Returns relative time string.

```typescript
timeAgo(new Date(Date.now() - 60000))  // 'a minute ago'
timeAgo('2024-03-14T12:00:00')         // '2 days ago'
```

### Calculations

#### `addDays(date, days, format?)`

Adds days to a date.

```typescript
addDays('2024-03-15', 7)  // '03/22/2024'
```

#### `getDurationDays(start, end, string?, unit?)`

Calculates duration between dates.

```typescript
getDurationDays('2024-03-01', '2024-03-15')              // '14'
getDurationDays('2024-03-01', '2024-03-15', true)        // '14 days'
getDurationDays('2024-03-01', '2024-03-15', true, 'day') // '14 days'
```

#### `getDurationDaysNumber(start, end, unit?)`

Returns duration as a number.

```typescript
getDurationDaysNumber('2024-03-01', '2024-03-15')  // 14
```

#### `formatDuration(duration, unit?)`

Formats a duration value.

```typescript
formatDuration(5, 'day')    // '5 days'
formatDuration(1, 'hour')   // '1 hour'
formatDuration(0, 'day')    // '0 days'
```

### Time Generation

#### `generateHours()`

Generates hour options for time selects (7 AM - midnight).

```typescript
const hours = generateHours()
// [{ value: '07:00:00', label: '7:00 AM' }, { value: '08:00:00', label: '8:00 AM' }, ...]
```

#### `formatHour(hour24)`

Formats 24-hour time to 12-hour.

```typescript
formatHour('14:00:00')  // '2:00 PM'
```

### Constants

```typescript
export const usTimezones = [
    { value: 'America/New_York', label: '(GMT-04:00) New York' },
    { value: 'America/Chicago', label: '(GMT-05:00) Chicago' },
    // ... all US timezones
]
```

---

## Objects (`objects.ts`)

### Deep Operations

#### `isObject(item)`

Checks if a value is a plain object.

```typescript
isObject({})         // true
isObject([])         // false
isObject(null)       // false
```

#### `mergeDeep(target, ...sources)`

Deep merges objects.

```typescript
const result = mergeDeep(
    { a: { b: 1 } },
    { a: { c: 2 } }
)
// { a: { b: 1, c: 2 } }
```

#### `changeNullPropsDeep(source, target?)`

Recursively converts `null` to `undefined`.

```typescript
changeNullPropsDeep({ a: null, b: { c: null } })
// { a: undefined, b: { c: undefined } }
```

#### `changeEmptyPropsDeep(source, target?)`

Recursively converts empty strings to `null`.

```typescript
changeEmptyPropsDeep({ a: '', b: 'hello', c: 0 })
// { a: null, b: 'hello', c: 0 }
```

### Comparison

#### `getChangedFields(prev, next)`

Returns a shallow diff of changed fields.

```typescript
const prev = { name: 'John', email: 'john@example.com' }
const next = { name: 'John', email: 'john@new.com' }

getChangedFields(prev, next)
// { email: 'john@new.com' }
```

### Recurrence

#### `prettyRecurrence(rruleString, startDate?)`

Converts RRULE to human-readable text.

```typescript
prettyRecurrence('FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,WE,FR')
// 'every 2 weeks on Monday, Wednesday, Friday'
```

---

## Numbers (`numbers.ts`)

#### `decimalToPercentage(value)`

Converts decimal to percentage string.

```typescript
decimalToPercentage(0.15)   // '15%'
decimalToPercentage(0.156)  // '15.6%'
```

#### `sanitizeNumber(str)`

Sanitizes and parses integer.

```typescript
sanitizeNumber(123)    // 123
sanitizeNumber('abc')  // NaN
```

#### `sanitizeDecimal(str)`

Sanitizes and parses decimal.

```typescript
sanitizeDecimal(123.45)  // 123.45
```

---

## Calendar (`calendar.ts`)

Utilities for generating consistent colors from UUIDs (useful for calendar events, avatars).

#### `uuidToHexColor(uuid)`

Converts UUID to a hex color.

```typescript
uuidToHexColor('550e8400-e29b-41d4-a716-446655440000')
// '#7a8c6b' (consistent for same UUID)
```

#### `uuidToVibrantHexColor(uuid)`

Converts UUID to a vibrant hex color (avoids dark colors).

```typescript
uuidToVibrantHexColor('550e8400-e29b-41d4-a716-446655440000')
// '#b2c19d' (brighter version)
```

#### `uuidToHslColor(uuid)`

Converts UUID to HSL color.

```typescript
uuidToHslColor('550e8400-e29b-41d4-a716-446655440000')
// 'hsl(180, 55%, 52%)'
```

#### `getContrastColor(hexColor)`

Returns black or white for optimal text contrast.

```typescript
getContrastColor('#FFFFFF')  // '#000000' (black text on white)
getContrastColor('#000000')  // '#FFFFFF' (white text on black)
```

---

## Series (`series.ts`)

Utilities for recurring events/bookings.

### Types

```typescript
export type RecurrenceObject = {
    frequency: 'daily' | 'weekly' | 'monthly' | 'yearly';
    interval?: number;
    endDate?: string | null;
    count?: number | null;
    by_day?: string[];
    monthlyPattern?: 'day' | 'weekday' | null;
    monthlyOption?: MonthlyOption | null;
}

export type SeriesObject = {
    frequency: 'daily' | 'weekly' | 'monthly' | 'yearly';
    interval?: number;
    end_date?: string | null;
    count?: number | null;
    by_day?: string[] | null;
    by_month_day?: number[] | null;
    timezone?: string;
    rrule?: string | null;
}
```

### Functions

#### `currentDayCode(date?)`

Returns RFC5545 day code for a date.

```typescript
currentDayCode('2024-03-15')  // 'FR' (Friday)
currentDayCode()              // Current day code
```

#### `getFrequencySuffix(frequency, interval)`

Gets human-readable frequency suffix.

```typescript
getFrequencySuffix('weekly', 2)   // ' weeks'
getFrequencySuffix('monthly', 1)  // ' month'
```

#### `getMonthlyOptions(date)`

Generates monthly recurrence options for a date.

```typescript
getMonthlyOptions('2024-03-15')
// [
//   { label: 'Monthly on day 15', value: 'day', data: { pattern: 'day', day: 15 } },
//   { label: 'Monthly on the 3rd Friday', value: 'weekday', data: { pattern: 'weekday', ordinal: 3, dayName: 'FR' } }
// ]
```

#### `mapRecurrenceToMutation(config)`

Converts UI recurrence config to database format with RRULE.

```typescript
const series = mapRecurrenceToMutation({
    frequency: 'weekly',
    interval: 2,
    by_day: ['MO', 'WE', 'FR'],
    endDate: '2024-12-31'
})
// { frequency: 'weekly', interval: 2, by_day: ['MO', 'WE', 'FR'], rrule: 'FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,WE,FR;UNTIL=20241231T000000Z', ... }
```

### Constants

```typescript
export const daysOfWeek = [
    { label: 'M', value: 'MO', fullName: 'Monday' },
    { label: 'T', value: 'TU', fullName: 'Tuesday' },
    // ...
]
```

---

## Badges (`badges.ts`)

Utilities for consistent enum-to-color mapping.

#### `makeColorMap<E>(enum)`

Creates a consistent color mapping for enum values.

```typescript
import { makeColorMap } from 'src/utils/badges'
import { Booking_Status_Enum } from 'src/state/gql/_types'

const colorMap = makeColorMap(Booking_Status_Enum)
// { draft: 'green', accepted: 'dark', cancelled: 'gray', ... }

// Usage:
<Badge color={colorMap[booking.status]}>{booking.status}</Badge>
```

### Constants

```typescript
export const MANTINE_COLORS: MantineColor[] = [
    'green', 'dark', 'gray', 'red', 'pink', 'grape', 'violet',
    'indigo', 'blue', 'cyan', 'teal', 'lime', // ...
]
```

---

## Users (`users.ts`)

User role display utilities.

#### `getMappedUserRoleAdmin(role)`

Maps role enum to admin display name.

```typescript
getMappedUserRoleAdmin(User_Roles_Enum.Superadmin)     // 'SuperAdmin'
getMappedUserRoleAdmin(User_Roles_Enum.Administrator)  // 'Admin'
getMappedUserRoleAdmin(User_Roles_Enum.User)           // 'User'
```

#### `getMappedUserRoleTenant(role)`

Maps role enum to tenant display name.

```typescript
getMappedUserRoleTenant(User_Roles_Enum.Administrator)  // 'Administrator'
```

---

## State (`state.ts`)

State management helpers.

#### `mapArrayToStateObject(array, key)`

Converts array to keyed object (for normalization).

```typescript
const users = [
    { id: '1', name: 'John' },
    { id: '2', name: 'Jane' }
]

mapArrayToStateObject(users, 'id')
// { '1': { id: '1', name: 'John' }, '2': { id: '2', name: 'Jane' } }
```

#### `isMobile()`

Checks if current device is mobile.

```typescript
if (isMobile()) {
    // Show mobile UI
}
```

#### `getDefaultUIView()`

Returns default view based on device.

```typescript
getDefaultUIView()  // 'cards' on mobile, 'list' on desktop
```

---

## Logger (`logger.ts`)

Colored console logging with timestamps.

```typescript
import logger from 'src/utils/logger'

logger('User logged in', { userId: '123' }, 'info')
// [14:32:45:123] User logged in  (green)
// { userId: '123' }

logger('API error', error, 'error')
// [14:32:45:456] API error  (red)

logger('Data loaded', items, 'debug', true)  // table=true
// [14:32:45:789] Data loaded  (aqua)
// (console.table output)
```

### Log Levels

| Level | Color | Use |
|-------|-------|-----|
| `debug` | aqua | Development debugging |
| `info` | lime | General information |
| `warn` | yellow | Warnings |
| `error` | red | Errors |

---

## Related Documentation

- [Form Schemas](./form-schemas.md) — Complete form system documentation
- [View Schemas](./view-schemas.md) — Read-only display system
- [Components](./components.md) — Component reference
- [Patterns](./patterns.md) — Code patterns
