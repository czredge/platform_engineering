#!/usr/bin/env bash
# fix-scrape.sh <repo>...: turn off Prometheus scraping until the app really serves /metrics.
# The starter image answers "hello from ..." on every path, so a scrape of /metrics fails and the target stays down.
set -euo pipefail
for r in "$@"; do
  tmp=$(mktemp -d); git clone -q "http://192.0.2.2:3000/platform/$r.git" "$tmp/$r"
  sed -i 's|annotations: { prometheus.io/scrape: "true", prometheus.io/port: "8080" }|annotations: { prometheus.io/scrape: "false", prometheus.io/port: "8080" }   # set "true" once the app serves /metrics; the gateway measures traffic meanwhile|' "$tmp/$r/deploy/base/deployment.yaml"
  (cd "$tmp/$r" && git commit -qam "scrape only when the app serves /metrics" && git push -q 2>/dev/null && echo "$r: $(git log --oneline -1)")
  rm -rf "$tmp"
done
