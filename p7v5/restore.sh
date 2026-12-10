#!/bin/sh
# Restore the shop: configuration from Git, then each database from the latest restic snapshot. Prints how long it took.
set -eu
export TZ=UTC   # restic shows local time; the database and the timeline are in UTC
. ./dr.env
start=$(date +%s)
kubectl apply -f "${SHOP_MANIFEST:-../p6v1/k8s/shop.yaml}" >/dev/null
kubectl -n shop rollout status sts/postgres --timeout=300s >/dev/null
until kubectl -n shop exec postgres-0 -- pg_isready -U postgres >/dev/null 2>&1; do sleep 2; done
for db in postgres analytics; do
  [ "$db" = postgres ] || kubectl -n shop exec postgres-0 -- createdb -U postgres "$db" 2>/dev/null || true
  restic dump --tag "$db" latest "/$db.dump" | kubectl -n shop exec -i postgres-0 -- pg_restore -U postgres -d "$db" --clean --if-exists --no-owner || echo "pg_restore reported errors for $db"
  echo "restored $db: $(( $(date +%s) - start )) s"
done
kubectl -n shop rollout status deploy/shop --timeout=180s >/dev/null && kubectl -n shop rollout status deploy/payments --timeout=180s >/dev/null
echo "restore took $(( $(date +%s) - start )) s"
