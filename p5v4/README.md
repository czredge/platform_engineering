# P5-V4 · GitOps with Argo CD

Stage 5 · Delivery: CI/CD and GitOps · Lesson 54 of 99

*Install Argo CD, let it pull your app from Git, then try to change the cluster behind its back. Watch drift detected, undone in seconds, and a bad release rolled back with git revert.*

**Video:** this lesson's video is linked from chapter P5-V4 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Install Argo CD, make Git the only way to change the cluster, and show drift being corrected.

## Before you start

Your cluster, and a Git server it can reach (the lab uses Gitea). Skim P2-V6, which introduced drift. Time: about 90 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`argocd-install/kustomization.yaml`](argocd-install/kustomization.yaml)
- [`cluster-config/apps/hello.yaml`](cluster-config/apps/hello.yaml)
- [`cluster-config/apps/web-access.yaml`](cluster-config/apps/web-access.yaml)
- [`cluster-config/root.yaml`](cluster-config/root.yaml)
- [`cluster-config/web-access/rolebinding.yaml`](cluster-config/web-access/rolebinding.yaml)
- [`hello-deploy/apps/hello/deployment.yaml`](hello-deploy/apps/hello/deployment.yaml)
- [`hello-deploy/apps/hello/service.yaml`](hello-deploy/apps/hello/service.yaml)
- [`lab-images/argocd/Dockerfile`](lab-images/argocd/Dockerfile)
- [`lab-images/redis/Dockerfile`](lab-images/redis/Dockerfile)

## Steps

1. Install the pinned Argo CD release, and wait for its four pods:
```
kubectl create namespace argocd
kubectl apply -k argocd/ --server-side
kubectl -n argocd get pods
```
2. Push the app's manifests to your Git server, apply the Application, and check it with `argocd app get hello --core` (set your context's namespace to `argocd` first).
3. Change the replica count in Git, push, and time how long it takes to reach the cluster. Add the webhook, and time it again.
4. Scale the Deployment by hand, and see the drift with `argocd app diff hello --core`. Turn on self-heal, and time how long it takes to undo.
5. Apply the RoleBinding, and test as a team member: `kubectl auth can-i scale deployment -n web --as sam --as-group web-team`
6. Move your Applications into the cluster-config repository, and apply only `root.yaml`.
7. Push the broken 1.3, watch the app stay Progressing, then `git revert` the commit, push, and time the recovery.

## You're done when

- [ ] The app syncs from Git, and a change reaches the cluster in seconds with a webhook.
- [ ] You've seen drift reported, then undone by self-heal, with times.
- [ ] Team members can read but not change the app, and a bad release was rolled back with `git revert`.

## If it doesn't work

- **The repo server keeps crashing.** Use the upstream images. If you rebuilt them, they need full GnuPG and Argo CD's wrapper scripts.
- **`argocd app diff` exits with code 1.** That means there's a difference, which makes it useful in scripts.
- **Changes take minutes to appear.** Argo CD is polling. Add the Git server's webhook to `/api/webhook`.

## About this kit

Builds on the Kubernetes labs (one-node cluster, the hello image in a local registry). You also need a Git server the cluster can reach: a Gitea on your lab machine, or any hosted Git service.

| Folder / file | What it is |
|---|---|
| `argocd-install/kustomization.yaml` | installs one pinned Argo CD release; turns off the parts this lab doesn't use |
| `hello-deploy/` | the app's deployment repo: `apps/hello/` (Deployment + Service) |
| `cluster-config/root.yaml` | the root Application: the only thing you apply by hand |
| `cluster-config/apps/` | one Application per app (app-of-apps) |
| `cluster-config/web-access/` | a RoleBinding: people in `web-team` can read the `web` namespace, not change it |
| `lab-images/` | Dockerfiles for rebuilding the Argo CD and Redis images, only for labs without registry access |
| `WORKSHEET.md` | the task, step by step |

```bash
kubectl create namespace argocd
kubectl apply -k argocd-install --server-side --force-conflicts
kubectl -n argocd get pods                 # wait for every pod to be Running
# push hello-deploy/ and cluster-config/ to your Git server, then edit repoURL in the Application files
kubectl apply -f cluster-config/root.yaml
kubectl config set-context --current --namespace=argocd && argocd login --core
argocd app get hello
```

Change the `image:` line in `hello-deploy/apps/hello/deployment.yaml` to your own hello image (by digest).
These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
