# P4-V4 · Pods, Deployments and Services

Stage 4 · Containers and Kubernetes · Lesson 43 of 99

*Pods are disposable and their IP addresses change. Deploy three replicas from YAML, find them through a Service by name, break the Service with a one-letter typo, and open it to the outside with a NodePort.*

**Video:** this lesson's video is linked from chapter P4-V4 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Deploy the lab app with three replicas, and reach it through a Service.

## Before you start

Your cluster from P4-V3, and `hello` in your lab registry. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`hello-deployment.yaml`](hello-deployment.yaml)
- [`hello-nodeport.yaml`](hello-nodeport.yaml)
- [`hello-service.yaml`](hello-service.yaml)

## Steps

1. Apply the Deployment, and list the pods with their IPs:
```
kubectl apply -f hello-deployment.yaml
kubectl get pods -l app=hello -o wide
```
2. Apply the Service, and try it:
```
kubectl apply -f hello-service.yaml
curl -s "http://$(kubectl get svc hello -o jsonpath='{.spec.clusterIP}')/"
```
3. Find the bug from the endpoints, fix it, and apply again:
```
kubectl get endpointslices -l kubernetes.io/service-name=hello
kubectl describe svc hello | grep -i selector
```
4. Reach the app by name from a temporary pod: `kubectl run tmp --rm -it --image=<toolbox image> -- curl -s http://hello`
5. Apply the folder's NodePort Service, and curl the node on port 30080. If the first try fails, wait two seconds and retry.
6. Scale to five, and show the endpoints following: `kubectl scale deployment hello --replicas=5`

## You're done when

- [ ] You've found and fixed the selector bug from the endpoints.
- [ ] The app answers by Service name inside the cluster, and through the NodePort outside.
- [ ] The Service has five endpoints after scaling.

## If it doesn't work

- **The Service has no endpoints.** Compare the Service's selector with the pods' labels: `kubectl get pods --show-labels`.
- **`kubectl run -i` shows no output.** Very short commands can finish before the output is attached. Add `sleep 2;` before your command.

## About this kit

Needs the single-node k3s cluster from the previous lab and the `localhost:5000/hello:1.1` image (or change `image:` to any web image you can pull, and its port).

| File | What it is |
|---|---|
| `hello-deployment.yaml` | 3 replicas of hello, labeled `app: hello` |
| `hello-service.yaml` | a ClusterIP Service **with a deliberate bug** |
| `hello-nodeport.yaml` | the same pods on port 30080 of every node |
| `WORKSHEET.md` | the task, step by step |

For in-cluster tests you need an image with curl. Any small image works, for example: `kubectl run toolbox --image=curlimages/curl --restart=Never --rm -i -- curl -s hello`.
These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
