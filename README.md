# Enterprise360 Infrastructure

Keycloak 26.8.2 with an external PostgreSQL. Production adds Nginx for HTTPS.

Run all commands from the `Enterprise360` folder.

## Layout

```
Enterprise360/
├── compose/
│   ├── compose.yaml           # base
│   ├── compose.dev.yaml
│   ├── compose.prod.yaml
│   ├── .env.example
│   └── .env                   # local only, never commit
├── infra/
│   ├── keycloak/
│   │   ├── Dockerfile
│   │   └── config/            # keycloak-dev.conf, keycloak-prod.conf
│   └── nginx/                 # production only
│       ├── templates/enterprise360.conf.template
│       └── certs/             # never commit
└── scripts/
    └── mock-server.py         # dev gateway smoke-test target (python mock-server.py)
```

## Prerequisites

- Docker with Compose v2
- PostgreSQL: on your machine (dev), on `10.200.10.73:5432` (prod)

Create the database once on each server, with a different strong password:

```sql
CREATE USER keycloak WITH PASSWORD 'change-me';
CREATE DATABASE keycloak OWNER keycloak;
```

`pg_hba.conf` must allow the connecting address, and `listen_addresses` must cover it.

---

## Development

### 1. Configure

```bash
cp compose/.env.example compose/.env
```

```properties
KC_DB_URL=jdbc:postgresql://host.docker.internal:5432/keycloak
KC_DB_USERNAME=keycloak
KC_DB_PASSWORD=<password>
KC_BOOTSTRAP_ADMIN_USERNAME=admin
KC_BOOTSTRAP_ADMIN_PASSWORD=<password>
```

### 2. Start

```bash
docker compose -f compose/compose.yaml -f compose/compose.dev.yaml up -d --build
```

Admin console: http://localhost:8080

### 3. Daily commands

```bash
# Status and logs
docker compose -f compose/compose.yaml -f compose/compose.dev.yaml ps
docker compose -f compose/compose.yaml -f compose/compose.dev.yaml logs -f keycloak

# Apply changes to keycloak-dev.conf
docker compose -f compose/compose.yaml -f compose/compose.dev.yaml restart keycloak

# Stop
docker compose -f compose/compose.yaml -f compose/compose.dev.yaml down
```

`log-level=TRACE` can write sensitive data to logs. Prefer `DEBUG` unless you are chasing a specific problem.

---

## Production

### 1. Keycloak config

`infra/keycloak/config/keycloak-prod.conf` must include:

```properties
http-relative-path=/auth
http-management-relative-path=/
```

### 2. Certificates

Place `fullchain.pem` and `privkey.pem` in `infra/nginx/certs/`.

### 3. Environment (`compose/.env` on the server)

```properties
KC_DB_URL=jdbc:postgresql://10.200.10.73:5432/keycloak
KC_DB_USERNAME=keycloak
KC_DB_PASSWORD=<password>
KC_BOOTSTRAP_ADMIN_USERNAME=admin
KC_BOOTSTRAP_ADMIN_PASSWORD=<password>
KC_HOSTNAME=https://app.example.com/auth
NGINX_SERVER_NAME=app.example.com
NGINX_ADMIN_ALLOW_CIDR=<admin network CIDR>
```

### 4. Deploy

```bash
docker compose -f compose/compose.yaml -f compose/compose.prod.yaml up -d --build
docker compose -f compose/compose.yaml -f compose/compose.prod.yaml ps
docker compose -f compose/compose.yaml -f compose/compose.prod.yaml exec nginx nginx -t
```

Admin console: `https://app.example.com/auth/admin/` (allowed network only)

### 5. After first login

Create a permanent admin user, delete the temporary one, remove both `KC_BOOTSTRAP_ADMIN_*` lines, then run the `up -d` command again.

### Routes

| Path | Target |
|---|---|
| `/auth/realms/`, `/auth/resources/` | Keycloak |
| `/auth/admin/` | Keycloak, allowed network only |
| `/api/`, `/oauth2/`, `/login/oauth2/`, `/logout` | `bff-gateway` (not deployed yet) |
| `/` | `frontend` (not deployed yet) |

Routes to services that are not deployed return 502.

### Operations

| Change | Action |
|---|---|
| `keycloak-prod.conf` | `up -d --build` |
| Nginx template | `up -d --force-recreate nginx` |
| Renewed certificates | `exec nginx nginx -s reload` |
| Keycloak upgrade | Back up the database, change `KEYCLOAK_VERSION` in the Dockerfile, `up -d --build` |

Log files are in the `keycloak-logs` volume. Old days' files are not deleted automatically, so add a cleanup job.

---

## Troubleshooting

| Symptom | Check |
|---|---|
| Keycloak unhealthy | `logs keycloak`: usually database URL, password or `pg_hba.conf` |
| 403 on admin console | Client IP in `logs nginx` against `NGINX_ADMIN_ALLOW_CIDR` |
| Redirects to wrong URL | `KC_HOSTNAME` matches the public URL, including `/auth` |
| Subnet overlap error | Change `172.28.0.0/16`, the Nginx IP and the trusted address together |