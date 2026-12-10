# Worksheet: ship a broken version, safely

1. **Probes.** Apply `hello-deployment.yaml`. Paste `kubectl describe deploy hello | grep -E "Liveness|Readiness|Startup"`. In one line each: what happens when each probe fails?
2. **Good update.** `kubectl set image deployment/hello hello=localhost:5000/hello:1.2` and paste the `rollout status` output.
3. **Bad update.** Start the request loop, then roll out 1.3. Paste: the `rollout status` timeout, `kubectl get pods`, the readiness probe event, and the loop's result.
4. **Roll back.** `kubectl rollout undo deployment/hello`, then annotate a change-cause. Paste `kubectl rollout history deployment/hello`.
5. **Bonus.** Set `maxUnavailable: 1` and repeat step 3. Did any requests fail? Why or why not?

**Reflect:** what does your app's readiness check need to know? What should it *not* depend on?
