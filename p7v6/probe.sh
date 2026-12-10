#!/usr/bin/env bash
# probe.sh <seconds> [products|checkout]: one customer request every quarter second; prints each failure or slow answer, then a summary.
S=${1:-60}; P=${2:-products}; end=$(( $(date +%s) + S )); n=0; bad=0; slow=0; max=0
while [ "$(date +%s)" -lt "$end" ]; do
  if [ "$P" = checkout ]; then
    r=$(curl -s -o /dev/null -m 10 -w '%{http_code} %{time_total}' --cacert $HOME/pki/ca.crt -H 'Content-Type: application/json' \
        -d '{"items":[{"sku":"mug","qty":1}],"card":"4111111111110001"}' https://shop.lab.example/checkout)
  else
    r=$(curl -s -o /dev/null -m 10 -w '%{http_code} %{time_total}' --cacert $HOME/pki/ca.crt https://shop.lab.example/products)
  fi
  code=${r% *}; ms=$(awk -v t="${r#* }" 'BEGIN { printf "%d", t * 1000 }'); n=$((n + 1)); [ "$ms" -gt "$max" ] && max=$ms
  if [ "$code" != 200 ]; then bad=$((bad + 1)); echo "$(date -u +%T) $P $code ${ms} ms"
  elif [ "$ms" -gt 1000 ]; then slow=$((slow + 1)); echo "$(date -u +%T) $P slow ${ms} ms"; fi
  sleep 0.25
done
echo "$P: $n requests, $bad failed, $slow slower than 1 s, slowest ${max} ms"
