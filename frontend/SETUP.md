# Enterprise360 Frontend — Manual Nx Workspace Setup

> Step-by-step reference for recreating this workspace from scratch on any machine.
> Written from actual setup experience on Windows 10 with Node 26 + pnpm 12.

---

## Stack

| Layer | Tool | Version |
|-------|------|---------|
| Monorepo orchestrator | Nx | 24.1.0 |
| Package manager | pnpm | 12.x |
| Shell app (MFE host) | Next.js | 16.x |
| Remote apps | React + Vite | 19.x / 8.x |
| E2E testing | Playwright | 1.66.x |
| Language | TypeScript | 6.x |

---

## 1. Prerequisites

```powershell
node --version    # v20+ required (v26 tested)
pnpm --version    # 12.x — install: npm add --global pnpm
```

---

## 2. Create the directory

```powershell
mkdir Enterprise360\frontend
cd Enterprise360\frontend
```

---

## 3. Create `package.json`

This is the workspace root manifest. **Do not put pnpm settings here** — pnpm 12 ignores the old `"pnpm"` field. All pnpm config goes in `pnpm-workspace.yaml`.

```json
{
  "name": "@enterprise360/source",
  "version": "0.0.0",
  "license": "MIT",
  "scripts": {
    "dev:shell":     "pnpm nx dev shell",
    "dev:dashboard": "pnpm nx dev dashboard",
    "build":         "pnpm nx run-many -t build",
    "test":          "pnpm nx run-many -t test"
  },
  "private": true,
  "dependencies": {},
  "devDependencies": {
    "nx": "24.1.0"
  },
  "packageManager": "pnpm@12.18.0"
}
```

---

## 4. Create `pnpm-workspace.yaml`

In pnpm 12, **all pnpm configuration lives here**, not in `package.json`.

```yaml
packages:
  - 'apps/*'
  - 'packages/*'

# pnpm 12 blocks all install scripts by default for security.
# List packages that are allowed to run their build/postinstall scripts.
# Note: after the first `pnpm install --allow-build <pkg>` run, pnpm also
# auto-appends an `allowBuilds` map here — that is normal, leave it.
onlyBuiltDependencies:
  - '@swc/core'
  - 'nx'
  - 'esbuild'
  - 'lightningcss'
  - 'next'
```

After your first install, pnpm will auto-append an `allowBuilds` section — that is correct behaviour, do not remove it:

```yaml
# pnpm auto-adds this after first --allow-build run:
allowBuilds:
  '@swc/core': true
  nx: true
  sharp: false
  esbuild: false
```

---

## 5. Create `nx.json`

Minimal starting config — plugins are automatically appended by `nx add` and generators.

```json
{
  "$schema": "./node_modules/nx/schemas/nx-schema.json",
  "namedInputs": {
    "default": ["{projectRoot}/**/*", "sharedGlobals"],
    "production": [
      "default",
      "!{projectRoot}/**/?(*.)+(spec|test).[jt]s?(x)?(.snap)",
      "!{projectRoot}/tsconfig.spec.json",
      "!{projectRoot}/src/test-setup.[jt]s"
    ],
    "sharedGlobals": []
  },
  "plugins": []
}
```

After running `nx add @nx/next`, `nx add @nx/react`, and the app generators, Nx will have auto-registered these plugins inside `nx.json`:
- `@nx/js/typescript` — TypeScript build + typecheck inference
- `@nx/next/plugin` — Next.js build/dev/start task inference
- `@nx/vite/plugin` — Vite build/dev/preview task inference
- `@nx/playwright/plugin` — Playwright e2e task inference

---

## 6. Create `tsconfig.base.json`

Shared compiler options inherited by every project in the workspace.

```json
{
  "compilerOptions": {
    "composite": true,
    "declarationMap": true,
    "emitDeclarationOnly": true,
    "importHelpers": true,
    "isolatedModules": true,
    "lib": ["es2022"],
    "module": "nodenext",
    "moduleResolution": "nodenext",
    "noEmitOnError": true,
    "noFallthroughCasesInSwitch": true,
    "noImplicitOverride": true,
    "noImplicitReturns": true,
    "noUnusedLocals": true,
    "skipLibCheck": true,
    "strict": true,
    "target": "es2022",
    "customConditions": ["@enterprise360"],
    "paths": {}
  }
}
```

---

## 7. Create `tsconfig.json` (root)

Root-level TypeScript project references. Nx generators append entries here as you add apps and libs.

```json
{
  "files": [],
  "references": []
}
```

---

## 8. Install Nx

The first install needs explicit `--allow-build` flags because `onlyBuiltDependencies` in
`pnpm-workspace.yaml` requires a lockfile to be regenerated before it takes effect.

```powershell
pnpm install --allow-build @swc/core --allow-build nx

# Verify Nx is accessible
pnpm nx --version
# Expected: Local: v24.1.0
```

> **Why `--allow-build`?**
> pnpm 12 blocks ALL install scripts by default. `@swc/core` (native Rust compiler bindings)
> and `nx` (post-install daemon) must run scripts. After this first run, pnpm writes an
> `allowBuilds` map to `pnpm-workspace.yaml` automatically — future installs need no flags.

---

## 9. Add framework plugins

> **Important:** `nx add` only accepts one package at a time. Run these separately.

```powershell
# Next.js plugin (also installs next, react, react-dom)
pnpm nx add @nx/next --allow-build next --allow-build esbuild

# React + Vite plugin
pnpm nx add @nx/react --allow-build esbuild --allow-build vite
```

Each command updates `package.json`, `nx.json`, and `pnpm-workspace.yaml` automatically.

---

## 10. Generate apps

> On Windows, app generators run `pnpm install` internally and can take **3–5 minutes** each
> due to Windows Defender scanning newly written files. This is normal.

### Shell app (Next.js — MFE host)

```powershell
pnpm nx g @nx/next:app apps/shell --style=css --no-interactive
```

Generates: `apps/shell/` and `apps/shell-e2e/` (Playwright).

### Dashboard app (React + Vite — MFE remote)

```powershell
pnpm nx g @nx/react:app apps/dashboard --bundler=vite --style=css --no-interactive
```

Generates: `apps/dashboard/` and `apps/dashboard-e2e/` (Playwright).

> To skip e2e project generation, add `--e2eTestRunner=none`.

---

## 11. Generate shared packages

```powershell
# Shared React UI component library
pnpm nx g @nx/react:lib packages/ui --style=css --no-interactive

# Shared TypeScript utilities (Keycloak auth helpers)
pnpm nx g @nx/js:lib packages/auth --no-interactive
```

---

## 12. Verify the workspace

```powershell
# Lists all registered projects
pnpm nx show projects
# Expected: ["@enterprise360/dashboard-e2e","@enterprise360/dashboard",
#            "@enterprise360/shell-e2e","@enterprise360/auth",
#            "@enterprise360/ui","@enterprise360/shell"]

# Opens interactive dependency graph in browser
pnpm nx graph
```

---

## Final workspace structure

```
frontend/
├── apps/
│   ├── shell/              ← Next.js 16 (MFE host)
│   ├── shell-e2e/          ← Playwright e2e for shell
│   ├── dashboard/          ← React 19 + Vite 8 (MFE remote)
│   └── dashboard-e2e/      ← Playwright e2e for dashboard
├── packages/
│   ├── ui/                 ← Shared React components
│   └── auth/               ← Shared Keycloak token utilities
├── node_modules/
├── nx.json                 ← Nx plugins + task defaults
├── package.json            ← Root workspace manifest
├── pnpm-lock.yaml          ← Lockfile (commit this)
├── pnpm-workspace.yaml     ← pnpm 12 workspace config + build allowlist
├── tsconfig.base.json      ← Shared TS compiler options
├── tsconfig.json           ← Root TS project references
├── README.md               ← Project overview + quick start
└── SETUP.md                ← This file
```

---

## Common Nx commands

```powershell
# Start individual apps
pnpm nx dev shell
pnpm nx dev dashboard

# Build everything
pnpm nx run-many -t build

# Run only what changed (for CI)
pnpm nx affected -t build,test,lint

# E2e tests
pnpm nx e2e shell
pnpm nx e2e dashboard

# View project dependency graph
pnpm nx graph

# Inspect a project's available targets
pnpm nx show project shell

# Add a new lib
pnpm nx g @nx/react:lib packages/my-new-lib

# Add a new app
pnpm nx g @nx/react:app apps/my-new-app --bundler=vite
```

---

## Troubleshooting (Windows)

| Error | Cause | Fix |
|-------|-------|-----|
| `ERR_PNPM_IGNORED_BUILDS` | pnpm 12 blocks all build scripts by default | Add to `onlyBuiltDependencies` in `pnpm-workspace.yaml`, or pass `--allow-build <name>` on install |
| `The "pnpm" field in package.json is no longer read` | pnpm 12 removed `package.json["pnpm"]` support | Move all pnpm settings to `pnpm-workspace.yaml` |
| `Failed to create symlink … Access is denied` | Windows Defender scans newly written files mid-create | Retry the command — Defender clears after first scan. Enable Developer Mode for a permanent fix. |
| `node-linker=hoisted` in `.npmrc` ignored | pnpm 12 no longer reads all keys from `.npmrc` | Use `pnpm-workspace.yaml` for pnpm settings |
| `nx add @nx/next @nx/react` only adds the first package | `nx add` accepts only one package at a time | Run `nx add` once per package |
| Generator takes 4–5 minutes on Windows | Nx generator runs `pnpm install` internally, Defender scans all new files | Normal on Windows — wait it out |
