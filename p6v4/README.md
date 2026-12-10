# P6-V4 · Tracing with OpenTelemetry

Stage 6 · Observability · Lesson 62 of 99

*Turn on OpenTelemetry tracing in a two-service app, keep the traces that matter with tail sampling, and read them to find the slowest step, including a gap no span explained, and a database write that took 127 milliseconds.*

**Video:** this lesson's video is linked from chapter P6-V4 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Instrument the app with OpenTelemetry, and find the slowest step in a request.

## Before you start

The shop and Loki from P6-V3. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`lab-images/Dockerfile.tempo`](lab-images/Dockerfile.tempo)
- [`shop.py`](shop.py)
- [`telemetry.py`](telemetry.py)
- [`tempo.yaml`](tempo.yaml)
- [`trace-collector.yaml`](trace-collector.yaml)
- [`traceview.py`](traceview.py)

## Steps

1. Install Tempo and the tracing collector, then turn tracing on in the shop and payments by setting `OTEL_EXPORTER_OTLP_ENDPOINT`, as the README shows.
2. Send traffic, then search for checkouts and print the slowest as a waterfall: `python3 traceview.py --query '{ resource.service.name = "shop" && name = "POST /checkout" }'`
3. Find a gap no span explains, read the code to find what's happening there, and add a span around it. Redeploy, and show it in a new trace.
4. Search for checkouts slower than 100 milliseconds, and name the slowest step.
5. Read the collector's sampling counters, and work out the share of error traces it kept.
6. Take a failed checkout's `trace_id` from Loki, and open its trace. If it's not there yet, wait for the sampling decision.

## You're done when

- [ ] Traces cross both services, and you've named the slowest step.
- [ ] You've explained at least one gap with a span of your own.
- [ ] You've gone from a failed checkout's log line straight to its trace.

## If it doesn't work

- **A trace from a log line isn't found.** Tail sampling waits for the trace to finish before forwarding it. Try again after about 10 seconds.
- **Payments' spans start a new trace.** The `traceparent` header isn't being passed on. Check the outgoing HTTP instrumentation is turned on.

## About this kit

Builds on the shop and the `monitoring` namespace. The shop already has the OpenTelemetry SDK (`telemetry.py`); setting `OTEL_EXPORTER_OTLP_ENDPOINT` turns tracing on.

| File | What it is |
|---|---|
| `tempo.yaml` | Tempo as one binary with a volume, keeping traces for 3 days |
| `trace-collector.yaml` | the OpenTelemetry Collector that receives every span, keeps errors, slow traces and 20% of the rest (tail sampling), and forwards to Tempo |
| `telemetry.py` | the shop's tracing setup: Flask, requests and psycopg instrumentation; `trace_id` on every log line |
| `shop.py` | includes a hand-made span around opening the database connection |
| `traceview.py` | prints one trace from Tempo as a text waterfall |
| `lab-images/` | only for labs without registry access |

```bash
kubectl apply -f tempo.yaml -f trace-collector.yaml
# in the shop's Deployments: OTEL_EXPORTER_OTLP_ENDPOINT=http://otel-collector.monitoring:4318
kubectl -n monitoring port-forward svc/tempo 3200 &
curl -s -G localhost:3200/api/search --data-urlencode 'q={ name="POST /checkout" && duration > 100ms }' | jq
./traceview.py <trace-id>
```

Traces arrive about 10 seconds late: the collector waits for each trace to finish before deciding whether to keep it.
These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
