# Enterprise360 — Frontend

Microfrontend monorepo for the Enterprise360 platform. The **shell** (Next.js) is the host application that handles routing and authentication. **Remote apps** (React + Vite) are independent microfrontends loaded at runtime via Module Federation.

---

## Architecture

```
                    ┌─────────────────────────────────┐
                    │         shell (Next.js)          │
                    │   - Routing  - Keycloak login    │
                    │   - Layout   - MFE host          │
                    └────────────┬────────────────────┘
                                 │ loads at runtime
               ┌─────────────────┼──────────────────┐
               ▼                                    ▼
  ┌────────────────────┐             ┌──────────────────────┐
  │ dashboard (Vite)   │   . . .     │  future remotes      │
  │  - Charts          │             │  (React + Vite)      │
  │  - Analytics       │             │                      │
  └────────────────────┘             └──────────────────────┘
               │                                    │
               └──────────────┬─────────────────────┘
                              ▼
                 ┌────────────────────────┐
                 │  packages/             │
                 │  ├── ui/    (React)    │
                 │  └── auth/  (TS utils) │
                 └────────────────────────┘
```

| App / Package | Framework | Port | Role |
|---------------|-----------|------|------|
| `apps/shell` | Next.js 16 | 3000 | MFE host, routing, auth |
| `apps/dashboard` | React 19 + Vite 8 | 4200 | First MFE remote |
| `packages/ui` | React 19 | — | Shared component library |
| `packages/auth` | TypeScript | — | Keycloak PKCE token helpers |

Backend: Spring Boot 4.2.1 gateway at `:7005` → Keycloak at `:7000`.

---

## Quick Start

### Prerequisites

```powershell
node --version   # v20+
pnpm --version   # v12.x
```

### Install

```powershell
cd Enterprise360/frontend
pnpm install
```

### Dev servers

```powershell
# Start the shell (Next.js)
pnpm nx dev shell

# Start the dashboard remote (Vite)
pnpm nx dev dashboard

# Start both simultaneously
pnpm nx run-many -t dev --parallel
```

---

## Project structure

```
frontend/
├── apps/
│   ├── shell/              ← Next.js 16 (MFE host)
│   └── dashboard/          ← React 19 + Vite 8 (MFE remote)
├── packages/
│   ├── ui/                 ← Shared React components
│   └── auth/               ← Shared Keycloak token utilities
├── nx.json                 ← Nx plugins + task configuration
├── package.json            ← Root workspace manifest
├── pnpm-workspace.yaml     ← pnpm 12 workspace + build allowlist
├── tsconfig.base.json      ← Shared TypeScript compiler options
├── tsconfig.json           ← Root TypeScript project references
├── README.md               ← This file
└── SETUP.md                ← Full manual setup guide
```

---

## Useful commands

```powershell
# Dev
pnpm nx dev shell
pnpm nx dev dashboard

# Build
pnpm nx build shell
pnpm nx build dashboard
pnpm nx run-many -t build           # build everything

# Test
pnpm nx test shell
pnpm nx run-many -t test            # test everything

# E2e (only after adding Playwright — see "Adding E2E tests" below)
pnpm nx e2e shell
pnpm nx e2e dashboard

# CI — only affected projects
pnpm nx affected -t build,test,lint

# Inspect
pnpm nx show projects               # list all projects
pnpm nx show project shell          # show shell's available targets
pnpm nx graph                       # open dependency graph in browser
```

---

## Adding a new microfrontend

```powershell
# 1. Generate the app
pnpm nx g @nx/react:app apps/my-feature --bundler=vite --style=css --no-interactive

# 2. Wire it into Module Federation (see SETUP.md for MFE config steps)
```

---

## Adding E2E tests

E2E projects were removed to keep the repo lean. Add Playwright back to any app when you are ready to write tests:

```powershell
# Add Playwright to an existing app
pnpm nx g @nx/playwright:configuration --project=shell
pnpm nx g @nx/playwright:configuration --project=dashboard

# Run E2E tests (app must be running first, or use --headed)
pnpm nx e2e shell
pnpm nx e2e dashboard
```

The generator creates `apps/<name>-e2e/` with `playwright.config.mts` and a stub spec. It does **not** restart or change the app itself.

---

## Environment variables

The shell reads Keycloak config from environment variables. Create `apps/shell/.env.local`:

```env
KC_ISSUER_URI=http://localhost:7000/realms/enterprise360
KC_CLIENT_ID=enterprise360-frontend
```

The backend gateway (`services/gateway`) handles token exchange — the frontend only needs the issuer URI and client ID (public client, PKCE).

---

## Related

- [Backend gateway](../backend/services/gateway) — Spring Boot 4.2.1, Spring Security 7, Keycloak OAuth2 + PKCE
- [SETUP.md](./SETUP.md) — Full manual workspace setup guide with troubleshooting
