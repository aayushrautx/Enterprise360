# Keycloak Realm Import

The `enterprise360` realm is stored in `infra/keycloak/realms/realm-export.json` and is
automatically imported when Keycloak starts for the first time. If the realm already exists,
Keycloak skips the import silently — so the flag is always safe to leave on.

## How it works

| Mode | Mechanism |
|------|-----------|
| **Dev (Docker Compose)** | `realms/` is bind-mounted into `/opt/keycloak/data/import`; `--import-realm` flag added to `start-dev` |
| **Prod (Docker image)** | `realms/` is copied into the image at build time (`COPY realms/ /opt/keycloak/data/import/`); `--import-realm` flag added to `start --optimized` |
| **Manual / local JAR** | Copy `realm-export.json` anywhere and run `kc.sh start-dev --import-realm` with `KC_DATA_DIR` pointing at its parent |

## Dev quick-start

```bash
# From the repo root — first time ever, realm is imported automatically
docker compose -f compose/compose.yaml -f compose/compose.dev.yaml up keycloak

# Check Keycloak admin console
# http://localhost:8080  (admin / password from .env KC_BOOTSTRAP_ADMIN_*)
```

After first boot the realm persists in the Postgres volume. Subsequent restarts skip the import.

## Manual import (without Docker)

If you run Keycloak directly (e.g. during backend development without compose):

```bash
# Point kc.sh at the realms directory and start
export KC_IMPORT=/path/to/Enterprise360/infra/keycloak/realms
./bin/kc.sh start-dev --import-realm
```

Or use the Keycloak Admin CLI after Keycloak is already running:

```bash
./bin/kcadm.sh config credentials \
  --server http://localhost:8080 \
  --realm master \
  --user admin --password <admin-password>

./bin/kcadm.sh create partialImport \
  -r enterprise360 \
  -s ifResourceExists=SKIP \
  -f /path/to/realm-export.json
```

## Updating the realm

1. Make changes in the Keycloak admin console.
2. Export: **Realm settings → Action → Partial export** (tick "Groups and Roles" + "Clients").
3. Replace `infra/keycloak/realms/realm-export.json` with the downloaded file.
4. Commit the new file — the next clean environment will pick it up automatically.

> **Note:** The exported file contains `"secret": "**********"` for confidential clients —
> that placeholder is intentional and safe to commit. The actual secret lives in `.env` /
> environment variables and is set by Keycloak on first run.
