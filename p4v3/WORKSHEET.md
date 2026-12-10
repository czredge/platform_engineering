# Worksheet: build a cluster and watch it work

1. **Cluster.** Paste `kubectl get nodes -o wide` and the `etcd` and `informer-sync` lines of `kubectl get --raw "/readyz?verbose"`.
2. **Components.** Run `ps -eo pid,args | grep -E "k3s|containerd"`. Where are the API server, scheduler and controller manager running in k3s? Where would they run in a standard cluster?
3. **Deploy.** `kubectl create deployment hello --image=localhost:5000/hello:1.1 --replicas=2`, then `kubectl get pods -l app=hello`. If a pod is Pending, find out why with `kubectl describe pod` and the node's taints.
4. **Self-healing.** Delete one pod and time how long until two are Running again.
5. **Who did what.** For the new pod, paste `kubectl get events --field-selector involvedObject.name=<pod> -o custom-columns=FROM:.reportingComponent,REASON:.reason` and the ReplicaSet's `SuccessfulCreate` event. Name the component behind each line.

**Reflect:** what would happen to your pods if the only node in this cluster rebooted? What would change with three nodes?
