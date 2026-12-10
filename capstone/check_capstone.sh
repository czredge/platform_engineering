#!/usr/bin/env bash
# check_capstone.sh: is reviews really "in production"? Each check is one line of the brief, against the live system.
set -uo pipefail
cd "$(dirname "$0")/.."
pass=0; fail=0; R=http://192.0.2.2:3000/platform/reviews/raw/branch/main
check() { local name=$1; shift
  if out=$("$@" 2>&1); then echo "PASS  $name"; pass=$((pass+1))
  else echo "FAIL  $name"; [ -n "$out" ] && echo "$out" | head -3 | sed 's/^/      /'; fail=$((fail+1)); fi; }
prom() { kubectl -n monitoring exec deploy/prometheus-server -- wget -qO- "http://localhost:9090/api/v1/$1"; }
TB=localhost:5000/toolbox@sha256:aa8c3c7f4349b6bbcbf181cb653ca4ba208b28f243eb7b112536d8a8279e7db4

shipped()   { [ "$(kubectl -n argocd get app reviews -o jsonpath='{.status.sync.status}/{.status.health.status}')" = Synced/Healthy ] || { echo "not Synced/Healthy"; return 1; }
              img=$(kubectl -n reviews get deploy reviews -o jsonpath='{.spec.template.spec.containers[0].image}'); [[ $img == localhost:5000/reviews@sha256:* ]] || { echo "image: $img"; return 1; }
              COSIGN_PASSWORD= cosign verify --key ${COSIGN_PUB:-p5v7/cosign.pub} --insecure-ignore-tlog=true "$img" >/dev/null 2>&1 || { echo "not signed by the pipeline's key"; return 1; }; }
isolated()  { [ "$(kubectl auth can-i create deployments -n reviews --as=dev --as-group=team-shop)" = yes ] && [ "$(kubectl auth can-i create deployments -n reviews --as=dev --as-group=team-search)" = no ] || { echo "access is wrong"; return 1; }
              kubectl -n reviews get resourcequota team-quota >/dev/null || return 1
              r=$(kubectl -n suggest run probe-$RANDOM --rm -i --restart=Never --image=$TB -- bash -c "timeout 3 bash -c '</dev/tcp/postgres.shop/5432' && echo open || echo blocked" 2>/dev/null | grep -E 'open|blocked')
              [ "$r" = blocked ] || { echo "another tenant reaches the database: ${r:-no answer}"; return 1; }; }
no_secret() { ! curl -s "$R/deploy/base/deployment.yaml" | grep -qE 'postgresql://[^ ]*:[^ ]*@' || { echo "a connection string with a password is in Git"; return 1; }; }
observed()  { n=$(prom 'query?query=min(up%7Bnamespace%3D%22reviews%22%7D)' | jq -r '.data.result[0].value[1] // 0'); [ "$n" = 1 ] || { echo "scrape targets down"; return 1; }
              prom rules | jq -e '[.data.groups[].rules[] | select(.name == "ReviewsErrorBudgetFastBurn")] | length == 1' >/dev/null || { echo "no SLO alert"; return 1; }
              [ "$(curl -s -o /dev/null -w '%{http_code}' http://192.0.2.2:3000/platform/reviews/src/branch/main/runbook.md)" = 200 ] || { echo "runbook doesn't open"; return 1; }; }
backed_up() { ( . p7v5/dr.env; t=$(restic snapshots --tag reviews --json | jq -r 'map(.time) | max'); age=$(( ($(date +%s) - $(date -d "$t" +%s)) / 60 )); [ "$age" -lt 60 ] || { echo "newest reviews backup is $age min old"; exit 1; } )
              grep -q "restored reviews" p7v8/drills.md || { echo "no restore drill for reviews"; return 1; }; }
smoke()     { (cd capstone && ./smoke.sh >/dev/null); }
paid()      { p8v4/cost.py | grep -qE '^shop +reviews ' || { echo "reviews isn't on the shop team's line"; return 1; }; }
handed()    { curl -s "$R/catalog-info.yaml" | grep -q '^lifecycle: production' && curl -s "$R/catalog-info.yaml" | grep -q '^owner: shop' || { echo "catalog not production/shop"; return 1; }
              [ "$(curl -s -o /dev/null -w '%{http_code}' "$R/handover.md")" = 200 ] || { echo "no handover note"; return 1; }; }

check "shipped: from Git, signed image, Synced and Healthy"       shipped
check "safe to share: access, quota, network"                    isolated
check "no secrets in Git"                                        no_secret
check "observed: scraped, SLO alert, runbook opens"              observed
check "recoverable: backup under an hour old, drill recorded"    backed_up
check "works: write a review and read it back"                   smoke
check "paid for: on the shop team's line"                        paid
check "handed over: catalog says production, handover note"      handed
echo "$pass passed, $fail failed"
