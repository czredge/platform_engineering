#!/usr/bin/env bash
# probe.sh <seconds> [read|write]: one customer request every quarter second; prints each failure or slow answer, then a summary.
S=${1:-60}; P=${2:-read}; end=$(( $(date +%s) + S )); n=0; bad=0; slow=0; max=0
while [ "$(date +%s)" -lt "$end" ]; do
  if [ "$P" = write ]; then
    r=$(curl -s -o /dev/null -m 10 -w '%{http_code} %{time_total}' --cacert $HOME/pki/ca.crt --resolve reviews.lab.example:443:192.0.2.2 -H 'Content-Type: application/json' \
        -d '{"sku":"mug","stars":4,"text":"game day"}' https://reviews.lab.example/reviews)
  else
    r=$(curl -s -o /dev/null -m 10 -w '%{http_code} %{time_total}' --cacert $HOME/pki/ca.crt --resolve reviews.lab.example:443:192.0.2.2 https://reviews.lab.example/reviews/mug)
  fi
  code=${r% *}; ms=$(awk -v t="${r#* }" 'BEGIN { printf "%d", t * 1000 }'); n=$((n + 1)); [ "$ms" -gt "$max" ] && max=$ms
  if [ "${code:0:1}" != 2 ]; then bad=$((bad + 1)); echo "$(date -u +%T) $P $code ${ms} ms"
  elif [ "$ms" -gt 1000 ]; then slow=$((slow + 1)); echo "$(date -u +%T) $P slow ${ms} ms"; fi
  sleep 0.25
done
echo "$P: $n requests, $bad failed, $slow slower than 1 s, slowest ${max} ms"
