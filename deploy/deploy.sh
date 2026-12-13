#!/usr/bin/env bash
# Deploys core-api: build, migrate the central database, migrate every company's database, then start the new version.
# Usage: deploy/deploy.sh [path to core-api]   (default: ../core-api, beside this repository)
# A failed central migration stops the deploy. A failed company is reported, the new version still starts for the
# others, and this script exits 1.
# Local stack only for now; a server environment brings its own compose file.
set -euo pipefail

core=${1:-$(dirname "$0")/../../core-api}
compose=(docker compose -f "$core/compose.yaml")

# Migrations go straight to PostgreSQL, not through the pooler, and give up rather than wait long on a locked table.
artisan() {
  "${compose[@]}" run --rm --no-deps -T -e DB_HOST=postgres -e DB_PORT=5432 -e PGOPTIONS='-c lock_timeout=10s' \
    core-api php artisan "$@"
}

"${compose[@]}" build

artisan migrate --force --isolated=1

companies=0
artisan tenants:migrate --isolated=1 || companies=$?

"${compose[@]}" up -d

if [ "$companies" -ne 0 ]; then
  echo "DEPLOYED WITH FAILURES: see the report above, fix the cause, then run tenants:migrate again." >&2
  exit 1
fi
echo "Deployed."
