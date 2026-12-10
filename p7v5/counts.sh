#!/bin/sh
# Row counts and the newest order: the evidence a restore is complete. Run before the backup and after the restore.
kubectl -n shop exec postgres-0 -- psql -U postgres -Atc "select 'orders ' || count(*) || ', newest ' || to_char(max(created), 'HH24:MI:SS') from orders" 2>&1
kubectl -n shop exec postgres-0 -- psql -U postgres -d analytics -Atc "select 'raw_orders ' || count(*) from raw_orders" 2>&1
