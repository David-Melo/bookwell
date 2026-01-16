### Services & Docker — `bw-api`

This document is the source-of-truth for the Docker Compose stack under `bw-api/docker/`.

### Compose files

- **Base stack**: `bw-api/docker/docker-compose.yml`
- **Local overrides (ports + hasura-console)**: `bw-api/docker/docker-compose.override.yml`
- **Staging overrides (Caddyfile swap + hasura-console)**: `bw-api/docker/docker-compose.staging.yml`

### How to run (local)

**Env file**: `bw-api/docker/.env` (note: contains real-looking secrets; treat as template).

```bash
cd bw-api/docker
docker compose --env-file ./.env -f docker-compose.yml -f docker-compose.override.yml up -d --build
```

### Services (what exists)

All services are connected to the `api` bridge network (`bw-api/docker/docker-compose.yml`).

| Service (container_name) | Image / build | Purpose | Exposed ports (local) | Volumes / persistence |
| --- | --- | --- | --- | --- |
| **caddy** (`caddy`) | `caddy:2.9.1` | Reverse proxy to Hasura and Nest API | `80:80`, `443:443` | `bw-api/data/` mounted at `/data` |
| **pg-hasura** (`pg-hasura`) | `postgres:17` | Postgres DB for Hasura | `${HASURA_POSTGRES_PUBLIC_PORT}:5432` (override) | `bw-api/data/pg-hasura/` + init scripts `bw-api/docker/pg-hasura/` |
| **hasura** (`hasura`) | `hasura/graphql-engine:v2.47.0` | GraphQL Engine | `${HASURA_PUBLIC_PORT}:8080` (override) | none (metadata/migrations are applied via hasura-console, not by this container directly) |
| **api** (`api`) | build `bw-api/docker/api/Dockerfile` | NestJS HTTP API + Hasura event handlers + auth + uploads + Temporal client | `${API_PUBLIC_PORT}:${API_PRIVATE_PORT}` (override) | `bw-api/api/` → `/opt/app`, `bw-api/data/hasura/` → `/opt/hasura` |
| **mongo** (`mongo`) | `mongo:latest` | MongoDB (used by `TestModule`) | `${MONGO_PUBLIC_PORT}:27017` (override) | `bw-api/data/mongo/` |
| **pg_temporal** (`pg_temporal`) | `postgres:16` | Postgres DB for Temporal | `${TEMPORAL_POSTGRES_PUBLIC_PORT}:5432` (override) | `bw-api/data/pg_temporal/` |
| **temporal** (`temporal`) | `temporalio/auto-setup:1.27.2` | Temporal server (auto-setup) | not exposed by default | mounts `bw-api/docker/temporal/` for dynamic config |
| **pg-auth** (`pg-auth`) | `postgres:16` | Postgres DB for Supertokens | `${AUTH_POSTGRES_PUBLIC_PORT}:5432` (override) | `bw-api/data/pg-auth/` |
| **supertokens** (`supertokens`) | `registry.supertokens.io/supertokens/supertokens-postgresql:10.1` | Supertokens Core (auth/session) | `${AUTH_PUBLIC_PORT}:3567` (override) | none (persists in `pg-auth`) |
| **hasura-console** (`hasura-console`) | build `bw-api/docker/hasura-console/Dockerfile` | Hasura CLI + console + apply metadata/migrations | `9695`, `9693` | `bw-api/data/hasura/` → `/opt/hasura` |

**Not enabled (commented out)**:

- `temporal_ui` (commented out in `docker-compose.yml` and `docker-compose.override.yml`)

### Caddy routing

- **Local**: `bw-api/docker/local/Caddyfile`
  - Routes `api.rockwellapp.com` → `hasura:8080`
  - Routes `ops.rockwellapp.com` → `api:3000`
  - Uses TLS with cert/key expected at `/opt/local/_wildcard.rockwellapp.com.pem` and `/opt/local/_wildcard.rockwellapp.com-key.pem` (provided by mounting `bw-api/docker/local/` into the container).
  - **If those files are missing**, Caddy will fail to start TLS (no generation logic is present in repo).
- **Staging**: `bw-api/docker/staging/Caddyfile`
  - Routes `api.webookwell.com` → `hasura:8080`
  - Routes `ops.webookwell.com` → `api:3000`
  - No TLS config in the file (relies on defaults/external TLS termination).

### What the `api` container runs

- Dockerfile: `bw-api/docker/api/Dockerfile`
  - Installs `@nestjs/cli`, `typescript`, `ts-node`, `pm2` globally
- Entrypoint: `entrypoint: run "pm2-runtime pm2.json"` (compose)
  - `run` script: `bw-api/docker/api/run.sh` (runs `yarn --production=false` then executes the passed command)
  - PM2 config: `bw-api/api/pm2.json`
    - `api-server`: `yarn start` (Nest app)
    - `temporal-worker`: `yarn worker:start` (runs `src/temporal/temporal.worker.ts`)

### Deployment script (staging)

There is a deployment script: `bw-api/docker/deploy.sh`.

**Warning:** it runs `docker stop $(docker ps -aq)` and `docker compose rm -f`, which will stop/remove *all* containers on the host. Treat it as a single-purpose VM script, not a shared machine tool.
