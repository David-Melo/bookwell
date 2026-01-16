# Frontend Dependencies — `bw-app`

## Overview

- **Total production dependencies:** 38
- **Total dev dependencies:** 22
- **Last updated:** January 2026
- **Node version requirement:** 18+ (recommended: 20+)
- **Package manager:** Yarn

---

## Production Dependencies

### Core Framework

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| react | ^19.1.0 | UI framework for building component-based interfaces | [npm](https://npmjs.com/package/react) · [docs](https://react.dev) |
| react-dom | ^19.1.0 | React DOM renderer for web applications | [npm](https://npmjs.com/package/react-dom) · [docs](https://react.dev) |

### UI Framework

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| @mantine/core | ^8.3.4 | Main UI component library (buttons, inputs, layouts, etc.) | [npm](https://npmjs.com/package/@mantine/core) · [docs](https://mantine.dev) |
| @mantine/dates | ^8.3.4 | Date/time picker components | [npm](https://npmjs.com/package/@mantine/dates) · [docs](https://mantine.dev/dates/getting-started/) |
| @mantine/dropzone | ^8.3.4 | File upload dropzone component | [npm](https://npmjs.com/package/@mantine/dropzone) · [docs](https://mantine.dev/others/dropzone/) |
| @mantine/hooks | ^8.3.4 | Utility React hooks (useDisclosure, useMediaQuery, etc.) | [npm](https://npmjs.com/package/@mantine/hooks) · [docs](https://mantine.dev/hooks/use-click-outside/) |
| @mantine/modals | ^8.3.4 | Modal management system with confirmations | [npm](https://npmjs.com/package/@mantine/modals) · [docs](https://mantine.dev/others/modals/) |
| @mantine/notifications | ^8.3.4 | Toast notification system | [npm](https://npmjs.com/package/@mantine/notifications) · [docs](https://mantine.dev/others/notifications/) |
| @emotion/react | ^11.14.0 | CSS-in-JS runtime for Mantine styling | [npm](https://npmjs.com/package/@emotion/react) · [docs](https://emotion.sh/docs/introduction) |
| @emotion/styled | ^11.14.0 | Styled components API for Emotion | [npm](https://npmjs.com/package/@emotion/styled) · [docs](https://emotion.sh/docs/styled) |
| styled-components | ^6.1.18 | Alternative CSS-in-JS library for custom styled components | [npm](https://npmjs.com/package/styled-components) · [docs](https://styled-components.com) |

### State Management

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| overmind | ^28.0.4 | Declarative state management library | [npm](https://npmjs.com/package/overmind) · [docs](https://overmindjs.org) |
| overmind-react | ^29.0.6 | React bindings for Overmind (hooks and provider) | [npm](https://npmjs.com/package/overmind-react) · [docs](https://overmindjs.org/guides/react) |
| overmind-graphql | ^8.0.4 | GraphQL integration for Overmind effects | [npm](https://npmjs.com/package/overmind-graphql) · [docs](https://overmindjs.org) |
| xstate | ^5.23.0 | Finite state machine library for complex workflows | [npm](https://npmjs.com/package/xstate) · [docs](https://xstate.js.org) |
| @xstate/react | ^6.0.0 | React hooks for XState (useMachine, useActor) | [npm](https://npmjs.com/package/@xstate/react) · [docs](https://xstate.js.org/docs/packages/xstate-react/) |

### Routing

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| react-router-dom | ^7.6.0 | Client-side routing with nested routes and overlays | [npm](https://npmjs.com/package/react-router-dom) · [docs](https://reactrouter.com) |
| use-react-router-breadcrumbs | ^4.0.1 | Dynamic breadcrumb generation from routes | [npm](https://npmjs.com/package/use-react-router-breadcrumbs) · [docs](https://github.com/icd2k3/use-react-router-breadcrumbs) |

### GraphQL

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| graphql | ^15.8.0 | GraphQL query language reference implementation | [npm](https://npmjs.com/package/graphql) · [docs](https://graphql.org) |
| subscriptions-transport-ws | ^0.11.0 | WebSocket client for GraphQL subscriptions | [npm](https://npmjs.com/package/subscriptions-transport-ws) · [docs](https://github.com/apollographql/subscriptions-transport-ws) |

### Authentication

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| supertokens-auth-react | ^0.49.1 | React components for Supertokens auth (login, signup forms) | [npm](https://npmjs.com/package/supertokens-auth-react) · [docs](https://supertokens.com/docs/emailpassword/quick-setup/frontend) |
| supertokens-web-js | ^0.15.0 | Core Supertokens web SDK for session management | [npm](https://npmjs.com/package/supertokens-web-js) · [docs](https://supertokens.com/docs/website-sdk/introduction) |

### Forms & Validation

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| formik | ^2.4.6 | Form state management and validation | [npm](https://npmjs.com/package/formik) · [docs](https://formik.org) |
| yup | ^1.6.1 | Schema validation for form fields | [npm](https://npmjs.com/package/yup) · [docs](https://github.com/jquense/yup) |

### Data Tables

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| @tanstack/react-table | ^8.21.3 | Headless table library for DataTable component | [npm](https://npmjs.com/package/@tanstack/react-table) · [docs](https://tanstack.com/table/latest) |

### Date/Time

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| dayjs | ^1.11.18 | Lightweight date manipulation library | [npm](https://npmjs.com/package/dayjs) · [docs](https://day.js.org) |
| moment-timezone | ^0.6.0 | Timezone support for calendar events | [npm](https://npmjs.com/package/moment-timezone) · [docs](https://momentjs.com/timezone/) |
| rrule | ^2.8.1 | Recurrence rule parsing and generation for recurring events | [npm](https://npmjs.com/package/rrule) · [docs](https://github.com/jakubroztocil/rrule) |

### Calendar

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| react-big-calendar | ^1.19.4 | Calendar component for booking visualization | [npm](https://npmjs.com/package/react-big-calendar) · [docs](https://github.com/jquense/react-big-calendar) |

### File Handling

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| filepond | ^4.32.7 | File upload library core | [npm](https://npmjs.com/package/filepond) · [docs](https://pqina.nl/filepond/) |
| filepond-plugin-image-preview | ^4.6.12 | Image preview plugin for FilePond | [npm](https://npmjs.com/package/filepond-plugin-image-preview) · [docs](https://pqina.nl/filepond/docs/api/plugins/image-preview/) |
| react-filepond | ^7.1.3 | React wrapper for FilePond | [npm](https://npmjs.com/package/react-filepond) · [docs](https://pqina.nl/filepond/docs/getting-started/installation/react/) |
| react-photo-view | ^1.2.7 | Image lightbox/gallery viewer | [npm](https://npmjs.com/package/react-photo-view) · [docs](https://react-photo-view.vercel.app/) |

### HTTP Client

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| axios | ^1.9.0 | HTTP client for file uploads and non-GraphQL requests | [npm](https://npmjs.com/package/axios) · [docs](https://axios-http.com) |

### Animation

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| framer-motion | ^12.12.2 | Animation library for page transitions (AnimatePresence) | [npm](https://npmjs.com/package/framer-motion) · [docs](https://www.framer.com/motion/) |

### Utilities

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| clsx | ^2.1.1 | Utility for constructing className strings conditionally | [npm](https://npmjs.com/package/clsx) · [docs](https://github.com/lukeed/clsx) |
| uuid | ^11.1.0 | UUID generation for unique identifiers | [npm](https://npmjs.com/package/uuid) · [docs](https://github.com/uuidjs/uuid) |

### Styling

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| sass | ^1.89.0 | SCSS preprocessor for custom styles | [npm](https://npmjs.com/package/sass) · [docs](https://sass-lang.com) |

---

## Dev Dependencies

### Build Tools

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| vite | ^6.3.5 | Build tool and dev server with fast HMR | [npm](https://npmjs.com/package/vite) · [docs](https://vite.dev) |
| @vitejs/plugin-react | ^4.1.1 | Vite plugin for React with Babel | [npm](https://npmjs.com/package/@vitejs/plugin-react) · [docs](https://github.com/vitejs/vite-plugin-react) |

### TypeScript

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| typescript | ~5.8.3 | TypeScript compiler | [npm](https://npmjs.com/package/typescript) · [docs](https://www.typescriptlang.org) |
| @types/node | ^22.15.19 | Node.js type definitions | [npm](https://npmjs.com/package/@types/node) · [docs](https://github.com/DefinitelyTyped/DefinitelyTyped) |
| @types/react | ^19.1.4 | React type definitions | [npm](https://npmjs.com/package/@types/react) · [docs](https://github.com/DefinitelyTyped/DefinitelyTyped) |
| @types/react-dom | ^19.1.4 | React DOM type definitions | [npm](https://npmjs.com/package/@types/react-dom) · [docs](https://github.com/DefinitelyTyped/DefinitelyTyped) |
| @types/react-big-calendar | ^1.16.3 | React Big Calendar type definitions | [npm](https://npmjs.com/package/@types/react-big-calendar) · [docs](https://github.com/DefinitelyTyped/DefinitelyTyped) |
| @types/uuid | ^10.0.0 | UUID type definitions | [npm](https://npmjs.com/package/@types/uuid) · [docs](https://github.com/DefinitelyTyped/DefinitelyTyped) |

### Code Generation

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| @graphql-codegen/cli | ^1.21.4 | GraphQL code generator CLI | [npm](https://npmjs.com/package/@graphql-codegen/cli) · [docs](https://the-guild.dev/graphql/codegen) |
| @graphql-codegen/introspection | ^1.18.2 | Schema introspection plugin | [npm](https://npmjs.com/package/@graphql-codegen/introspection) · [docs](https://the-guild.dev/graphql/codegen/plugins/other/introspection) |
| @graphql-codegen/jsdoc | ^2.1.2 | JSDoc generation plugin | [npm](https://npmjs.com/package/@graphql-codegen/jsdoc) · N/A |
| @graphql-codegen/near-operation-file-preset | ^2.1.2 | Per-file type generation preset | [npm](https://npmjs.com/package/@graphql-codegen/near-operation-file-preset) · [docs](https://the-guild.dev/graphql/codegen/plugins/presets/near-operation-file-preset) |
| @graphql-codegen/plugin-helpers | ^2.1.1 | Helper utilities for codegen plugins | [npm](https://npmjs.com/package/@graphql-codegen/plugin-helpers) · N/A |
| @graphql-codegen/typed-document-node | ^1.18.5 | TypedDocumentNode generation | [npm](https://npmjs.com/package/@graphql-codegen/typed-document-node) · [docs](https://the-guild.dev/graphql/codegen/plugins/typescript/typed-document-node) |
| @graphql-codegen/typescript | ^1.22.0 | TypeScript types generation | [npm](https://npmjs.com/package/@graphql-codegen/typescript) · [docs](https://the-guild.dev/graphql/codegen/plugins/typescript/typescript) |
| @graphql-codegen/typescript-operations | ^1.17.16 | TypeScript operations types | [npm](https://npmjs.com/package/@graphql-codegen/typescript-operations) · [docs](https://the-guild.dev/graphql/codegen/plugins/typescript/typescript-operations) |
| @graphql-codegen/visitor-plugin-common | ^1.20.0 | Common visitor utilities for plugins | [npm](https://npmjs.com/package/@graphql-codegen/visitor-plugin-common) · N/A |

### Module Generation

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| generate-template-files | ^3.2.1 | Template file generation for scaffolding | [npm](https://npmjs.com/package/generate-template-files) · [docs](https://github.com/codeBelt/generate-template-files) |
| inquirer | ^12.6.2 | Interactive CLI prompts for module generator | [npm](https://npmjs.com/package/inquirer) · [docs](https://github.com/SBoudrias/Inquirer.js) |
| pg-tables-to-jsonschema | ^1.1.3 | PostgreSQL schema to JSON schema converter | [npm](https://npmjs.com/package/pg-tables-to-jsonschema) · [docs](https://github.com/AcalephStorage/pg-tables-to-jsonschema) |

### Icons

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| @iconify/react | ^6.0.0 | Universal icon component with many icon sets | [npm](https://npmjs.com/package/@iconify/react) · [docs](https://iconify.design/docs/icon-components/react/) |

### Linting & Formatting

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| eslint | ^9.26.0 | JavaScript/TypeScript linter | [npm](https://npmjs.com/package/eslint) · [docs](https://eslint.org) |
| @eslint/js | ^9.26.0 | ESLint JavaScript config | [npm](https://npmjs.com/package/@eslint/js) · [docs](https://eslint.org) |
| eslint-plugin-react-hooks | ^5.2.0 | React Hooks linting rules | [npm](https://npmjs.com/package/eslint-plugin-react-hooks) · [docs](https://www.npmjs.com/package/eslint-plugin-react-hooks) |
| eslint-plugin-react-refresh | ^0.4.20 | Fast Refresh validation for Vite | [npm](https://npmjs.com/package/eslint-plugin-react-refresh) · [docs](https://github.com/ArnaudBarre/eslint-plugin-react-refresh) |
| typescript-eslint | ^8.32.1 | TypeScript ESLint parser and plugin | [npm](https://npmjs.com/package/typescript-eslint) · [docs](https://typescript-eslint.io) |
| globals | ^16.1.0 | Global variable definitions for ESLint | [npm](https://npmjs.com/package/globals) · [docs](https://github.com/sindresorhus/globals) |

### PostCSS

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| postcss | ^8.5.3 | CSS transformer for processing | [npm](https://npmjs.com/package/postcss) · [docs](https://postcss.org) |
| postcss-preset-mantine | ^1.17.0 | Mantine-specific PostCSS preset | [npm](https://npmjs.com/package/postcss-preset-mantine) · [docs](https://mantine.dev/styles/postcss-preset/) |
| postcss-simple-vars | ^7.0.1 | SCSS-like variables in CSS | [npm](https://npmjs.com/package/postcss-simple-vars) · [docs](https://github.com/postcss/postcss-simple-vars) |

### Release Tools

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| release-it | ^19.0.2 | Release automation and versioning | [npm](https://npmjs.com/package/release-it) · [docs](https://github.com/release-it/release-it) |
| @release-it/bumper | ^7.0.5 | Version bumper plugin for release-it | [npm](https://npmjs.com/package/@release-it/bumper) · [docs](https://github.com/release-it/bumper) |

### DevTools

| Package | Version | Purpose | Links |
|---------|---------|---------|-------|
| overmind-devtools | ^29.2.0 | Visual debugging for Overmind state | [npm](https://npmjs.com/package/overmind-devtools) · [docs](https://overmindjs.org/core/devtools) |

---

## Version Notes

### Breaking Change Warnings

| Package | Note |
|---------|------|
| `graphql` | Using v15.x (stable). v16+ has breaking changes with some codegen plugins |
| `@graphql-codegen/*` | Using v1.x/v2.x versions. Newer v5+ versions have different API |
| `subscriptions-transport-ws` | Deprecated but functional. Consider `graphql-ws` for future upgrades |

### Update Recommendations

| Package | Recommendation |
|---------|---------------|
| `react` | Safe to update within ^19.x |
| `@mantine/*` | Safe to update within ^8.x (major UI framework) |
| `vite` | Safe to update within ^6.x |
| `typescript` | Use tilde (~) to stay within minor version |

### Peer Dependencies

| Package | Requires |
|---------|----------|
| `@mantine/*` | `react ^18.0 || ^19.0`, `react-dom ^18.0 || ^19.0` |
| `overmind-react` | `react ^17 || ^18 || ^19` |
| `@xstate/react` | `react ^18.0 || ^19.0`, `xstate ^5.0` |
| `formik` | `react ^16.8 || ^17 || ^18 || ^19` |

---

## Package Categories Summary

| Category | Count | Packages |
|----------|-------|----------|
| **Core Framework** | 2 | react, react-dom |
| **UI Framework** | 9 | @mantine/*, @emotion/*, styled-components |
| **State Management** | 5 | overmind*, xstate, @xstate/react |
| **Routing** | 2 | react-router-dom, use-react-router-breadcrumbs |
| **GraphQL** | 2 | graphql, subscriptions-transport-ws |
| **Authentication** | 2 | supertokens-* |
| **Forms & Validation** | 2 | formik, yup |
| **Data Tables** | 1 | @tanstack/react-table |
| **Date/Time** | 3 | dayjs, moment-timezone, rrule |
| **Calendar** | 1 | react-big-calendar |
| **File Handling** | 4 | filepond*, react-filepond, react-photo-view |
| **HTTP Client** | 1 | axios |
| **Animation** | 1 | framer-motion |
| **Utilities** | 2 | clsx, uuid |
| **Styling** | 1 | sass |
| **Build Tools** | 2 | vite, @vitejs/plugin-react |
| **TypeScript** | 6 | typescript, @types/* |
| **Code Generation** | 9 | @graphql-codegen/* |
| **Module Generation** | 3 | generate-template-files, inquirer, pg-tables-to-jsonschema |
| **Icons** | 1 | @iconify/react |
| **Linting** | 6 | eslint*, typescript-eslint, globals |
| **PostCSS** | 3 | postcss* |
| **Release Tools** | 2 | release-it, @release-it/bumper |
| **DevTools** | 1 | overmind-devtools |
