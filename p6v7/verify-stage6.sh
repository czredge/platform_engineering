#!/usr/bin/env bash
# Stage 6 acceptance: is the shop observable, and do the alerts behave?
# Runs from the repository root (it changes there itself). Needs kubectl, curl, jq, logcli, promtool, python3 (+pyyaml).
set -uo pipefail
cd "$(dirname "$0")/.."
pass=0; fail=0
check() { local name=$1; shift
  if out=$("$@" 2>&1); then echo "PASS  $name"; pass=$((pass+1))
  else echo "FAIL  $name"; [ -n "$out" ] && echo "$out" | head -4 | sed 's/^/      /'; fail=$((fail+1)); fi; }
prom() { kubectl -n monitoring exec deploy/prometheus-server -- wget -qO- "http://localhost:9090/api/v1/query?query=$(jq -rn --arg q "$1" '$q|@uri')"; }
kubectl -n monitoring port-forward svc/loki 3100 >/dev/null 2>&1 & PF1=$!
kubectl -n monitoring port-forward svc/tempo 3200 >/dev/null 2>&1 & PF2=$!
trap 'kill $PF1 $PF2 2>/dev/null' EXIT; sleep 2
RID="verify-$(date +%s)"
curl -s -o /dev/null --cacert $HOME/pki/ca.crt -H "X-Request-Id: $RID" https://shop.lab.example/products

targets_up() {   # every shop and payments pod is scraped and up
  local want got
  want=$(kubectl -n shop get pods -l 'app in (shop,payments)' --field-selector=status.phase=Running --no-headers | wc -l)
  got=$(prom 'count(up{namespace="shop",app=~"shop|payments"} == 1)' | jq -r '.data.result[0].value[1] // 0')
  [ "$got" = "$want" ] || { echo "$got of $want pods up"; return 1; }; }
logs_arrive() {  # one request shows up in Loki, from the ingress and from the shop, within 60 s
  for _ in $(seq 1 30); do
    n=$(LOKI_ADDR=http://localhost:3100 logcli query -q --since=5m -o raw "{k8s_namespace_name=~\"shop|kube-system\"} |= \"$RID\"" 2>/dev/null | wc -l)
    [ "$n" -ge 2 ] && return 0; sleep 2; done
  echo "found $n lines for $RID"; return 1; }
traces_arrive() { # Tempo has shop checkout traces from the last 5 minutes
  n=$(curl -s -G localhost:3200/api/search --data-urlencode 'q={ resource.service.name="shop" && name="POST /checkout" }' \
        --data-urlencode "start=$(date -d '-5 min' +%s)" --data-urlencode "end=$(date +%s)" | jq '.traces | length')
  [ "${n:-0}" -gt 0 ] || { echo "no checkout traces in 5 minutes"; return 1; }; }
panels_have_data() { # every query on the on-call dashboard returns data
  local bad=0
  while IFS= read -r q; do
    r=$(prom "$q" | jq '.data.result | length'); [ "$r" -gt 0 ] || { echo "no data: ${q:0:90}"; bad=1; }
  done < <(python3 -c 'import yaml,json,sys; d=yaml.safe_load(open("p6v7/shop-health.yaml"))
for p in d["spec"]["panels"].values():
  for q in p["spec"].get("queries",[]): print(q["spec"]["plugin"]["spec"]["query"])')
  return $bad; }
rules_tested() { (cd p6v7 && promtool test rules shop-rules.test.yaml >/dev/null); }
runbooks_open() { # every paging alert links to a runbook that opens
  local bad=0
  for u in $(python3 -c 'import yaml; d=yaml.safe_load(open("p6v7/shop-rules.yaml"))
for g in d["groups"]:
  for r in g["rules"]:
    if r["labels"].get("severity")=="page": print(r["annotations"].get("runbook_url",""))'); do
    [ -n "$u" ] && [ "$(curl -s -o /dev/null -w '%{http_code}' "$u")" = 200 ] || { echo "runbook missing or broken: ${u:-none}"; bad=1; }
  done; return $bad; }
quiet_when_healthy() { # nothing is paging right now
  n=$(kubectl -n monitoring exec prometheus-alertmanager-0 -- amtool alert query severity=page --alertmanager.url=http://localhost:9093 -o simple | tail -n +2 | wc -l)
  [ "$n" = 0 ] || { echo "$n paging alerts active"; return 1; }; }
pages_routed() { # a page goes to on call, anything else to tickets
  [ "$(kubectl -n monitoring exec prometheus-alertmanager-0 -- amtool config routes test --config.file=/etc/alertmanager/alertmanager.yml severity=page)" = on-call ] &&
  [ "$(kubectl -n monitoring exec prometheus-alertmanager-0 -- amtool config routes test --config.file=/etc/alertmanager/alertmanager.yml severity=info)" = tickets ]; }

check "every shop and payments pod is scraped and up"      targets_up
check "a request's logs reach Loki from ingress and shop"  logs_arrive
check "checkout traces reach Tempo"                        traces_arrive
check "every on-call dashboard panel has data"             panels_have_data
check "alert rules pass their unit tests"                  rules_tested
check "every paging alert links to a runbook that opens"   runbooks_open
check "nothing pages while the shop is healthy"            quiet_when_healthy
check "pages go to on call, the rest to tickets"           pages_routed
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
