"""Shared telemetry for the shop services: JSON logs, Prometheus metrics, OpenTelemetry traces.

Settings (environment): SERVICE_NAME, OTEL_EXPORTER_OTLP_ENDPOINT (traces off when unset).
"""
import json, logging, os, sys, time
from flask import Flask, g, request, has_request_context
from prometheus_client import Counter, Histogram, generate_latest, CONTENT_TYPE_LATEST
from opentelemetry import trace

SERVICE = os.environ.get("SERVICE_NAME", "shop")

REQUESTS = Counter("http_requests_total", "HTTP requests", ["service", "route", "method", "status"])
LATENCY = Histogram("http_request_duration_seconds", "HTTP request duration", ["service", "route", "method"],
                    buckets=(0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1, 2.5, 5))


class JsonFormatter(logging.Formatter):
    def format(self, rec):
        span = trace.get_current_span().get_span_context()
        doc = {"time": time.strftime("%Y-%m-%dT%H:%M:%S", time.gmtime(rec.created)) + f".{int(rec.msecs):03d}Z",
               "level": rec.levelname.lower(), "service": SERVICE, "msg": rec.getMessage()}
        if span.is_valid:
            doc["trace_id"] = format(span.trace_id, "032x")
        if has_request_context() and request.headers.get("X-Request-Id"):
            doc["request_id"] = request.headers["X-Request-Id"]   # on every line logged during a request
        doc.update(getattr(rec, "fields", {}))
        return json.dumps(doc)


def logger():
    log = logging.getLogger("app." + SERVICE)
    log.propagate = False
    if not log.handlers:
        h = logging.StreamHandler(sys.stdout)
        h.setFormatter(JsonFormatter())
        log.addHandler(h)
        log.setLevel(logging.INFO)
    return log


def setup_tracing(app):
    endpoint = os.environ.get("OTEL_EXPORTER_OTLP_ENDPOINT")
    if not endpoint:
        return
    from opentelemetry.sdk.resources import Resource
    from opentelemetry.sdk.trace import TracerProvider
    from opentelemetry.sdk.trace.export import BatchSpanProcessor
    from opentelemetry.exporter.otlp.proto.http.trace_exporter import OTLPSpanExporter
    from opentelemetry.instrumentation.flask import FlaskInstrumentor
    from opentelemetry.instrumentation.requests import RequestsInstrumentor
    from opentelemetry.instrumentation.psycopg import PsycopgInstrumentor
    provider = TracerProvider(resource=Resource.create({"service.name": SERVICE}))
    provider.add_span_processor(BatchSpanProcessor(OTLPSpanExporter()))
    trace.set_tracer_provider(provider)
    FlaskInstrumentor().instrument_app(app, excluded_urls="healthz,ready,metrics")
    RequestsInstrumentor().instrument()
    PsycopgInstrumentor().instrument()


def create_app():
    app = Flask(SERVICE)
    log = logger()
    setup_tracing(app)

    @app.before_request
    def start():
        g.start = time.perf_counter()

    @app.after_request
    def record(resp):
        if request.path in ("/healthz", "/ready", "/metrics"):
            return resp
        route = request.url_rule.rule if request.url_rule else "unmatched"
        took = time.perf_counter() - g.start
        REQUESTS.labels(SERVICE, route, request.method, str(resp.status_code)).inc()
        LATENCY.labels(SERVICE, route, request.method).observe(took)
        log.info("request", extra={"fields": {"method": request.method, "path": request.path, "status": resp.status_code,
                                              "duration_ms": round(took * 1000, 1)}})
        return resp

    @app.get("/healthz")
    def healthz():
        return "ok\n"

    @app.get("/metrics")
    def metrics():
        return generate_latest(), 200, {"Content-Type": CONTENT_TYPE_LATEST}

    return app, log
