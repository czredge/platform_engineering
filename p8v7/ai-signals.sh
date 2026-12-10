#!/usr/bin/env bash
# ai-signals.sh: the model server's signals over the last 2 minutes, from Prometheus.
q() { kubectl -n monitoring exec deploy/prometheus-server -- wget -qO- "http://localhost:9090/api/v1/query?query=$(jq -rn --arg q "$1" '$q|@uri')" \
      | jq -r '.data.result[0].value[1] // "0"' | xargs printf "%.2f"; }
M='namespace="models"'
printf '%-34s %s\n' "answers per second"            "$(q "sum(rate(model_requests_total{$M,status=\"200\"}[2m]))")"
printf '%-34s %s\n' "errors per second"              "$(q "sum(rate(model_requests_total{$M,status!=\"200\"}[2m]))")"
printf '%-34s %s s\n' "p95 time to answer"           "$(q "histogram_quantile(0.95, sum by (le) (rate(model_request_duration_seconds_bucket{$M}[2m])))")"
printf '%-34s %s s\n' "p95 time waiting for a slot"  "$(q "histogram_quantile(0.95, sum by (le) (rate(model_queue_seconds_bucket{$M}[2m])))")"
# busy slots from counters (time generating per second), not from a gauge that a scrape every 30 s can miss
printf '%-34s %s of %s\n' "slots busy (average)"     "$(q "sum(rate(model_request_duration_seconds_sum{$M}[2m])) - sum(rate(model_queue_seconds_sum{$M}[2m]))")" "$(q "sum(model_slots{$M})")"
printf '%-34s %s\n' "tokens generated per second"    "$(q "sum(rate(model_completion_tokens_total{$M}[2m]))")"
printf '%-34s %s\n' "prompt tokens per request"      "$(q "sum(rate(model_prompt_tokens_total{$M}[2m])) / sum(rate(model_requests_total{$M,status=\"200\"}[2m]))")"
