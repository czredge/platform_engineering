# P4-V7 · Persistent Storage in Kubernetes

Stage 4 · Containers and Kubernetes · Lesson 46 of 99

*A database in a pod loses everything when the pod is replaced, unless it has a volume. Watch data disappear, fix it with a PersistentVolumeClaim and a StatefulSet, and hit the classic permissions error on the way.*

**Video:** this lesson's video is linked from chapter P4-V7 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Run PostgreSQL with a PersistentVolumeClaim, and prove the data survives a pod restart.

## Before you start

Your cluster from P4-V3. Skim P3-V6, which compared block, file, and object storage. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`postgres-no-volume.yaml`](postgres-no-volume.yaml)
- [`postgres-statefulset.yaml`](postgres-statefulset.yaml)

## Steps

1. Run PostgreSQL without a volume, create a table, delete the pod, and show the table is gone:
```
kubectl apply -f postgres-no-volume.yaml
kubectl exec deploy/postgres -- psql -U postgres -c "CREATE TABLE orders (id int, item text);"
kubectl delete pod -l app=postgres
kubectl exec deploy/postgres -- psql -U postgres -c "SELECT * FROM orders;"
```
2. Delete it, and apply the StatefulSet. Find its claim and volume: `kubectl get pvc,pv`
3. If it crash-loops, read the log, and set `PGDATA` to a subdirectory of the volume, as the README shows.
4. Insert two rows, delete `postgres-0`, and prove the rows survive.
5. Find the data on the node: `kubectl get pv -o jsonpath='{.items[0].spec.local.path}{.items[0].spec.hostPath.path}'`, then `sudo ls` that path. Write one sentence on what happens if that node dies.

## You're done when

- [ ] You've lost a table without a volume, and kept it with the StatefulSet.
- [ ] You've found the claim, the volume, and the files on the node.
- [ ] You've explained what a node-local volume doesn't protect against.

## If it doesn't work

- **`psql` fails right after the pod starts.** The server is still starting. Wait a few seconds; P4-V8 adds a readiness probe for this.
- **`could not change permissions of the data directory`.** Point `PGDATA` at a subdirectory of the mounted volume.

## About this kit

Uses the official `postgres:18` image (the recording used a locally built PostgreSQL 18 image with the same settings).
k3s includes the `local-path` storage class, which stores volumes on the node's disk.

| File | What it is |
|---|---|
| `postgres-no-volume.yaml` | the first try: a database with no volume. Watch its data disappear. |
| `postgres-statefulset.yaml` | a headless Service and a StatefulSet with a `volumeClaimTemplate` |
| `WORKSHEET.md` | the task, step by step |

```bash
kubectl create secret generic pg-secret --from-literal=password="$(openssl rand -base64 24)"
kubectl apply -f postgres-statefulset.yaml
kubectl wait --for=condition=Ready pod/postgres-0 --timeout=120s
kubectl exec postgres-0 -- psql -U postgres -c "SELECT version();"
```

**Careful:** the `local-path` volumes use reclaim policy `Delete`. Deleting the PVC deletes the data.
These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
