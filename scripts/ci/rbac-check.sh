#!/usr/bin/env bash
# Checks the role rules: builds an empty copy of the database, runs every database change, then
# tests/rbac/checks.sql as an admin and as a regular user. With --stage4 it also applies the
# draft in docs/rbac/stage-4-lock-catalog.sql first and checks regular users are locked out.
# tests/rbac/functions.sql then checks the checked catalog functions (stage 3) both ways.
#
#   PSQL="psql -h 127.0.0.1 -U postgres" scripts/ci/rbac-check.sh [--stage4]
set -euo pipefail
cd "$(dirname "$0")/../.."
PSQL=${PSQL:-psql}
DB=rbac_check
STAGE4=off
[ "${1:-}" = --stage4 ] && STAGE4=on

run() { $PSQL -X -q -v ON_ERROR_STOP=1 "$@"; }

run -d postgres -c "drop database if exists $DB" -c "create database $DB"
run -d "$DB" < scripts/ci/supabase-stub.sql
for f in supabase/migrations/*.sql; do
  run -d "$DB" < "$f" > /dev/null 2>&1 || { echo "Database change failed: $f"; run -d "$DB" < "$f"; exit 1; }
done
[ "$STAGE4" = on ] && run -d "$DB" < docs/rbac/stage-4-lock-catalog.sql
run -d "$DB" -c "alter database $DB set rbac.stage4 = '$STAGE4'"
run -d "$DB" < tests/rbac/checks.sql
run -d "$DB" < tests/rbac/functions.sql
run -d postgres -c "drop database $DB"
