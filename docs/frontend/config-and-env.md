# Configuration & Environment

## Environment Variables

### Template

```env
# example.env (copy to .env)
VITE_APP_NAME=Bookwell
VITE_AUTH_API_HOST=https://ops.rockwellapp.com
VITE_APP_HOST=https://app.rockwellapp.com:5173
VITE_GQL_API_URL=https://api.rockwellapp.com/v1/graphql
VITE_GQL_API_WS_URL=wss://api.rockwellapp.com/v1/graphql
VITE_UPLOAD_API_URL=https://ops.rockwellapp.com/upload
```

### Variable Reference

| Variable | Required | Description | Default |
|----------|----------|-------------|---------|
| `VITE_APP_NAME` | Yes | Application display name | `Bookwell` |
| `VITE_AUTH_API_HOST` | Yes | Supertokens auth API URL | - |
| `VITE_APP_HOST` | Yes | Frontend app URL (for CORS) | - |
| `VITE_GQL_API_URL` | Yes | Hasura GraphQL HTTP endpoint | - |
| `VITE_GQL_API_WS_URL` | Yes | Hasura GraphQL WebSocket endpoint | - |
| `VITE_UPLOAD_API_URL` | Yes | File upload API endpoint | - |

---

## Accessing Environment Variables

Vite exposes environment variables via `import.meta.env`:

```typescript
// In components/actions
const appName = import.meta.env.VITE_APP_NAME
const apiUrl = import.meta.env.VITE_GQL_API_URL

// TypeScript types (vite-env.d.ts)
interface ImportMetaEnv {
    readonly VITE_APP_NAME: string
    readonly VITE_AUTH_API_HOST: string
    // ...
}
```

> **Note**: Only variables prefixed with `VITE_` are exposed to the client.

---

## Vite Configuration

```typescript
// vite.config.ts
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import path from 'path'
import fs from 'fs'

export default defineConfig({
    plugins: [react()],
    
    server: {
        host: "app.rockwellapp.com",
        https: {
            key: fs.readFileSync('./dev/_wildcard.rockwellapp.com-key.pem'),
            cert: fs.readFileSync('./dev/_wildcard.rockwellapp.com.pem'),
        },
    },
    
    resolve: {
        alias: {
            'src': path.resolve(__dirname, 'src'),
        },
    },
    
    build: {
        sourcemap: true
    }
})
```

### Key Configuration

| Setting | Value | Description |
|---------|-------|-------------|
| `server.host` | `app.rockwellapp.com` | Dev server hostname |
| `server.https` | SSL certificates | Enable HTTPS locally |
| `resolve.alias.src` | `src/` directory | Path alias for imports |
| `build.sourcemap` | `true` | Generate sourcemaps |

---

## SSL Certificates

Local development requires SSL certificates in `./dev/`:

```
dev/
├── _wildcard.rockwellapp.com-key.pem  # Private key
└── _wildcard.rockwellapp.com.pem      # Certificate
```

### Generating Certificates

Use [mkcert](https://github.com/FiloSottile/mkcert) or similar tool:

```bash
mkcert -install
mkcert "*.rockwellapp.com"
```

---

## TypeScript Configuration

### tsconfig.json

```json
{
    "compilerOptions": {
        "target": "ES2020",
        "useDefineForClassFields": true,
        "lib": ["ES2020", "DOM", "DOM.Iterable"],
        "module": "ESNext",
        "moduleResolution": "bundler",
        "resolveJsonModule": true,
        "isolatedModules": true,
        "noEmit": true,
        "jsx": "react-jsx",
        "strict": true,
        "noUnusedLocals": false,
        "noUnusedParameters": false,
        "noFallthroughCasesInSwitch": true,
        "baseUrl": ".",
        "paths": {
            "src/*": ["src/*"]
        }
    },
    "include": ["src"]
}
```

### Key Settings

| Setting | Value | Purpose |
|---------|-------|---------|
| `strict` | `true` | Enable strict type checking |
| `baseUrl` + `paths` | `src/*` | Allow `import from 'src/...'` |
| `jsx` | `react-jsx` | React 17+ JSX transform |

---

## PostCSS Configuration

```javascript
// postcss.config.cjs
module.exports = {
    plugins: {
        'postcss-preset-mantine': {},
        'postcss-simple-vars': {
            variables: {
                'mantine-breakpoint-xs': '36em',
                'mantine-breakpoint-sm': '48em',
                'mantine-breakpoint-md': '62em',
                'mantine-breakpoint-lg': '75em',
                'mantine-breakpoint-xl': '88em',
            },
        },
    },
}
```

---

## ESLint Configuration

```javascript
// eslint.config.js
import js from '@eslint/js'
import globals from 'globals'
import reactHooks from 'eslint-plugin-react-hooks'
import reactRefresh from 'eslint-plugin-react-refresh'
import tseslint from 'typescript-eslint'

export default tseslint.config(
    { ignores: ['dist'] },
    {
        extends: [js.configs.recommended, ...tseslint.configs.recommended],
        files: ['**/*.{ts,tsx}'],
        languageOptions: {
            ecmaVersion: 2020,
            globals: globals.browser,
        },
        plugins: {
            'react-hooks': reactHooks,
            'react-refresh': reactRefresh,
        },
        rules: {
            ...reactHooks.configs.recommended.rules,
            'react-refresh/only-export-components': [
                'warn',
                { allowConstantExport: true },
            ],
        },
    }
)
```

---

## GraphQL Codegen Configuration

See [graphql.md](./graphql.md) for detailed codegen configuration.

```yaml
# graphql.codegen.yml
schema:
  - "http://localhost:8080/v1/graphql":
      headers:
        x-hasura-admin-secret: hasura
documents: "src/state/**/*.graphql"
```

> **Note**: Requires running Hasura instance for schema introspection.

---

## Vercel Configuration

```json
// vercel.json
{
    "rewrites": [
        { "source": "/(.*)", "destination": "/index.html" }
    ]
}
```

This enables client-side routing by redirecting all requests to `index.html`.

---

## Release Configuration

```json
// package.json
{
    "release-it": {
        "github": {
            "release": true,
            "changelog": "git log --pretty=format:\"* %s (%h)\" ${from}...${to}"
        },
        "npm": false,
        "plugins": {
            "@release-it/bumper": {
                "out": ["README.md", "package.json"]
            }
        }
    }
}
```

---

## Environment-Specific Notes

### Development

- Uses HTTPS via local certificates
- Dev server runs on port 5173
- GraphQL points to local Hasura instance
- Hot module replacement enabled

### Production

- Built with `yarn build`
- Deployed to Vercel
- Environment variables set in Vercel dashboard
- Sourcemaps enabled for debugging

---

## Troubleshooting

### "Certificate not found" error

Ensure SSL certificates exist in `./dev/` directory.

### "Cannot connect to GraphQL" error

1. Check Hasura is running: `http://localhost:8080`
2. Verify `VITE_GQL_API_URL` in `.env`
3. Check network tab for CORS errors

### "Module not found" error

1. Verify path alias works: `src/*`
2. Run `yarn install` to ensure dependencies
3. Check `tsconfig.json` paths configuration
