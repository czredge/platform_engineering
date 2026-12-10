# Worksheet: three replicas behind a Service

1. **Deploy.** `kubectl apply -f hello-deployment.yaml`. Paste `kubectl get deploy,rs,pods -l app=hello -o wide`.
2. **Pods change.** Delete one pod. Paste the pod list again. What changed, and what does that mean for clients?
3. **Service.** Apply `hello-service.yaml` and curl its ClusterIP from the VM. It fails. Paste the EndpointSlice and the Service's `Selector`. Fix the bug and paste six curl results.
4. **DNS.** From a temporary pod, curl `hello` and `hello.default.svc.cluster.local`. Paste the results.
5. **NodePort.** Apply `hello-nodeport.yaml` and curl `<node-ip>:30080` from the VM.
6. **Scale.** `kubectl scale deployment hello --replicas=5`. Paste the EndpointSlice. How did the Service learn about the new pods?

**Reflect:** what label would you put on every pod at work, so a Service could never pick the wrong ones?
