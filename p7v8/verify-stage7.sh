#!/usr/bin/env bash
# Stage 7 acceptance: is the shop reliable, and can we prove it? Runs from the repository root (it changes there itself).
# Needs kubectl, curl, jq, promtool, restic (with p7v5/dr.env). A FAIL that's tracked in reliability-review.md says so.
set -uo pipefail
cd "$(dirname "$0")/.."
pass=0; fail=0
check() { local name=$1; shift
  if out=$("$@" 2>&1); then echo "PASS  $name"; pass=$((pass+1))
  else echo "FAIL  $name"; [ -n "$out" ] && echo "$out" | head -4 | sed 's/^/      /'
       grep -qF "$name" p7v8/reliability-review.md 2>/dev/null && echo "      tracked in reliability-review.md"; fail=$((fail+1)); fi; }
prom() { kubectl -n monitoring exec deploy/prometheus-server -- wget -qO- "http://localhost:9090/api/v1/$1"; }

slo_tested()     { (cd p7v1 && promtool test rules checkout-slo.test.yaml >/dev/null); }
within_budget()  { n=$(prom alerts | jq '[.data.alerts[] | select(.labels.alertname | startswith("CheckoutErrorBudget")) | select(.state == "firing")] | length')
                   [ "$n" = 0 ] || { echo "$n burn-rate alerts firing"; return 1; }; }
capacity_alert() { prom rules | jq -e '[.data.groups[].rules[] | select(.name == "ShopNearCapacity")] | length > 0' >/dev/null || { echo "no ShopNearCapacity rule loaded (capacity.md action 1)"; return 1; }; }
probe_tolerant() { t=$(kubectl -n shop get deploy shop -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.timeoutSeconds}'); [ "${t:-1}" -ge 3 ] || { echo "readiness timeout ${t:-1} s"; return 1; }; }
db_timeout()     { kubectl -n shop get deploy shop -o jsonpath='{.spec.template.spec.containers[0].env[?(@.name=="DATABASE_URL")].value}' | grep -q 'connect_timeout=' || { echo "no connect_timeout"; return 1; }; }
actions_owned()  { local bad; bad=$(grep -h '| \(prevent\|detect\|process\) |' "${POSTMORTEMS:-$HOME/runbooks/postmortems}"/*.md | awk -F'|' '$4 ~ /^ *$/ || $5 !~ /[0-9]{4}-[0-9]{2}-[0-9]{2}/' | head -3)
                   [ -z "$bad" ] || { echo "$bad"; return 1; }; }
backup_fresh()   { ( . p7v5/dr.env; t=$(restic snapshots --tag shop --latest 1 --json | jq -r 'map(.time) | max'); age=$(( $(date +%s) - $(date -d "$t" +%s) ))
                     [ "$age" -lt 3600 ] || { echo "newest backup is $((age / 60)) min old (RPO 60)"; exit 1; } ); }
drill_recent()   { d=$(grep -oE '^\| [0-9]{4}-[0-9]{2}-[0-9]{2}' p7v8/drills.md | tr -d '| ' | sort | tail -1)
                   [ -n "$d" ] && [ $(( ($(date +%s) - $(date -d "$d" +%s)) / 86400 )) -le 90 ] || { echo "last drill: ${d:-never}"; return 1; }; }
runbooks_open()  { local bad=0 name u
                   while read -r name u; do
                     [ "$u" != none ] && [ "$(curl -s -o /dev/null -w '%{http_code}' "$u")" = 200 ] || { echo "$name: runbook missing or broken ($u)"; bad=1; }
                   done < <(prom rules | jq -r '[.data.groups[].rules[] | select(.type == "alerting") | "\(.name) \(.annotations.runbook_url // "none")"] | unique[]'
                            echo "ShopBackupFailed $(grep -o 'runbook[^,}]*http[^"\\]*' p7v7/backup.sh | grep -o 'http.*' || echo none)")
                   return $bad; }
spread_nodes()   { n=$(kubectl -n shop get pods -l 'app in (shop,payments)' -o jsonpath='{.items[*].spec.nodeName}' | tr ' ' '\n' | sort -u | wc -l)
                   [ "$n" -ge 2 ] || { echo "all shop and payments pods on $n node"; return 1; }; }

check "SLO alert rules pass their unit tests"              slo_tested
check "checkout is within its error budget"                within_budget
check "an alert fires before the tested capacity limit"    capacity_alert
check "readiness probes survive a busy node"               probe_tolerant
check "database connections time out instead of hanging"   db_timeout
check "every postmortem action has an owner and a date"    actions_owned
check "the newest backup is younger than the RPO"          backup_fresh
check "a restore drill in the last 90 days"                drill_recent
check "every alert links to a runbook that opens"          runbooks_open
check "shop pods are spread over two or more nodes"        spread_nodes
echo "$pass passed, $fail failed"
