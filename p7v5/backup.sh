#!/bin/sh
# Back up the shop's data to the lab's S3 with restic: both databases, streamed straight into the repository.
# The shop's configuration is in Git (p6v1/k8s/shop.yaml), so it isn't copied here. Credentials: dr.env (not in Git).
set -eu
export TZ=UTC   # restic shows local time; the database and the timeline are in UTC
. ./dr.env
start=$(date +%s)
for db in postgres analytics; do
  kubectl -n shop exec postgres-0 -- pg_dump -U postgres -Fc "$db" | restic backup --quiet --stdin --stdin-filename "$db.dump" --tag shop --tag "$db"
done
restic snapshots --tag shop --compact
echo "backup took $(( $(date +%s) - start )) s"
