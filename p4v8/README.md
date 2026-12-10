# P4-V8 · Health Probes and Rolling Updates

Stage 4 · Containers and Kubernetes · Lesson 47 of 99

*Ship a broken release on purpose, and watch Kubernetes refuse to send it traffic. Readiness, liveness, and startup probes, a rolling update that pauses itself, 120 requests with zero errors, and a rollback.*

**Video:** this lesson's video is linked from chapter P4-V8 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Ship a broken version, watch readiness stop the rollout, and roll back.

## Before you start

Your `hello` Deployment and Service from P4-V4, and versions 1.2 and 1.3 of `hello` in your lab registry. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`hello-1.3.patch`](hello-1.3.patch)
- [`hello-deployment.yaml`](hello-deployment.yaml)

## Steps

1. Apply the folder's Deployment with probes and the rollout strategy, then roll out 1.2, recording the reason:
```
kubectl apply -f hello-deployment.yaml
kubectl set image deployment/hello hello=localhost:5000/hello:1.2
kubectl annotate deployment/hello kubernetes.io/change-cause="update to 1.2" --overwrite
kubectl rollout status deployment/hello
```
2. In a second terminal, start a request loop against the Service, counting results:
```
SVC=$(kubectl get svc hello -o jsonpath='{.spec.clusterIP}')
for i in $(seq 120); do curl -s -o /dev/null -w '%{http_code}\n' http://$SVC/; sleep 0.5; done | sort | uniq -c
```
3. Roll out the broken 1.3, and watch it stall: `kubectl set image deployment/hello hello=localhost:5000/hello:1.3` then `kubectl rollout status deployment/hello --timeout=45s`
4. Show why: `kubectl get pods -l app=hello` and `kubectl describe pod <new pod> | grep -A3 Readiness`
5. When the loop finishes, record the counts. Roll back, and check the history:
```
kubectl rollout undo deployment/hello
kubectl rollout history deployment/hello
```

## You're done when

- [ ] The 1.3 rollout stalled with the new pod not ready.
- [ ] Your loop shows zero failed requests during the broken rollout.
- [ ] You've rolled back, and the history records why.

## If it doesn't work

- **Old pods show `Error` as they stop.** The lab app doesn't handle SIGTERM gracefully. Real apps should finish in-flight requests and exit cleanly.
- **The broken rollout takes down capacity.** Check the strategy: `maxUnavailable: 0` keeps every old pod until a new one is ready.

## About this kit

Builds on the previous labs (`hello` Deployment and Service, ConfigMap `hello-config`).

| File | What it is |
|---|---|
| `hello-deployment.yaml` | hello with startup, liveness and readiness probes and a safe rolling-update strategy |
| `hello-1.3.patch` | the deliberate bug for version 1.3 (readiness fails without `CACHE_URL`) |
| `WORKSHEET.md` | the task, step by step |

Build the versions from the `hello` source in the images lab:
```bash
docker build --build-arg VERSION=1.2 -t localhost:5000/hello:1.2 . && docker push localhost:5000/hello:1.2
patch main.go < hello-1.3.patch
docker build --build-arg VERSION=1.3 -t localhost:5000/hello:1.3 . && docker push localhost:5000/hello:1.3
```

A request loop for step 3:
```bash
SVC=$(kubectl get svc hello -o jsonpath="{.spec.clusterIP}")
ok=0; bad=0; for i in $(seq 1 120); do curl -s -o /dev/null -w "%{http_code}" --max-time 2 $SVC | grep -q 200 && ok=$((ok+1)) || bad=$((bad+1)); sleep 0.5; done; echo "$ok OK, $bad failed"
```
These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
