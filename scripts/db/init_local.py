#!/usr/bin/env python3
"""
Local Postgres initialisation for Enterprise360.

Usage:
    python scripts/db/init_local.py

All passwords are read from compose/.env — no manual env exports needed.
Requires psql on PATH and a running Postgres instance.
"""

import os
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).parent
ROOT = HERE.parent.parent
ENV_FILE = ROOT / "compose" / ".env"


def load_env_file(path: Path) -> None:
    if not path.exists():
        print(f"⚠  {path} not found — copy compose/.env.example to compose/.env first.")
        sys.exit(1)
    for line in path.read_text().splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, _, value = line.partition("=")
        value = value.split("#")[0].strip()
        os.environ.setdefault(key.strip(), value)


def require_env(key: str) -> str:
    value = os.environ.get(key)
    if not value:
        print(f"✖  Missing required variable: {key}\n   Add it to compose/.env", file=sys.stderr)
        sys.exit(1)
    return value


def run_sql(script: Path, psql_vars: dict[str, str], pg_env: dict[str, str]) -> None:
    var_args = [arg for k, v in psql_vars.items() for arg in ("-v", f"{k}={v}")]
    cmd = [
        "psql",
        "-U", os.environ.get("POSTGRES_SUPERUSER", "postgres"),
        "-h", os.environ.get("POSTGRES_HOST", "localhost"),
        "-p", os.environ.get("POSTGRES_PORT", "5432"),
        "-v", "ON_ERROR_STOP=1",
        *var_args,
        "-f", str(script),
    ]
    print(f"\n▶  {script.name}")
    result = subprocess.run(cmd, env=pg_env)
    if result.returncode != 0:
        print(f"✖  {script.name} failed (exit {result.returncode})", file=sys.stderr)
        sys.exit(result.returncode)
    print(f"✔  {script.name} done")


def main() -> None:
    load_env_file(ENV_FILE)

    pg_env = os.environ.copy()
    pg_env["PGPASSWORD"] = require_env("POSTGRES_SUPERUSER_PASSWORD")

    run_sql(HERE / "01-enterprise360.sql", {"password": require_env("ENTERPRISE360_DB_PASSWORD")}, pg_env)
    run_sql(HERE / "02-keycloak.sql",      {"password": require_env("KC_DB_PASSWORD")},            pg_env)

    print("\n✔  All databases initialised.")


if __name__ == "__main__":
    main()
