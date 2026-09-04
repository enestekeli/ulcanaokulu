#!/usr/bin/env bash
# CANLI_DB_SEMA.sql dosyasini yerel bir Postgres 17 kabinde kurup test eder.
# Supabase gerekmez; auth semasi ve anon/authenticated rolleri taklit edilir.
#
#   bash tests/db/run.sh
#
# Docker Desktop calisiyor olmali.
set -euo pipefail
export MSYS_NO_PATHCONV=1

# Windows/Git Bash: docker cp host tarafinda Windows yolu ister (pwd -W).
ROOT="$(cd "$(dirname "$0")/../.." && { pwd -W 2>/dev/null || pwd; })"
NAME=ulc-pg-test

docker rm -f "$NAME" >/dev/null 2>&1 || true
docker run -d --name "$NAME" -e POSTGRES_PASSWORD=test -e POSTGRES_DB=app postgres:17 >/dev/null
trap 'docker rm -f "$NAME" >/dev/null 2>&1 || true' EXIT

for _ in $(seq 1 30); do
  docker exec "$NAME" pg_isready -U postgres -d app >/dev/null 2>&1 && break
  sleep 2
done

run() { docker exec "$NAME" psql -U postgres -d app -v ON_ERROR_STOP=1 -q -f "/tmp/$1"; }

for f in tests/db/00-supabase-stub.sql CANLI_DB_SEMA.sql tests/db/02-mantik.sql tests/db/03-guvenlik.sql; do
  docker cp "$ROOT/$f" "$NAME:/tmp/$(basename "$f")" >/dev/null
done

echo "--- sema kuruluyor ---"
run 00-supabase-stub.sql
run CANLI_DB_SEMA.sql 2>&1 | grep -v NOTICE || true
echo "--- mantik testleri ---"
run 02-mantik.sql 2>&1 | sed 's/^psql.*NOTICE:  //'
echo "--- guvenlik testleri ---"
run 03-guvenlik.sql 2>&1 | sed 's/^psql.*NOTICE:  //'
echo "--- uctan uca gidis-donus (mapper <-> gercek DB) ---"
node "$ROOT/tests/db/04-roundtrip.js" "$NAME"
echo "--- sema iki kez calistirilabiliyor mu ---"
run CANLI_DB_SEMA.sql 2>&1 | grep -v NOTICE || true
echo "OK"
