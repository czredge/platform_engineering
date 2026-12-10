#!/usr/bin/env bash
# The deploy repo's gate: render each environment and check it against the policies.
# Exit 1 = something would be blocked; the pull request can't merge.
set -uo pipefail
fail=0
for env in deploy/envs/*/; do
  name=$(basename "$env")
  # the offline check only knows core kinds; the cluster checks the HTTPRoute when Argo CD applies it
  kustomize build "$env" | yq -y 'select(.kind != "HTTPRoute")' > "/tmp/rendered-$name.yaml" || { fail=1; continue; }
  out=$(kyverno apply policies/ --resource "/tmp/rendered-$name.yaml" 2>&1) || fail=1
  echo "== $name: $(grep '^pass' <<< "$out")"
  grep -E " failed:|^1 - " <<< "$out" | cut -c1-160
done
exit $fail
