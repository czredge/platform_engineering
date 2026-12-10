# P8-V6 · GPU Scheduling Concepts

Stage 8 · Internal Platforms and AI Workloads · Lesson 95 of 99

*See how Kubernetes schedules GPUs without owning one: advertise a stand-in GPU resource the way a device plugin does, then watch a third pod wait for a free GPU, half a GPU get rejected, a taint keep ordinary pods off the GPU node, and a quota cap a team's GPUs.*

**Video:** this lesson's video is linked from chapter P8-V6 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Schedule GPU work so it lands only where GPUs are, never overbooks them, and stays within a team's budget.

## Before you start

Skim P4-V9 (requests, limits, and scheduling) and P8-V3 (quotas). Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`advertise.sh`](advertise.sh)
- [`gpu-job.yaml`](gpu-job.yaml)
- [`gpu-quota.yaml`](gpu-quota.yaml)
- [`model-on-gpu.yaml`](model-on-gpu.yaml)
- [`plain-pod.yaml`](plain-pod.yaml)

## Steps

1. Advertise two stand-in GPUs, and label the node: `./advertise.sh 2`
2. Start three one-GPU pods, and explain the one that waits.
3. Try half a GPU, and read the error.
4. Taint the node, and see which pods are kept off. On a one-node lab, take the taint off again straight away.
5. Give the team a quota of one GPU, and watch the second pod refused.
6. Remove the stand-in: pods, quota, label, and the advertised GPUs.
7. Write down how you'd know whether real GPUs are busy.

## You're done when

- [ ] You've explained why the third pod waited, and why half a GPU was refused.
- [ ] You've seen the taint and the quota each keep a pod off.
- [ ] The stand-in is removed, and the node shows no GPUs.

## About this kit

**Stand-in:** the lab has no GPU, so `advertise.sh` tells Kubernetes the node has two `example.com/gpu`, the way a device plugin would.
On a real cluster, NVIDIA's device plugin (or the GPU Operator) finds the cards and advertises `nvidia.com/gpu`; everything below works the same with that name.

```bash
./advertise.sh 2 && kubectl label node lab-k8s gpu.example.com/present=true
for i in 1 2 3; do kubectl create -f gpu-job.yaml; done        # two run, one waits: Insufficient example.com/gpu
kubectl taint node lab-k8s gpu=true:NoSchedule                   # keep ordinary pods off GPU nodes
kubectl create -f plain-pod.yaml                                 # Pending: untolerated taint
kubectl taint node lab-k8s gpu=true:NoSchedule-                  # (one-node lab: take it off again)
kubectl apply -f gpu-quota.yaml                                  # a team's GPU budget
./advertise.sh 0 && kubectl label node lab-k8s gpu.example.com/present-   # remove the stand-in
```

- Whole GPUs only: `500m` is rejected. Sharing one GPU needs time-slicing or MIG, set up in the device plugin.
- Kubernetes knows a GPU is allocated, not whether it's busy. For use, scrape the GPU's own metrics (NVIDIA's DCGM exporter).
- `model-on-gpu.yaml`: a llama.cpp model server on a real NVIDIA node.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
