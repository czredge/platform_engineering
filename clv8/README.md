# CL-V8 · Day-2 Cluster Operations

Module 1 · Cloud Platforms · Lesson 81 of 99

*Building a cluster is day one. Drain a node with one replica, and with three plus a PodDisruptionBudget, compare what users see, and learn the safe order for upgrading a managed cluster.*

**Video:** this lesson's video is linked from chapter CL-V8 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Drain a node with one replica, then with three and a budget, and compare what users saw.

## Before you start

Skim P4-V4 (Deployments) and P4-V8 (probes). Your lab VM. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`drain-test.sh`](drain-test.sh)
- [`kind-3-nodes.yaml`](kind-3-nodes.yaml)
- [`pdb.yaml`](pdb.yaml)
- [`web.yaml`](web.yaml)

## Steps

1. On a light-size lab VM, stop the other lab clusters first. Then create the cluster: `kind create cluster --name day2 --config kind-3-nodes.yaml`
2. Deploy `web` with one replica, and drain its node with the probe running: `./drain-test.sh day2-worker`
3. Uncordon the node, scale `web` to three replicas, and apply the budget: `kubectl apply -f pdb.yaml`
4. Run the drain test again.
5. Compare the two probe logs: write down how many requests failed each time, and why.

**Cost:** free, on the lab VM.

## You're done when

- [ ] You've drained a node both ways, with the probe running.
- [ ] You've recorded the failed requests for each run, with the reason.

## If it doesn't work

- **The drain never finishes.** The budget allows zero disruptions, or there aren't enough replicas elsewhere. Use `maxUnavailable: 1` and at least three replicas.
- **The kind cluster won't start.** The VM may be short of memory. Stop the other lab clusters, and try again.

## About this kit

Everything runs on the lab VM with kind, for free.

- `kind-3-nodes.yaml`: a control plane and two workers. Port 30880 on the VM reaches the web service through the control-plane node, which the test never drains.
- `web.yaml`: the web Deployment (nginx, one replica, spread across nodes) and its NodePort service.
- `pdb.yaml`: the budget: `maxUnavailable: 1`.
- `drain-test.sh <node>`: deploys `web` if it isn't there, checks a web pod is on the node, starts the probe (one request a second), drains the node, and counts failed requests. Each run keeps its probe log, named after the replica count and budget, such as `probe-1r-nobudget-101500.log`.

The two runs:

```
kind create cluster --name day2 --config kind-3-nodes.yaml
./drain-test.sh day2-worker            # run 1: 1 replica, no budget (use the node the script names)
kubectl uncordon day2-worker
kubectl scale deploy/web --replicas=3
kubectl apply -f pdb.yaml
./drain-test.sh day2-worker            # run 2: 3 replicas and the budget
kubectl uncordon day2-worker
kind delete cluster --name day2        # when you're done
```

Run 1 fails requests from the moment the pod is evicted until its replacement is ready on the other worker, including the image pull if that node doesn't have it yet. Run 2 should show no failures, or very few: if any, check the log's timestamps against the drain.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
