#!/usr/bin/env bash
# Drain one node while a probe asks the web service for its page every second, then count the failures.
#   ./drain-test.sh day2-worker
# Run it once with 1 replica and no budget, then with 3 replicas and pdb.yaml. Uncordon between runs:
#   kubectl uncordon day2-worker
set -uo pipefail
cd "$(dirname "$0")" || exit 1

NODE=${1:?usage: ./drain-test.sh <node>, e.g. day2-worker}
URL=${URL:-http://127.0.0.1:30880/}
CTX=${CTX:-kind-day2}
k() { kubectl --context "$CTX" "$@"; }

k get node "$NODE" >/dev/null || exit 1
if ! k get deploy web >/dev/null 2>&1; then
  echo "Deploying web (1 replica) from web.yaml"
  k apply -f web.yaml && k rollout status deploy/web --timeout=120s || exit 1
fi

replicas=$(k get deploy web -o jsonpath='{.spec.replicas}')
budget=$(k get pdb web -o jsonpath='{.spec.maxUnavailable}' 2>/dev/null || true)
on_node=$(k get pods -l app=web --field-selector "spec.nodeName=$NODE" -o name | wc -l)
echo "web: $replicas replica(s), budget: ${budget:-none}, pods on $NODE: $on_node"
k get pods -l app=web -o wide --no-headers | awk '{print "  " $1, $7}'
if [ "$on_node" -eq 0 ]; then
  echo "No web pod is on $NODE, so draining it proves nothing. Drain the node that has one:"
  echo "  ./drain-test.sh <node from the list above>"
  exit 1
fi

LOG="probe-${replicas}r-${budget:-nobudget}-$(date +%H%M%S).log"
echo "Probe: $URL every second -> $LOG"
(
  while true; do
    code=$(curl -s -o /dev/null -m 1 -w '%{http_code}' "$URL")
    echo "$(date +%T) $code"
    sleep 1
  done
) > "$LOG" &
PROBE=$!
trap 'kill $PROBE 2>/dev/null' EXIT

sleep 5
echo "Draining $NODE at $(date +%T)"
k drain "$NODE" --ignore-daemonsets --delete-emptydir-data --timeout=180s
echo "Drain finished at $(date +%T); probing 20 seconds more"
sleep 20
kill $PROBE 2>/dev/null; wait $PROBE 2>/dev/null

total=$(wc -l < "$LOG")
failed=$(grep -vc ' 200$' "$LOG")
echo
echo "Requests: $total   failed: $failed   (log: $LOG)"
grep -v ' 200$' "$LOG" | sed -n '1p;$p' | sed 's/^/  first and last failure: /'
echo
echo "Next: kubectl uncordon $NODE"
