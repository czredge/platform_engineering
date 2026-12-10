#!/bin/bash
# Checks the data module project end to end: schedule, last run, lake, quality, report, alerts.
cd "$(dirname "$0")" || exit 1; . ../dv4/env.sh
duck() { "${PYTHON:-../dv4/venv/bin/python}" ../dv4/duck.py "$@"; }
pass=0; fail=0
ok()  { echo "PASS  $1"; pass=$((pass+1)); }
bad() { echo "FAIL  $1"; fail=$((fail+1)); }
psql_a() { kubectl -n shop exec postgres-0 -- psql -U postgres -d analytics -tAc "$1"; }
psql_s() { kubectl -n shop exec postgres-0 -- psql -U postgres -tAc "$1"; }

# 1. schedule
cj=$(kubectl -n data get cronjob orders-pipeline -o jsonpath='{.spec.suspend} {.spec.concurrencyPolicy} {.spec.jobTemplate.spec.template.spec.containers[0].image}')
read suspend policy image <<< "$cj"
[ "$suspend" = "false" ] && ok "CronJob is scheduled" || bad "CronJob is suspended"
[ "$policy" = "Forbid" ] && ok "runs never overlap (concurrencyPolicy Forbid)" || bad "concurrencyPolicy is $policy"
[[ "$image" == *@sha256:* ]] && ok "image pinned by digest" || bad "image not pinned: $image"

# 2. last run
last=$(psql_a "SELECT status || ' ' || round(extract(epoch FROM now() - finished) / 60) FROM pipeline_runs WHERE finished IS NOT NULL ORDER BY id DESC LIMIT 1")
read st age <<< "$last"
[ "$st" = "ok" ] && [ "${age:-999}" -le 30 ] && ok "last run ok, $age minutes ago" || bad "last run: ${st:-none}, ${age:-?} minutes ago"

# 3. lake: every source day is landed and checked
src_days=$(psql_s "SELECT count(DISTINCT (created AT TIME ZONE 'UTC')::date) FROM orders")
raw_days=$(duck "SELECT count(*) FROM glob('s3://lake/raw/orders/*/orders.parquet')" | grep -Eo '│ +[0-9]+ │' | tr -dc 0-9)
clean_days=$(duck "SELECT count(*) FROM glob('s3://lake/clean/orders/*/orders.parquet')" | grep -Eo '│ +[0-9]+ │' | tr -dc 0-9)
[ "$raw_days" = "$src_days" ] && ok "lake has all $src_days days (raw)" || bad "raw has $raw_days of $src_days days"
[ "$clean_days" = "$src_days" ] && ok "every day passed the contract ($clean_days clean)" || bad "clean has $clean_days of $src_days days"

# 4. the report table matches the source for yesterday
y=$(date -u -d yesterday +%F)
a=$(psql_a "SELECT orders || ' ' || revenue FROM daily_sales WHERE day = '$y'")
s=$(psql_s "SELECT count(*) || ' ' || sum(total) FROM orders WHERE status = 'paid' AND (created AT TIME ZONE 'UTC')::date = '$y'")
[ -n "$a" ] && [ "$a" = "$s" ] && ok "daily_sales matches the source for $y ($a)" || bad "daily_sales for $y: '$a', source: '$s'"

# 5. the served report
r=$(duck "SELECT max(day)::VARCHAR || ' ' || bool_and(complete OR day = current_date)::VARCHAR FROM 's3://lake/reports/daily_sales.csv'" 2>/dev/null | grep -Eo '20[0-9-]{8} (true|false)')
[ "${r%% *}" = "$(date -u +%F)" ] && [ "${r##* }" = "true" ] && ok "report is current ($r: today marked incomplete)" || bad "report: '$r'"

# 6. alerts
rules=$(kubectl -n monitoring exec deploy/prometheus-server -- wget -qO- localhost:9090/api/v1/rules | python3 -c "import sys,json; print(' '.join(r['name']+'='+r['state'] for g in json.load(sys.stdin)['data']['groups'] if g['name']=='data-pipelines' for r in g['rules']))")
[ $(wc -w <<< "$rules") -eq 3 ] && ok "3 data alerts loaded" || bad "data alerts: $rules"
grep -q firing <<< "$rules" && bad "alert firing: $rules" || ok "no data alerts firing"

echo "$pass passed, $fail failed"; [ $fail -eq 0 ]
