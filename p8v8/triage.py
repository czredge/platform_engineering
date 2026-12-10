#!/usr/bin/env python3
"""triage.py: an on-call helper. Reads the firing alert, its runbook and the failing pod's logs (read-only),
removes anything that looks like a secret, and asks a model what to check first, answering only from that context.
It never runs a command: it suggests, a person decides.

The model is whatever MODEL_URL and MODEL point at (OpenAI-compatible): lab-mimic in the lab, or a real one
(Ollama, LM Studio, the llama.cpp server)."""
import json, os, re, subprocess, sys, urllib.request
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from redact import redact   # nothing that looks like a secret leaves for the model
MODEL_URL = os.environ.get("MODEL_URL", "https://models.lab.example/v1")
MODEL = os.environ.get("MODEL", "lab-mimic")
CA = os.environ.get("CA", os.path.expanduser("~/pki/ca.crt"))

def sh(*a): return subprocess.run(a, capture_output=True, text=True).stdout
def get(url):
    import ssl; ctx = ssl.create_default_context(cafile=CA) if url.startswith("https") else None
    return urllib.request.urlopen(url, context=ctx, timeout=30).read().decode()
def ask(system, question):
    import ssl; ctx = ssl.create_default_context(cafile=CA)
    req = urllib.request.Request(MODEL_URL + "/chat/completions", method="POST", headers={"Content-Type": "application/json", "X-Team": "platform"},
                                 data=json.dumps({"model": MODEL, "messages": [{"role": "system", "content": system}, {"role": "user", "content": question}]}).encode())
    return json.loads(urllib.request.urlopen(req, context=ctx, timeout=120).read())["choices"][0]["message"]["content"]

args = sys.argv[1:]
def opt(flag, default=""):
    return args[args.index(flag) + 1] if flag in args else default
no_context = "--no-context" in args
alerts = json.loads(sh("kubectl", "-n", "monitoring", "exec", "deploy/prometheus-server", "--", "wget", "-qO-", "http://prometheus-alertmanager:9093/api/v2/alerts?active=true"))
want = opt("--alert")
alert = next((a for a in alerts if a["labels"].get("alertname") == want or (not want and a["labels"].get("alertname") != "Watchdog")), None)
if not alert: sys.exit("no firing alerts")
name, ns = alert["labels"]["alertname"], opt("--ns", alert["labels"].get("namespace", "default"))
print(f"alert:    {name} ({ns}): {alert['annotations'].get('summary', '')}")

articles = []
rb = alert["annotations"].get("runbook_url", "")
if rb:   # the runbook, with its table rows turned into sentences the model can quote
    text = get(rb.replace("/src/branch/", "/raw/branch/"))
    rows = [[c.strip(" `") for c in l.strip("|").split("|")] for l in text.splitlines() if l.startswith("|") and "---" not in l][1:]
    articles.append(("runbook", " ".join(f"If the log says {r[0]}, the likely cause is {r[1]}; fix: {r[2]}." for r in rows if len(r) == 3)))
error = ""
pods = json.loads(sh("kubectl", "-n", ns, "get", "pods", "--field-selector=status.phase=Failed", "-o", "json") or '{"items": []}')["items"]
if pods:
    pod = sorted(pods, key=lambda p: p["metadata"]["creationTimestamp"])[-1]["metadata"]["name"]
    logs = sh("kubectl", "-n", ns, "logs", pod, "--tail=20")
    # the log is the question, not the answer: as context, the model just repeated it back
    error = next((l.strip() for l in logs.splitlines() if re.search(r"FAIL|Error|error|Fatal|failed", l)), "")
context, hidden = redact("\n".join(f"[KB-{i}] {title}\n{body}" for i, (title, body) in enumerate(articles, 1)))
print(f"logs:     {pod if pods else 'none'} (used for the question only)")
print(f"context:  {', '.join(t for t, _ in articles) or 'none'}; {len(context)} characters; {hidden} secret-looking value(s) removed")

system = "Answer the on-call engineer using only the articles below, and cite the article. If they don't cover it, say you don't know.\n\n" + ("" if no_context else context)
question = opt("--ask") or f"{name}: the log says {error!r}. What is the likely cause and the fix?"
print(f"question: {question}")
print(f"answer:   {ask(system, question)}")
print("nothing was run: check the answer against the cited article, then decide.")
