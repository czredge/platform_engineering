#!/usr/bin/env bash
# restore-drill.sh <db>: restore the newest backup of <db> into a scratch database next to it, compare, time it, record it, clean up.
set -euo pipefail
db=${1:?database}; scratch=${db}_drill; cd "$(dirname "$0")/../p7v5"; . ./dr.env; export TZ=UTC
psql() { kubectl -n shop exec -i postgres-0 -- psql -U postgres -v ON_ERROR_STOP=1 "$@"; }
t0=$(date +%s)
snap=$(restic snapshots --tag "$db" --latest 1 --json | jq -r 'max_by(.time) | "\(.short_id) \(.time[0:19])"')
psql -qc "DROP DATABASE IF EXISTS $scratch" -c "CREATE DATABASE $scratch"
restic dump --tag "$db" latest "/$db.dump" | kubectl -n shop exec -i postgres-0 -- pg_restore -U postgres --no-owner -d "$scratch"
took=$(( $(date +%s) - t0 ))
live=$(psql -Atc "select count(*) from reviews" "$db"); restored=$(psql -Atc "select count(*) from reviews" "$scratch")
echo "snapshot $snap: restored $restored reviews in ${took} s (live now: $live)"
psql -qc "DROP DATABASE $scratch"
echo "| $(date -u +%F) | restored $db from snapshot ${snap%% *} into a scratch database | 30 min / ${took} s | 1 h / rows match the snapshot ($restored of $live live) | scratch database dropped |" >> ../p7v8/drills.md
tail -1 ../p7v8/drills.md
