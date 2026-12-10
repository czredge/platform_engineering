# P4-V3 · How Kubernetes Works

Stage 4 · Containers and Kubernetes · Lesson 42 of 99

*Kubernetes is a set of controllers that keep comparing what you asked for with what's running, and fixing the difference. Build a one-node cluster, watch a pod get stuck, and watch the cluster heal itself.*

**Video:** this lesson's video is linked from chapter P4-V3 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Create a local single-node cluster, and identify every control-plane component at work.

## Before you start

Your lab VM with at least 8 GB of memory (12 GB is better), and your lab registry from P4-V2. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`registries.yaml`](registries.yaml)

## Steps

1. Install k3s, and check the node and the readiness endpoint:
```
curl -sfL https://get.k3s.io | sh -
sudo k3s kubectl get nodes
sudo k3s kubectl get --raw='/readyz?verbose' | tail -n 5
```
2. Set up `kubectl` for your user, as the README shows, and find the k3s process with `ps -ef | grep -E 'k3s|containerd'`.
3. Create a deployment with two replicas, and watch it roll out:
```
kubectl create deployment hello --image=localhost:5000/hello:1.1 --replicas=2
kubectl rollout status deployment/hello --timeout=60s
```
4. If pods stay Pending, find out why: `kubectl describe pod <name>` and `kubectl describe node | grep -i taint`.
5. Delete one pod, and time how long the cluster takes to replace it: `kubectl delete pod <name>; kubectl get pods -w`
6. Read the events, and match each step to the component that did it: `kubectl get events --sort-by=.lastTimestamp | tail -n 8`

## You're done when

- [ ] Your node is Ready, and you've found the readiness checks and the k3s process.
- [ ] A deleted pod was replaced, and you've recorded how long it took.
- [ ] You've matched each event to the controller, scheduler, or kubelet.

## If it doesn't work

- **Pods stay Pending with a `disk-pressure` taint.** Your VM's disk is nearly full. Free space or grow the disk; don't lower eviction thresholds on a real cluster.
- **`ImagePullBackOff`.** The cluster can't reach your lab registry. Check `/etc/rancher/k3s/registries.yaml` from the folder, then `sudo systemctl restart k3s`.

## About this kit

A single-node Kubernetes cluster with [k3s](https://k3s.io) in your practice lab VM (2 vCPUs and 4 GB RAM or more; 8 GB is comfortable).

```bash
curl -sfL https://get.k3s.io | sh -          # installs k3s as a systemd service
sudo k3s kubectl get nodes
mkdir -p ~/.kube && sudo cp /etc/rancher/k3s/k3s.yaml ~/.kube/config && sudo chown $USER ~/.kube/config
kubectl get --raw "/readyz?verbose"
```

The image `localhost:5000/hello:1.1` comes from the registry lab. To use it from k3s, create `/etc/rancher/k3s/registries.yaml` with the
contents of `registries.yaml` in this kit and restart k3s (`sudo systemctl restart k3s`). Or use any public image you can pull.

Remove k3s completely with `/usr/local/bin/k3s-uninstall.sh`.
These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
