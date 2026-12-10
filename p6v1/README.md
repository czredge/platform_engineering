# P6-V1 · Metrics, Logs and Traces

Stage 6 · Observability · Lesson 59 of 99

*Metrics, logs, and traces aren't three ways to say the same thing. Each answers a different question, at a different cost. Look at all three from a small shop app, find one failed checkout, and map the four golden signals.*

**Video:** this lesson's video is linked from chapter P6-V1 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Map each of the four golden signals for the lab app to a metric, a log, or a trace.

## Before you start

Your cluster, and the shop from the `p6v1` folder. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`Dockerfile`](Dockerfile)
- [`k8s/shop.yaml`](k8s/shop.yaml)
- [`load.js`](load.js)
- [`payments.py`](payments.py)
- [`requirements.txt`](requirements.txt)
- [`shop.py`](shop.py)
- [`signals-worksheet.md`](signals-worksheet.md)
- [`telemetry.py`](telemetry.py)

## Steps

1. Deploy the shop, and send a minute of traffic: `kubectl apply -f shop/` then `k6 run load.js`
2. Read its metrics: `kubectl port-forward svc/shop 8080 &` then `curl -s localhost:8080/metrics | grep -E '^http_requests_total|checkout.*bucket'`
3. Find one failed checkout in the shop's logs, and follow its order ID into the payments logs:
```
kubectl logs deploy/shop | grep '"level": "error"' | head -1
kubectl logs deploy/payments | grep <order_id>
```
4. Count the shop pod's `http_` series, and work out what an `order_id` label would do.
5. Fill in the worksheet: for each golden signal, a metric, a log field, and a trace detail. Then decide: should a declined card count as an error?

## You're done when

- [ ] You've followed one failed checkout across both services by its order ID.
- [ ] Your worksheet maps all four golden signals.
- [ ] You've written your answer on declined cards, with a reason.

## If it doesn't work

- **Every log line appears twice.** The app's logger and the web framework's logger both print. The folder's version stops the duplicate.
- **Product names look like `b'...'`.** The database client is reading bytes. Set the client encoding to UTF-8, as the README shows.

## About this kit

The shop is the app for this whole stage: a storefront API (`shop`), a fake card processor (`payments`) and PostgreSQL. It already exposes the three signals:

- **metrics** at `/metrics` (Prometheus format): `http_requests_total` and the `http_request_duration_seconds` histogram, by service, route, method and status
- **logs** to stdout, one JSON object per line, with `order_id` and (once tracing is on) `trace_id`
- **traces** with OpenTelemetry, sent when `OTEL_EXPORTER_OTLP_ENDPOINT` is set (the tracing lesson)

| File | What it is |
|---|---|
| `shop.py`, `payments.py`, `telemetry.py` | the app; `telemetry.py` holds all the metrics, logging and tracing code |
| `Dockerfile`, `requirements.txt` | the image |
| `k8s/shop.yaml` | namespace, PostgreSQL, both services, an HTTPRoute (set the password first) |
| `load.js` | k6 traffic: browsing, checkouts, about 1 in 10 cards declined (`k6 run -e RATE=5 -e DURATION=1m load.js`) |
| `signals-worksheet.md` | the task: map each golden signal to a metric, a log and a trace |

Cards ending in `0002` are declined. These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
