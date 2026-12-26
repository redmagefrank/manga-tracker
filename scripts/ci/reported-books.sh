#!/usr/bin/env bash
# Checks that no fix for a book a reader reported has gone backwards. Builds an empty copy of
# the database, runs every database change, loads the reported books as they were when
# reported (tests/reported-books/seed.sql), runs every data change again (in order, so a later
# change that undoes an earlier fix is caught), then checks each fix
# (tests/reported-books/checks.sql). Runs before every ship; needs only a local Postgres.
#
#   PSQL="psql -h 127.0.0.1 -U postgres" scripts/ci/reported-books.sh
set -euo pipefail
cd "$(dirname "$0")/../.."
PSQL=${PSQL:-psql}
DB=reported_books_check

run() { $PSQL -X -q -v ON_ERROR_STOP=1 "$@"; }

run -d postgres -c "drop database if exists $DB" -c "create database $DB"
run -d "$DB" < scripts/ci/supabase-stub.sql
SCHEMA='create (table|type|policy|index|unique index|extension|schema|trigger)|alter table|create or replace function'
migrate() {
  for f in supabase/migrations/*.sql; do
    if [ "${1:-}" = data ] && grep -qiE "$SCHEMA" "$f"; then continue; fi
    run -d "$DB" < "$f" > /dev/null 2>&1 || { echo "Database change failed: $f"; run -d "$DB" < "$f"; exit 1; }
  done
}
migrate
# Some were reported while saved under an ebook's ISBN, which the database now turns away: the
# gate is off while they are put back as they were.
run -d "$DB" -c "alter table public.volumes disable trigger volumes_keep_ebooks_out"
run -d "$DB" < tests/reported-books/seed.sql
run -d "$DB" -c "alter table public.volumes enable trigger volumes_keep_ebooks_out"
migrate data
run -d "$DB" -o /dev/null < tests/reported-books/checks.sql
run -d postgres -c "drop database $DB"
