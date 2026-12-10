# P5-V6 · Policy as Code

Stage 5 · Delivery: CI/CD and GitOps · Lesson 56 of 99

*Turn "please don't run privileged pods" into a rule the cluster enforces. Roll it out with warnings first, find what would break, close a gap that let Deployments slip past, and prove every policy with tests.*

**Video:** this lesson's video is linked from chapter P5-V6 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Write policies that block privileged pods and images without a digest, and prove they work.

## Before you start

Your cluster, and the Kyverno CLI installed. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`policies/bindings.yaml`](policies/bindings.yaml)
- [`policies/no-privileged.yaml`](policies/no-privileged.yaml)
- [`policies/require-digest.yaml`](policies/require-digest.yaml)
- [`policies/require-team-label.yaml`](policies/require-team-label.yaml)
- [`policies/test/bad-pod.yaml`](policies/test/bad-pod.yaml)
- [`policies/test/kyverno-test.yaml`](policies/test/kyverno-test.yaml)
- [`policies/test/resources.yaml`](policies/test/resources.yaml)
- [`policies/test/tagged-deploy.yaml`](policies/test/tagged-deploy.yaml)

## Steps

1. Apply both policies with bindings in warn mode, then apply the bad pod and record the warnings:
```
kubectl apply -f policies/ -f bindings-warn/
kubectl apply -n web -f examples/bad-pod.yaml
```
2. Scan everything already running, fix what fails by pinning digests, and scan again:
```
kyverno apply policies/ --cluster --policy-binding bindings-warn/
```
3. Switch the bindings to deny, wait a few seconds, and show the bad pod is now denied.
4. Apply a tagged Deployment, find the denial in its events, then apply the folder's workload version of the policy and show the Deployment itself is rejected.
5. Apply the namespace-label policy, and create a namespace with and without a `team` label.
6. Run the tests, then break the digest rule on purpose and run them again: `kyverno test tests/`

## You're done when

- [ ] Both policies went from warn to deny, with the cluster scanned clean in between.
- [ ] A tagged Deployment is rejected at apply time.
- [ ] Your tests pass, and fail when you break a rule on purpose.

## If it doesn't work

- **The bad pod is still created after switching to deny.** The binding change takes a moment to load. Wait a few seconds, and try again.
- **The pod is rejected, but by something else.** Read the message. A namespace's ResourceQuota (P5-V5) can reject it first; use another namespace.

## About this kit

Builds on the Kubernetes labs. The policies use the built-in ValidatingAdmissionPolicy (CEL), so the cluster needs nothing extra. The Kyverno CLI tests them offline and scans a live cluster.

| File | What it is |
|---|---|
| `policies/no-privileged.yaml` | blocks privileged containers in Pods and in Deployments, StatefulSets, DaemonSets, Jobs and CronJobs |
| `policies/require-digest.yaml` | blocks images not pinned by digest (`image@sha256:...`) |
| `policies/require-team-label.yaml` | new namespaces need a `team` label (includes its binding, in Deny mode) |
| `policies/bindings.yaml` | where the first two apply: every namespace except the system ones; starts in `Warn` |
| `policies/test/kyverno-test.yaml` | proves each policy blocks what it should and allows what it should |
| `policies/test/resources.yaml` | the good and bad examples the test uses |
| `WORKSHEET.md` | the task, step by step |

```bash
kyverno test policies/test                                   # in CI, on every change to a policy
kubectl apply -f policies/no-privileged.yaml -f policies/require-digest.yaml -f policies/bindings.yaml
kyverno apply policies/no-privileged.yaml policies/require-digest.yaml policies/bindings.yaml --cluster   # what would break?
# fix what fails, then change Warn to Deny in bindings.yaml and apply again
```

The digests in the examples point to the lab's own registry; use your own image's digest.
These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
