# Stage 4 project: run an app on Kubernetes

**Scenario (fictional).** The team behind `hello` is moving from one VM to a Kubernetes cluster. The app needs its PostgreSQL database, HTTPS on its own hostname, and must keep answering through updates and failures.

## Requirements

1. **App:** hello as a Deployment with at least 2 replicas, readiness and liveness probes, requests and limits, and a graceful stop.
2. **Config:** settings in a ConfigMap, the database password in a Secret (never in Git).
3. **Database:** PostgreSQL as a StatefulSet with a PersistentVolumeClaim; data survives a pod restart.
4. **Traffic:** HTTPS on `hello.lab.example` through an Ingress or the Gateway API, with HTTP redirected to HTTPS.
5. **Scaling:** an autoscaler with a minimum of 2; limits justified with measurements (`kubectl top`, a load test).
6. **Packaging:** everything installable with one Helm chart (or one `kubectl apply -k`), with values for dev and prod.

## Deliverables

- The Helm chart and values files, in Git.
- `verify-stage4.sh` output: every check passing.
- Scaling evidence: `kubectl get hpa` during a load test, and the k6 summary.
- Rollback evidence: a failed upgrade and the rollback (`helm history`).
- One page of design notes: why these requests and limits, why this storage, what's still a risk.

## How it is judged

- Zero failed requests during a rolling update, and recovery from a deleted pod.
- Limits backed by measurements, not guesses.
- Database data survives a restart; the password is not in the repository.
- A teammate can install it into a new namespace from your README alone.
