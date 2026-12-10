#!/usr/bin/env bash
# parallel.sh <n>: send n chat requests at the same moment and print how long each one took.
n=${1:-6}
body='{"model":"lab-mimic","messages":[{"role":"system","content":"Classify the ticket. category must be one of: access, network, hardware, software, account, other."},{"role":"user","content":"My laptop screen keeps flickering and I cannot work"}]}'
for i in $(seq 1 "$n"); do
  curl -s -o /dev/null --cacert $HOME/pki/ca.crt --resolve models.lab.example:443:192.0.2.2 -w "request $i: %{http_code} in %{time_total} s\n" \
    -H 'Content-Type: application/json' -d "$body" https://models.lab.example/v1/chat/completions &
done; wait
