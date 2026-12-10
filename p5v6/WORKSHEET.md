# Worksheet: policies you can prove

1. **Warn first.** Apply the two policies with bindings in `Warn`. Apply `test/bad-pod.yaml`. Paste the warnings. Was the pod created?
2. **Find what would break.** Run `kyverno apply ... --cluster`. List every workload that fails, and fix them (pin by digest).
3. **Deny.** Switch the bindings to `Deny`. Apply the bad pod again. Paste the error. (If it still only warns, wait a few seconds: bindings take a moment to load.)
4. **The Deployment gap.** With a policy that matches only Pods, apply `test/tagged-deploy.yaml`. What does `kubectl apply` say? What does `kubectl get deploy` show? Where is the error?
5. **Close it.** Match Deployments, StatefulSets, DaemonSets, Jobs and CronJobs too. Apply the Deployment again.
6. **Required label.** Add the team-label policy. Try `kubectl create namespace scratch`, then create it with a `team` label.
7. **Prove it.** Run `kyverno test policies/test`. Then break a policy on purpose and run it again. Did the test catch it?

**Reflect:** which rule do people at your work break most often? Could it be a policy?
