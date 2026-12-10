# P4-V5 · Configuration and Secrets in Kubernetes

Stage 4 · Containers and Kubernetes · Lesson 44 of 99

*Keep settings and passwords out of your images with ConfigMaps and Secrets. Then change a setting and watch nothing happen, find out why, and learn the safe way to roll configuration out and back.*

**Video:** this lesson's video is linked from chapter P4-V5 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Move the app's settings into a ConfigMap and its password into a Secret, then change one safely.

## Before you start

Your cluster and the `hello` Deployment from P4-V4. Skim P3-V7, which covered secrets on a VM. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`hello-config-v2.yaml`](hello-config-v2.yaml)
- [`hello-config.yaml`](hello-config.yaml)
- [`hello-deployment.yaml`](hello-deployment.yaml)

## Steps

1. Create the Secret from a random value, and apply the ConfigMap and Deployment:
```
kubectl create secret generic hello-db --from-literal=password="$(openssl rand -base64 24)"
kubectl apply -f hello-config.yaml -f hello-deployment.yaml
kubectl logs deploy/hello | grep -i secret
```
2. Decode the Secret, then write down who in your cluster could do the same:
```
kubectl get secret hello-db -o jsonpath='{.data.password}' | base64 -d | wc -c
```
3. Patch the greeting, wait a minute, and explain why the app didn't change. Then `kubectl rollout restart deployment/hello`, and check again.
4. Apply the folder's immutable `hello-config-v2`, point the Deployment at it, and watch the rolling update. Try to edit v2, and record the refusal.
5. Roll back with `kubectl rollout undo deployment/hello`, note the warning, and write how you'd roll back with the file instead.

## You're done when

- [ ] The app reads its greeting from the ConfigMap and its password from the Secret.
- [ ] You've explained why the patched ConfigMap didn't change the app.
- [ ] You've rolled out v2, been refused an edit, and rolled back.

## If it doesn't work

- **The app can't find its password.** Check the volume mount path in the Deployment, and the path the app is told about.
- **Editing v2 doesn't fail.** Make sure it has `immutable: true`. Existing ConfigMaps can't be made immutable and back; create a new one.

## About this kit

Builds on the previous lab (Deployment and Service `hello`). Needs the `hello:1.1` image (it reads `GREETING` and `SECRET_FILE`).

| File | What it is |
|---|---|
| `hello-config.yaml` | a ConfigMap with `GREETING` |
| `hello-deployment.yaml` | hello with `envFrom` the ConfigMap and the Secret `hello-db` mounted as a file |
| `hello-config-v2.yaml` | an immutable, versioned ConfigMap |
| `WORKSHEET.md` | the task, step by step |

```bash
kubectl apply -f hello-config.yaml
kubectl create secret generic hello-db --from-literal=db-password="$(openssl rand -base64 24)"
kubectl apply -f hello-deployment.yaml
SVC=$(kubectl get svc hello -o jsonpath="{.spec.clusterIP}"); curl -s $SVC
```

The Secret is created from the command line on purpose, so no secret value is ever written to a file.
These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
