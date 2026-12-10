#!/usr/bin/env python3
"""traceview.py: print one trace from Tempo as an indented waterfall.

  traceview.py <trace-id>            (Tempo at $TEMPO_ADDR, default http://localhost:3200)
"""
import json, os, sys, urllib.request

addr = os.environ.get("TEMPO_ADDR", "http://localhost:3200")
doc = json.load(urllib.request.urlopen(f"{addr}/api/traces/{sys.argv[1]}"))
spans = []
for batch in doc.get("batches", doc.get("resourceSpans", [])):
    svc = next((a["value"].get("stringValue") for a in batch["resource"]["attributes"] if a["key"] == "service.name"), "?")
    for scope in batch.get("scopeSpans", batch.get("instrumentationLibrarySpans", [])):
        for s in scope["spans"]:
            spans.append(dict(id=s["spanId"], parent=s.get("parentSpanId", ""), name=s["name"], svc=svc,
                              start=int(s["startTimeUnixNano"]), end=int(s["endTimeUnixNano"]),
                              error=s.get("status", {}).get("code") == "STATUS_CODE_ERROR"))
t0 = min(s["start"] for s in spans)
total = max(s["end"] for s in spans) - t0
kids = {}
for s in spans:
    kids.setdefault(s["parent"], []).append(s)
ids = {s["id"] for s in spans}
WIDTH = 40

def show(s, depth):
    off, dur = (s["start"] - t0) / 1e6, (s["end"] - s["start"]) / 1e6
    a = int(WIDTH * (s["start"] - t0) / total)
    b = max(a + 1, int(WIDTH * (s["end"] - t0) / total))
    bar = " " * a + "#" * (b - a) + " " * (WIDTH - b)
    name = ("  " * depth + s["name"])[:44]
    print(f"{name:<44} {s['svc']:<9} {off:7.1f} {dur:7.1f} ms  |{bar}|{'  ERROR' if s['error'] else ''}")
    for k in sorted(kids.get(s["id"], []), key=lambda x: x["start"]):
        show(k, depth + 1)

print(f"{'span':<44} {'service':<9} {'start':>7} {'took':>7}")
for root in sorted([s for s in spans if s["parent"] not in ids], key=lambda x: x["start"]):
    show(root, 0)
