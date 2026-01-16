### Operations runbook — `bw-api`

**Updates (2026-01-16)**

- Added centralized logging section (Grafana/Loki/Promtail).

This runbook focuses on **how to run, observe, and debug** the Docker Compose stack defined in `bw-api/docker/`.

### Start / stop / restart

#### Start (local)

```bash
cd bw-api/docker
docker compose --env-file ./.env -f docker-compose.yml -f docker-compose.override.yml up -d --build
```

#### Stop (local)

```bash
cd bw-api/docker
docker compose -f docker-compose.yml -f docker-compose.override.yml down
```

#### Restart a single service

```bash
cd bw-api/docker
docker compose -f docker-compose.yml -f docker-compose.override.yml restart api
```

### Logs: where to look

#### Centralized logging (Grafana/Loki) — recommended

The stack includes a centralized logging solution. All container logs are automatically collected by Promtail and stored in Loki for querying via Grafana.

**Access Grafana:**

- Local: `https://logs.rockwellapp.com` (via Caddy) or `http://localhost:3001` (direct)
- Staging: `https://logs.webookwell.com` (via Caddy)
- Default credentials: see `GRAFANA_ADMIN_USER` and `GRAFANA_ADMIN_PASSWORD` in `.env`

**Useful LogQL queries in Grafana:**

```logql
# All logs from the api container
{container_name="api"}

# All logs from the api container containing "error" (case insensitive)
{container_name="api"} |~ "(?i)error"

# All Hasura logs
{container_name="hasura"}

# Filter Hasura logs for event trigger activity
{container_name="hasura"} |~ "event-trigger"

# All Supertokens logs
{container_name="supertokens"}

# Logs from multiple containers
{container_name=~"api|hasura|supertokens"}
```

**Note:** Container names are extracted automatically by Promtail from Docker container metadata.

#### Container logs (CLI fallback)

```bash
cd bw-api/docker
docker compose -f docker-compose.yml -f docker-compose.override.yml logs -f --tail=200 api
docker compose -f docker-compose.yml -f docker-compose.override.yml logs -f --tail=200 hasura
docker compose -f docker-compose.yml -f docker-compose.override.yml logs -f --tail=200 temporal
docker compose -f docker-compose.yml -f docker-compose.override.yml logs -f --tail=200 supertokens
```

#### "What good looks like"

- **api**: logs "Started API Listening On Port: [3000]" (see `bw-api/api/src/main.ts`)
- **hasura**: starts and binds `:8080`
- **temporal**: auto-setup completes and listens on `:7233` (internal)
- **supertokens**: starts and connects to `pg-auth`

### Health / readiness

- No explicit healthchecks are defined for most services in `docker-compose.yml`.
- The `hasura-console` service depends on `hasura` being "healthy" via compose condition in override/staging files, but the `hasura` service itself does not define a `healthcheck:` in this repo. If you see startup ordering issues, treat the compose `service_healthy` dependency as *non-functional* until a healthcheck exists.

### Common incidents & playbooks

#### 1) Hasura is up but event triggers are failing / retrying

Symptoms:

- Hasura logs show event trigger errors and retries.
- Side effects (user provisioning, document disable logic, booking series sync) are not happening.

Check:

- **Webhook URL** matches the running environment:
  - `API_HASURA_EVENT_ENDPOINT` in env (example in `bw-api/docker/.env`)
  - Metadata uses `webhook_from_env` in `bw-api/data/hasura/metadata/databases/default/tables/public_*.yaml`
- **Secret header name/value**:
  - Metadata sends header `api-auth: <API_HASURA_SECRET>` (see `bw-api/data/hasura/metadata/databases/default/tables/public_*.yaml`)
  - Nest reads expected header name from `API_HASURA_SECRET_NAME` and compares using `API_HASURA_SECRET` (`bw-api/api/src/app.module.ts`)
  - If `API_HASURA_SECRET_NAME` isn't `api-auth`, Nest may reject because it's looking for a different header than Hasura is sending.

Debug:

- Tail Hasura + api logs together.
- Confirm `api` is reachable from `hasura` network (both are on network `api`).

#### 2) Upload endpoints return 401/403 or fail session checks

Symptoms:

- `/upload/*` returns auth errors.

Check:

- `APP_HOST` is correct for your frontend origin (CORS in `bw-api/api/src/main.ts`).
- Supertokens is reachable from `api`:
  - `AUTH_CORE_HOST` env (wired in `bw-api/api/src/app.module.ts`)
- Session cookies are being sent by the client.

Debug:

- Inspect response headers for Supertokens CORS headers (`supertokens.getAllCORSHeaders()`).
- Verify Supertokens container logs.

#### 3) Auth provisioning from Hasura "users" insert fails

Symptoms:

- Creating a user in Hasura does not result in a working Supertokens account.
- Hasura event trigger retries for `user-created`.

Check:

- `AUTH_FAKE_PASS` is set (used by `bw-api/api/src/user/user.service.ts`).
- SendGrid variables exist (`SENDGRID_API_KEY`, templates) because invitation flow sends email via `MailService`.
- Hasura admin secret is correct; Nest uses it to call Hasura (`auth.service.ts`, `user.service.ts`).

Debug:

- Look for errors from EmailPassword signup, Hasura mutations, or SendGrid send errors in `api` logs.

#### 4) Temporal workflow calls fail / hang

Symptoms:

- `GET /test/run/:id` returns error or never completes.

Check:

- Temporal server is running (`temporal` container).
- The worker is running:
  - In Docker, worker is managed by PM2 (`bw-api/api/pm2.json` → `temporal-worker`).

Debug:

- Tail `api` logs (worker logs are merged via PM2 in container).
- Confirm Temporal address configuration is consistent:
  - Worker connects to `temporal` (see `bw-api/api/src/temporal/temporal.worker.ts`)
  - Client connects to `temporal:7233` (see `bw-api/api/src/temporal/temporal.provider.ts`)

#### 5) Caddy fails to start locally (TLS/certs)

Symptoms:

- `caddy` container exits; port 443 not bound.

Check:

- Local Caddyfile expects wildcard cert files:
  - `bw-api/docker/local/Caddyfile` references `/opt/local/_wildcard.rockwellapp.com.pem` and `...-key.pem`
- Those files must exist inside the container via the mounted `./local` volume (see `docker-compose.override.yml`).

Mitigation:

- For local dev, either provide the cert/key files or change the Caddyfile to a non-TLS local config (not part of this docs-only task).

#### 6) Grafana/Loki not showing logs

Symptoms:

- Grafana UI loads but queries return no results.
- `logs.rockwellapp.com` or `http://localhost:3001` is unreachable.

Check:

- All three logging containers are running:
  ```bash
  docker compose -f docker-compose.yml -f docker-compose.override.yml ps loki promtail grafana
  ```
- Promtail can access Docker logs:
  - Container mounts `/var/lib/docker/containers` read-only
  - Verify Promtail logs: `docker compose logs promtail`
- Loki is receiving data:
  - Check Loki logs: `docker compose logs loki`
- Grafana datasource is configured:
  - Provisioned via `bw-api/docker/grafana/provisioning/datasources/loki.yml`

Debug:

- Check if Loki is healthy: `curl -s http://localhost:3100/ready` (from inside the docker network)
- In Grafana, go to Connections → Data sources → Loki → Test to verify connectivity
- Verify container names are being extracted: query `{job="docker"}` to see all logs without filtering

### Debug checklist (quick)

- `docker compose ps` shows all containers healthy/running (or at least not restarting).
- `docker compose logs -f api` shows Nest started on expected port.
- `curl http://localhost:${HASURA_PUBLIC_PORT}/v1/graphql` responds (or Hasura container logs show it's bound).
- Hasura metadata is applied (use `hasura-console` if needed).
- Auth: Supertokens container reachable and `APP_HOST` matches your frontend.

### Staging deploy notes

The script `bw-api/docker/deploy.sh` is a host-level automation tool.

**Warning:** It stops/removes all containers on the machine. Review before using on any shared host.
