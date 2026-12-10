# Worksheet: run a canary, then decide

1. **Blue-green.** Apply `hello-live.yaml`, curl it, switch its selector to `track: canary`, curl, switch back. How long did each switch take?
2. **Canary.** Apply the stable and canary Deployments and `canary-route.yaml`. Paste the result of 200 requests.
3. **Measure.** For each track, count requests and errors from the logs. What would make you abort?
4. **Promote.** Set the weights to 0/100 and prove all traffic reaches the canary.
5. **Abort.** Set them back to 100/0 and time how long until no request reaches the canary.

**Reflect:** for your riskiest app at work, which strategy would you use, and which metric would decide promote or abort?
