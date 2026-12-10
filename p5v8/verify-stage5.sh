#!/usr/bin/env bash
# Stage 5 acceptance: from Git to production, checked against the live cluster.
# Needs: kubectl, cosign, cosign.pub. Run from the folder that holds cosign.pub.
set -uo pipefail
PUB=${PUB:-cosign.pub}
COSIGN_FLAGS=${COSIGN_FLAGS:-}          # lab without a transparency log: --insecure-ignore-tlog=true
pass=0; fail=0
check() {  # check "description" command...
  local name=$1; shift
  if out=$("$@" 2>&1); then echo "PASS  $name"; pass=$((pass+1))
  else echo "FAIL  $name"; [ -n "$out" ] && echo "$out" | head -3 | sed 's/^/      /'; fail=$((fail+1)); fi
}
image() { kubectl -n "$1" get deploy hello -o jsonpath='{.spec.template.spec.containers[0].image}'; }
PROD=$(image web); STAGING=$(image staging)

all_synced() { ! kubectl -n argocd get applications -o jsonpath='{range .items[*]}{.metadata.name} {.status.sync.status}/{.status.health.status}{"\n"}{end}' | grep -v "Synced/Healthy"; }
pinned()     { [[ $PROD == *@sha256:* ]] || { echo "$PROD"; return 1; }; }
promoted()   { [ "$PROD" = "$STAGING" ] || { echo "production $PROD"; echo "staging    $STAGING"; return 1; }; }
signed()     { cosign verify --key "$PUB" $COSIGN_FLAGS "$PROD" > /dev/null; }
has_sbom()   { cosign verify-attestation --key "$PUB" $COSIGN_FLAGS --type spdxjson "$PROD" > /dev/null; }
denied()     { local out; out=$(kubectl apply --dry-run=server -f - <<< "$2" 2>&1); grep -q "'$1' .*denied request" <<< "$out" || { echo "$out"; return 1; }; }   # rejected by that policy, not by a typo
privileged_denied() { denied no-privileged-containers "apiVersion: v1
kind: Pod
metadata: { name: verify-privileged, namespace: web }
spec: { containers: [ { name: c, image: \"$PROD\", securityContext: { privileged: true } } ] }"; }
tag_denied() { denied require-image-digest "apiVersion: v1
kind: Pod
metadata: { name: verify-tag, namespace: web }
spec: { containers: [ { name: c, image: \"${PROD%@*}:latest\" } ] }"; }
no_cluster_creds_in_ci() { ! grep -rliE "kubeconfig|KUBE_CONFIG|client-key-data" "${APP_REPO:-hello-app}/.github"; }
team_read_only() { [ "$(kubectl auth can-i patch deployments -n web --as=sam --as-group=web-team)" = no ]; }
drift_undone() {
  local want; want=$(kubectl -n web get deploy hello -o jsonpath='{.spec.replicas}')
  kubectl -n web scale deploy hello --replicas=1 > /dev/null
  for _ in $(seq 1 30); do sleep 1; [ "$(kubectl -n web get deploy hello -o jsonpath='{.spec.replicas}')" = "$want" ] && return 0; done
  echo "replicas still $(kubectl -n web get deploy hello -o jsonpath='{.spec.replicas}') after 30 s, want $want"; return 1
}

check "every Argo CD application is Synced and Healthy"         all_synced
check "production image is pinned by digest"                     pinned
check "production runs the build that was tested in staging"     promoted
check "production image is signed by the pipeline's key"         signed
check "production image has a signed SBOM"                       has_sbom
check "a privileged pod is rejected"                             privileged_denied
check "an image without a digest is rejected"                    tag_denied
check "the CI pipeline holds no cluster credentials"             no_cluster_creds_in_ci
check "the team can read production but not change it"           team_read_only
check "a change made by hand is undone within 30 s"              drift_undone
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
