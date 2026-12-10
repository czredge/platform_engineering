# P4-V9 · Resources, Limits and Autoscaling

Stage 4 · Containers and Kubernetes · Lesson 48 of 99

*Pods without resource settings fight each other for CPU and memory. Set requests and limits, watch a container get OOMKilled, then load the app with k6 and watch the autoscaler add pods, until the node runs out of room.*

**Video:** this lesson's video is linked from chapter P4-V9 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Set requests and limits, load the app with k6, and watch the autoscaler add pods.

## Before you start

Skim P3-V2, the USE method. Your `hello` Deployment from P4-V8, and k6 installed on the node. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`hello-deployment.yaml`](hello-deployment.yaml)
- [`hello-hpa.yaml`](hello-hpa.yaml)
- [`load.js`](load.js)
- [`memory-hog.yaml`](memory-hog.yaml)

## Steps

1. Apply requests and limits, then check the QoS class and real use:
```
kubectl apply -f hello-deployment.yaml
kubectl get pod -l app=hello -o jsonpath='{.items[0].status.qosClass}{"\n"}'
kubectl top pods -l app=hello
```
2. Run the memory hog, and watch it get killed: `kubectl apply -f memory-hog.yaml` then `kubectl get pod memory-hog -w`. Record the reason and exit code from `kubectl describe pod memory-hog`.
3. Create the autoscaler, and check it at rest: `kubectl apply -f hello-hpa.yaml` then `kubectl get hpa`
4. Run the load test, and in a second terminal record the HPA every 30 seconds:
```
SVC=$(kubectl get svc hello -o jsonpath='{.spec.clusterIP}')
k6 run -e TARGET=http://$SVC load.js
while true; do kubectl get hpa hello --no-headers; sleep 30; done
```
5. From the k6 summary, record the request count, success rate, and p95. Write which ceiling you hit first, and what you'd change to go further.

## You're done when

- [ ] Your pods are Burstable, with requests close to measured use.
- [ ] The memory hog was OOMKilled with exit code 137.
- [ ] You've recorded replicas over time, p95, and the first ceiling you hit.

## If it doesn't work

- **`kubectl top` says metrics aren't available.** metrics-server is still starting, or isn't installed. k3s includes it; wait a minute and try again.
- **The HPA shows `<unknown>` for CPU.** The pods have no CPU request, so there's nothing to measure against.
- **The memory hog never gets killed.** It's growing too slowly under its CPU limit. Use the folder's fast version.

## About this kit

Builds on the previous labs. Needs metrics-server (included in k3s; check with `kubectl top nodes`) and [k6](https://k6.io) for the load test.

| File | What it is |
|---|---|
| `hello-deployment.yaml` | hello with probes, requests and limits |
| `memory-hog.yaml` | a pod that tries to hold 100 MB with a 32 MiB limit (uses any image with bash) |
| `hello-hpa.yaml` | an autoscaler: 2 to 6 replicas at 50% of the CPU request |
| `load.js` | a k6 script: 20 virtual users calling `/burn` for 3 minutes |
| `WORKSHEET.md` | the task, step by step |

```bash
kubectl apply -f hello-deployment.yaml -f hello-hpa.yaml
SVC=$(kubectl get svc hello -o jsonpath="{.spec.clusterIP}")
k6 run -e TARGET=http://$SVC load.js &
watch -n 10 kubectl get hpa hello
```
These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
