#!/usr/bin/env bash
# smoke.sh: after every deploy, write a review and read it back through the gateway. Unit tests don't touch the database; this does.
set -euo pipefail
C=(--cacert $HOME/pki/ca.crt --resolve reviews.lab.example:443:192.0.2.2 -s -f)
t="smoke test $(date -u +%H:%M:%S)"
id=$(curl "${C[@]}" -X POST https://reviews.lab.example/reviews -H 'Content-Type: application/json' -d "{\"sku\":\"smoke\",\"stars\":4,\"text\":\"$t\"}" | jq -r .id)
curl "${C[@]}" https://reviews.lab.example/reviews/smoke | jq -e --arg t "$t" '.reviews[0].text == $t' >/dev/null && echo "smoke: wrote review $id and read it back"
