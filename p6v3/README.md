# P6-V3 · Centralized Logs with Loki

Stage 6 · Observability · Lesson 61 of 99

*Ship every container's logs, including the ingress, to Loki with an OpenTelemetry Collector. Then take one failed checkout and find every log line behind it, across three services, with one request ID and LogQL.*

**Video:** this lesson's video is linked from chapter P6-V3 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Ship app and ingress logs to Loki, and find every line behind one failed checkout.

## Before you start

The shop and Prometheus from P6-V2, and `logcli` installed. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`lab-images/Dockerfile.loki`](lab-images/Dockerfile.loki)
- [`lab-images/Dockerfile.otelcol`](lab-images/Dockerfile.otelcol)
- [`log-collector.yaml`](log-collector.yaml)
- [`loki.yaml`](loki.yaml)
- [`queries.logql`](queries.logql)
- [`telemetry.py`](telemetry.py)
- [`traefik-access-logs.yaml`](traefik-access-logs.yaml)

## Steps

1. Install Loki and the collector, and check both are running: `kubectl apply -f loki.yaml -f log-collector.yaml`
2. Check the labels Loki indexes: `logcli labels` and `logcli labels service_name`
3. Turn on Traefik's JSON access log with the request ID header. Before you set it, confirm the key for your installed chart version: `helm show values traefik/traefik --version <installed version> | grep -n -A5 accessLog`
4. Send traffic, then find failed checkouts: `logcli query '{service_name="shop"} | json | msg="checkout failed"'`
5. Pick one request ID, and find every line behind it, from the ingress to payments, in time order.
6. Count errors and warnings per service over ten minutes with `count_over_time`.

## You're done when

- [ ] Logs from every pod, and the ingress, reach Loki.
- [ ] You've followed one failed checkout across three services with one query.
- [ ] You've counted errors per service, and named one count that should be a metric.

## If it doesn't work

- **A Helm setting changes nothing.** The key may be from another chart version. Check `helm show values` for the version you installed.
- **The collector logs "connection refused".** Loki isn't ready yet. The collector retries; check again in a minute.

## About this kit

Builds on the shop and the `monitoring` namespace from the earlier lessons.

| File | What it is |
|---|---|
| `loki.yaml` | Loki as one binary with a volume: enough for a lab (production splits it up and uses object storage) |
| `log-collector.yaml` | an OpenTelemetry Collector on every node: reads all container logs, adds Kubernetes labels, sends them to Loki |
| `traefik-access-logs.yaml` | k3s only: turns on JSON access logs for the bundled Traefik, keeping the `X-Request-Id` header |
| `telemetry.py` | the shop's logging: one JSON object per line, with `request_id` on every line logged during a request |
| `queries.logql` | the queries from the video |
| `lab-images/` | only for labs without registry access |

```bash
kubectl apply -f loki.yaml -f log-collector.yaml
kubectl -n monitoring port-forward svc/loki 3100 &
export LOKI_ADDR=http://localhost:3100
logcli labels service_name
logcli query --since=10m '{service_name="shop"} | json | msg="checkout failed"'
```

`logcli` comes with each Loki release. Request IDs only line up if the edge (or the client) sends one and every service passes it on.
These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
