#!/usr/bin/env bash
# Checks the role rules: builds an empty copy of the database, runs every database change, then
# tests/rbac/checks.sql as an admin and as a regular user (regular users are locked out of
# direct catalog writes since stage 4).
# tests/rbac/functions.sql then checks the checked catalog functions (stage 3) both ways.
# tests/rbac/library-removal.sql checks that removing a series clears that person's marks on it.
# tests/rbac/security-recheck.sql checks limits and rights from the 26 Dec 2026 security recheck.
# tests/rbac/catalog-totals.sql checks the counts on the Catalog totals page, and who can see them.
# tests/rbac/english-publishers.sql checks how series from print publishers' lists wait for a check.
# tests/rbac/needs-attention.sql checks that a fixed series gets its warnings worked out again.
# tests/rbac/ebooks.sql checks that a known ebook's ISBN never gets onto a book.
# tests/rbac/isbndb.sql checks which series ISBNdb is asked about, and that users cannot reach it.
# tests/rbac/isbndb-removal.sql checks that everything from ISBNdb can be taken out again, and only that.
# tests/rbac/isbn-checks.sql checks which ISBNs are due a check, and that a person's word on one stands.
# tests/rbac/reader-backup.sql checks that a copy of readers' marks can be restored, and is server only.
#
#   PSQL="psql -h 127.0.0.1 -U postgres" scripts/ci/rbac-check.sh
set -euo pipefail
cd "$(dirname "$0")/../.."
PSQL=${PSQL:-psql}
DB=rbac_check

run() { $PSQL -X -q -v ON_ERROR_STOP=1 "$@"; }

run -d postgres -c "drop database if exists $DB" -c "create database $DB"
run -d "$DB" < scripts/ci/supabase-stub.sql
for f in supabase/migrations/*.sql; do
  run -d "$DB" < "$f" > /dev/null 2>&1 || { echo "Database change failed: $f"; run -d "$DB" < "$f"; exit 1; }
done
# These first, before the next two hand out rights to everything, as Supabase does.
run -d "$DB" < tests/rbac/isbndb.sql
run -d "$DB" < tests/rbac/isbndb-removal.sql
run -d "$DB" < tests/rbac/isbn-checks.sql
run -d "$DB" < tests/rbac/english-publishers.sql
run -d "$DB" < tests/rbac/reader-backup.sql
run -d "$DB" < tests/rbac/checks.sql
run -d "$DB" < tests/rbac/functions.sql
run -d "$DB" < tests/rbac/server-log.sql
run -d "$DB" < tests/rbac/library-removal.sql
run -d "$DB" < tests/rbac/catalog-totals.sql
run -d "$DB" < tests/rbac/security-recheck.sql
run -d "$DB" < tests/rbac/needs-attention.sql
run -d "$DB" < tests/rbac/ebooks.sql
run -d postgres -c "drop database $DB"
