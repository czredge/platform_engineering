#!/usr/bin/env bash
# db-setup.sh <service>: a database and a role of its own on the shop's Postgres, and the connection string as a Secret
# in the service's namespace. The password is generated here and never printed or committed.
set -euo pipefail
s=${1:?service}
pw=$(head -c 24 /dev/urandom | base64 | tr -d '/+=')
kubectl -n shop exec -i postgres-0 -- psql -U postgres -v ON_ERROR_STOP=1 -q <<SQL
CREATE ROLE $s LOGIN PASSWORD '$pw';
CREATE DATABASE $s OWNER $s;
REVOKE CONNECT ON DATABASE $s FROM PUBLIC;
SQL
kubectl -n "$s" create secret generic "$s-db" --from-literal=DATABASE_URL="postgresql://$s:$pw@postgres.shop:5432/$s?connect_timeout=2"
kubectl -n "$s" get secret "$s-db" -o jsonpath='{.data}' | jq -r 'keys[]'
