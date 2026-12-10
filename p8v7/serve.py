"""serve.py: runs the lab-mimic stand-in model the way a real model server runs (llama.cpp server, Ollama, vLLM).

lab-mimic is SCRIPTED: it follows rules, it doesn't understand language. This wrapper adds what matters for running a
model server on Kubernetes, with timings shaped like a small model on a CPU:
  - loading takes time (MODEL_LOAD_SECONDS); /health answers 503 "loading model" until it's done, like llama.cpp
  - a fixed number of parallel slots (SLOTS); extra requests wait in a queue
  - generation time grows with tokens (PROMPT_MS_PER_TOKEN, MS_PER_TOKEN)
  - Prometheus metrics on /metrics
Swap it for a real server by changing the image and two client settings: the base URL and the model name.
"""
import asyncio, json, os, threading, time
from fastapi import FastAPI, HTTPException, Request, Response
from prometheus_client import Counter, Gauge, Histogram, generate_latest, CONTENT_TYPE_LATEST
import mimic

LOAD_S = float(os.environ.get("MODEL_LOAD_SECONDS", "20"))
SLOTS = int(os.environ.get("SLOTS", "2"))
PROMPT_MS = float(os.environ.get("PROMPT_MS_PER_TOKEN", "2"))
GEN_MS = float(os.environ.get("MS_PER_TOKEN", "40"))
MODEL = os.environ.get("MODEL", "lab-mimic")

app = FastAPI(title="model server (lab-mimic stand-in)")
slots = asyncio.Semaphore(SLOTS)   # async: every waiting request is counted, none holds a thread
loaded = threading.Event()
started = time.time()
REQS = Counter("model_requests_total", "Chat requests", ["status"])
RUNNING = Gauge("model_requests_running", "Requests being generated now")
WAITING = Gauge("model_requests_waiting", "Requests waiting for a free slot")
PROMPT_T = Counter("model_prompt_tokens_total", "Prompt tokens processed")
GEN_T = Counter("model_completion_tokens_total", "Tokens generated")
LAT = Histogram("model_request_duration_seconds", "Time from request to full answer", buckets=(0.25, 0.5, 1, 2, 4, 8, 16, 32, 64))
QUEUE = Histogram("model_queue_seconds", "Time spent waiting for a slot", buckets=(0.01, 0.1, 0.5, 1, 2, 4, 8, 16, 32))
Gauge("model_slots", "Parallel generation slots").set(SLOTS)

def load():   # a real server reads gigabytes of weights into memory here
    time.sleep(LOAD_S); loaded.set()
threading.Thread(target=load, daemon=True).start()

@app.get("/health")
async def health():
    if not loaded.is_set(): raise HTTPException(503, f"loading model ({time.time() - started:.0f} s of about {LOAD_S:.0f} s)")
    return {"status": "ok", "model": MODEL, "slots": SLOTS}

@app.get("/v1/models")
async def models(): return {"object": "list", "data": [{"id": MODEL, "object": "model", "owned_by": "lab (scripted stand-in)"}]}

@app.get("/metrics")
async def metrics(): return Response(generate_latest(), media_type=CONTENT_TYPE_LATEST)

def log(**fields):   # one JSON line per request: counts and timings, never the prompt or the answer
    print(json.dumps({"msg": "chat", "model": MODEL, **fields}), flush=True)

@app.post("/v1/chat/completions")
async def chat(body: dict, request: Request):
    team = request.headers.get("x-team", "unknown")
    if not loaded.is_set(): REQS.labels("503").inc(); raise HTTPException(503, "loading model")
    t0 = time.time(); WAITING.inc()
    async with slots:
        WAITING.dec(); queued = time.time() - t0; QUEUE.observe(queued); RUNNING.inc()
        try:
            out = mimic.chat(body)
            u = out["usage"]
            await asyncio.sleep((u["prompt_tokens"] * PROMPT_MS + u["completion_tokens"] * GEN_MS) / 1000)
            PROMPT_T.inc(u["prompt_tokens"]); GEN_T.inc(u["completion_tokens"])
            out["model"] = MODEL; REQS.labels("200").inc()
            log(team=team, prompt_tokens=u["prompt_tokens"], completion_tokens=u["completion_tokens"],
                queue_s=round(queued, 3), duration_s=round(time.time() - t0, 3))
            return out
        finally:
            RUNNING.dec(); LAT.observe(time.time() - t0)
