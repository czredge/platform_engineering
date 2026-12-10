#!/bin/bash
# Runs in the cluster every hour: dump each database straight into restic, keep 24 hourly and 7 daily, and fail loudly.
set -euo pipefail   # a failed pg_dump must fail the backup, not store a half-empty dump
alert() {   # tell Alertmanager, so a failed backup opens a ticket instead of failing quietly (perl: the image has no curl)
  perl -MHTTP::Tiny -e 'HTTP::Tiny->new(timeout => 10)->post("http://prometheus-alertmanager.monitoring:9093/api/v2/alerts",
    { headers => { "Content-Type" => "application/json" }, content => qq([{"labels":{"alertname":"ShopBackupFailed","severity":"ticket","namespace":"shop"},"annotations":{"summary":"Shop backup failed: $ARGV[0]"}}]) })' "$1" || true
}
trap 'alert "exit code $?"' EXIT
for db in postgres analytics; do
  pg_dump -h postgres -U postgres -Fc "$db" | restic backup --quiet --stdin --stdin-filename "$db.dump" --tag shop --tag "$db" --host shop-backup-job
done
restic forget --quiet --tag shop --group-by tags --keep-hourly 24 --keep-daily 7 --prune
restic snapshots --tag shop --latest 1 --compact
trap - EXIT
echo "backup ok"
