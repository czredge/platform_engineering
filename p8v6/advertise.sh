#!/usr/bin/env bash
# advertise.sh <count>: STAND-IN for a GPU device plugin. Tells Kubernetes this node has <count> example.com/gpu.
# A real device plugin (NVIDIA's, for nvidia.com/gpu) finds the cards and does this for you; 0 removes it.
set -euo pipefail
n=${1:-2}; node=$(kubectl get nodes -o jsonpath='{.items[0].metadata.name}')
if [ "$n" = 0 ]; then
  kubectl patch node "$node" --subresource=status --type=json -p '[{"op":"remove","path":"/status/capacity/example.com~1gpu"}]'
else
  kubectl patch node "$node" --subresource=status --type=merge -p "{\"status\":{\"capacity\":{\"example.com/gpu\":\"$n\"}}}"
fi
for i in $(seq 1 20); do [ "$(kubectl get node "$node" -o jsonpath='{.status.allocatable.example\.com/gpu}')" = "${n#0}" ] && break; sleep 2; done   # the kubelet updates allocatable a few seconds later
kubectl get node "$node" -o jsonpath='{.metadata.name}: allocatable example.com/gpu = {.status.allocatable.example\.com/gpu}{"\n"}'
