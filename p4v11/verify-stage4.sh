#!/bin/bash
# verify-stage4.sh: acceptance checks for the Kubernetes project. Edit the settings to match your build.
NS=${NS:-default}; APP=${APP:-hello}; DB=${DB:-postgres}; HOST=${HOST:-hello.lab.example}
NODE=${NODE:-$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[0].address}')}; CA=${CA:-$HOME/pki/ca.crt}
K="kubectl -n $NS"; pass=0; fail=0
check() { local d=$1; shift; if out=$("$@" 2>&1); then echo "PASS  $d"; pass=$((pass+1)); else echo "FAIL  $d"; echo "      ${out:0:150}"; fail=$((fail+1)); fi; }
url() { curl -s --resolve $HOST:443:$NODE --cacert $CA "$@" https://$HOST/; }
export -f url; export HOST NODE CA
check "$APP has at least 2 ready replicas" bash -c "[ \$($K get deploy $APP -o jsonpath='{.status.readyReplicas}') -ge 2 ]"
check "$APP has readiness and liveness probes" bash -c "$K get deploy $APP -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.httpGet.path} {.spec.template.spec.containers[0].livenessProbe.httpGet.path}' | grep -q '/'"
check "every container in $NS has a memory limit" bash -c "! $K get pods -o jsonpath='{range .items[*].spec.containers[*]}{.name}={.resources.limits.memory}{\"\\n\"}{end}' | grep -E '=$'"
check "an autoscaler targets $APP (min >= 2)" bash -c "[ \$($K get hpa $APP -o jsonpath='{.spec.minReplicas}') -ge 2 ]"
check "HTTPS answers with a trusted certificate" url -f -o /dev/null
check "HTTP redirects to HTTPS" bash -c "curl -sI --resolve $HOST:80:$NODE http://$HOST/ | head -1 | grep -q 301"
check "$DB is ready" $K wait --for=condition=Ready pod/$DB-0 --timeout=10s
check "$DB data survives a pod restart" bash -c "$K exec $DB-0 -- psql -U postgres -qc 'CREATE TABLE IF NOT EXISTS acceptance (t text); INSERT INTO acceptance VALUES (now());' >/dev/null && $K delete pod $DB-0 --wait=true >/dev/null && $K wait --for=condition=Ready pod/$DB-0 --timeout=90s >/dev/null && sleep 5 && $K exec $DB-0 -- psql -U postgres -tAc 'SELECT count(*) FROM acceptance' | grep -qv '^0$'"
check "zero failed requests during a rolling restart" bash -c "bad=0; $K rollout restart deploy/$APP >/dev/null; for i in \$(seq 40); do url -f -o /dev/null --max-time 2 || bad=\$((bad+1)); sleep 0.5; done; $K rollout status deploy/$APP --timeout=60s >/dev/null; [ \$bad -eq 0 ] || { echo \"\$bad of 40 failed\"; exit 1; }"
check "a deleted $APP pod is replaced within 30 s" bash -c "want=\$($K get deploy $APP -o jsonpath='{.spec.replicas}'); $K delete pod \$($K get pods -l app=$APP -o name | head -1 | cut -d/ -f2) >/dev/null; for i in \$(seq 30); do [ \"\$($K get deploy $APP -o jsonpath='{.status.readyReplicas}')\" = \"\$want\" ] && exit 0; sleep 1; done; exit 1"
echo "----"; echo "$pass passed, $fail failed"; [ $fail -eq 0 ]
