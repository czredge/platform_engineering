# Worksheet: right-size and autoscale hello

1. **Requests and limits.** Apply the Deployment. Paste the QoS class of each pod and `kubectl top pods -l app=hello`.
2. **OOMKilled.** Apply `memory-hog.yaml`. Paste the pod status, the termination reason and exit code. Which other pods were affected?
3. **Autoscaler.** Apply `hello-hpa.yaml`. Paste `kubectl get hpa` at rest. What is the percentage measured against?
4. **Load.** Run the k6 test and record `kubectl get hpa` every 30 seconds. Paste the readings and k6's summary (checks, p95).
5. **The ceiling.** Which limit stopped the scaling: `maxReplicas`, node CPU, or something else? How long did scale-down take after the test?

**Reflect:** for one app at work, what would you set as its requests, and how would you measure them?
