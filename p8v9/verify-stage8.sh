#!/usr/bin/env bash
# Stage 8 acceptance: two teams on the platform, each self-served, isolated, observed and paid for.
set -uo pipefail
A=${A:-suggest:search}; B=${B:-refunds:payments}      # service:team
pass=0; fail=0
check() { local name=$1; shift
  if out=$("$@" 2>&1); then echo "PASS  $name"; pass=$((pass+1))
  else echo "FAIL  $name"; [ -n "$out" ] && echo "$out" | head -3 | sed 's/^/      /'; fail=$((fail+1)); fi; }
TB=localhost:5000/toolbox@sha256:aa8c3c7f4349b6bbcbf181cb653ca4ba208b28f243eb7b112536d8a8279e7db4

live()      { for st in $A $B; do s=${st%%:*}; h=$(kubectl -n argocd get app "$s" -o jsonpath='{.status.sync.status}/{.status.health.status}' 2>/dev/null)
                [ "$h" = "Synced/Healthy" ] || { echo "$s: ${h:-no Argo CD app}"; return 1; }; done; }
https_ok()  { for st in $A $B; do s=${st%%:*}; c=$(curl -s -o /dev/null -w '%{http_code}' --cacert $HOME/pki/ca.crt --resolve "$s.lab.example:443:192.0.2.2" "https://$s.lab.example/")
                [ "$c" = 200 ] || { echo "$s: HTTP $c"; return 1; }; done; }
own_ns()    { for st in $A $B; do s=${st%%:*}; t=${st##*:}
                [ "$(kubectl auth can-i create deployments -n "$s" --as=dev --as-group="team-$t")" = yes ] || { echo "team-$t can't deploy to $s"; return 1; }; done; }
not_other() { sa=${A%%:*}; ta=${A##*:}; sb=${B%%:*}; tb=${B##*:}
              [ "$(kubectl auth can-i create deployments -n "$sb" --as=dev --as-group="team-$ta")" = no ] && [ "$(kubectl auth can-i create deployments -n "$sa" --as=dev --as-group="team-$tb")" = no ] || { echo "a team can deploy to the other's namespace"; return 1; }; }
quotas()    { for st in $A $B; do s=${st%%:*}; kubectl -n "$s" get resourcequota team-quota >/dev/null || { echo "$s: no quota"; return 1; }; done; }
isolated()  { sa=${A%%:*}; sb=${B%%:*}
              r=$(kubectl -n "$sa" run probe-$RANDOM --rm -i --restart=Never --image=$TB -- bash -c "timeout 3 bash -c '</dev/tcp/$sb.$sb/80' && echo open || echo blocked" 2>/dev/null | grep -E 'open|blocked')
              [ "$r" = blocked ] || { echo "$sa -> $sb: ${r:-no answer}"; return 1; }; }
owners()    { bad=$(kubectl get ns -o json | jq -r '.items[] | select(.status.phase == "Active") | select(.metadata.labels.team == null) | .metadata.name' | grep -vE '^kube-(public|node-lease)$')
              [ -z "$bad" ] || { echo "no owner label: $(echo $bad)"; return 1; }; }
catalog()   { for st in $A $B; do s=${st%%:*}; t=${st##*:}
                o=$(curl -s "http://192.0.2.2:3000/platform/$s/raw/branch/main/catalog-info.yaml" | sed -n 's/^owner: //p')
                [ "$o" = "$t" ] && [ "$(kubectl get ns "$s" -o jsonpath='{.metadata.labels.team}')" = "$t" ] || { echo "$s: catalog owner '$o', namespace team '$(kubectl get ns "$s" -o jsonpath='{.metadata.labels.team}')'"; return 1; }; done; }
scraped()   { down=$(kubectl -n monitoring exec deploy/prometheus-server -- wget -qO- 'http://localhost:9090/api/v1/targets?state=active' | jq -r '[.data.activeTargets[] | select(.health == "down") | .labels.namespace] | unique | join(" ")')
              [ -z "$down" ] || { echo "broken scrape targets in: $down"; return 1; }
              for st in $A $B; do s=${st%%:*}; n=$(kubectl -n monitoring exec deploy/prometheus-server -- wget -qO- "http://localhost:9090/api/v1/query?query=count(traefik_service_requests_total%7Bservice%3D~%22.*-$s-$s-.*%22%7D)" | jq -r '.data.result[0].value[1] // 0')
                [ "${n%.*}" -ge 1 ] || { echo "$s: the gateway has no traffic metrics yet"; return 1; }; done; }

check "both services live in Argo CD (Synced, Healthy)"       live
check "both answer over HTTPS"                               https_ok
check "each team can deploy to its own namespace"            own_ns
check "neither team can deploy to the other's"               not_other
check "both namespaces have a quota"                         quotas
check "one tenant can't reach the other's service"           isolated
check "every namespace has an owner (for cost)"              owners
check "catalog owner matches the namespace's team"           catalog
check "no broken scrape targets; the gateway measures both" scraped
echo "$pass passed, $fail failed"
