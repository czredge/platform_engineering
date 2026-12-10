#!/usr/bin/env bash
# steps.sh <minutes>: per-minute request rate, p95 and error share for the shop, from Prometheus.
M=${1:-10}
q() { kubectl -n monitoring exec deploy/prometheus-server -- wget -qO- "http://localhost:9090/api/v1/query_range?query=$(jq -rn --arg q "$1" '$q|@uri')&start=$(date -d "-$M min" +%s)&end=$(date +%s)&step=60"; }
paste <(q 'sum(rate(http_requests_total{namespace="shop",service="shop"}[1m]))' | jq -r '.data.result[0].values[] | "\(.[0] | strftime("%H:%M"))  \(.[1] | tonumber | . * 10 | round / 10) req/s"') \
      <(q 'histogram_quantile(0.95, sum by (le) (rate(http_request_duration_seconds_bucket{namespace="shop",service="shop"}[1m])))' | jq -r '.data.result[0].values[] | "p95 \(.[1] | tonumber | . * 1000 | round) ms"') \
      <(q '(sum(rate(http_requests_total{namespace="shop",service="shop",status=~"5.."}[1m])) or vector(0)) / sum(rate(http_requests_total{namespace="shop",service="shop"}[1m]))' | jq -r '.data.result[0].values[] | "errors \(.[1] | tonumber | . * 1000 | round / 10)%"') \
      <(q 'sum(rate(container_cpu_usage_seconds_total{namespace="shop",pod=~"shop-.*",container!=""}[1m]))' | jq -r '.data.result[0].values[] | "shop CPU \(.[1] | tonumber | . * 100 | round / 100)"') \
      <(q 'sum(rate(container_cpu_usage_seconds_total{namespace="shop",pod="postgres-0",container!=""}[1m]))' | jq -r '.data.result[0].values[] | "db CPU \(.[1] | tonumber | . * 100 | round / 100)"')
