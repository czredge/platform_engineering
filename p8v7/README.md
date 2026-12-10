# P8-V7 · Observing AI Services

Stage 8 · Internal Platforms and AI Workloads · Lesson 96 of 99

*Load a model server under and over its capacity, and read its signals: time to answer, time waiting for a slot, busy slots, tokens per second, and tokens per team. Overload hides the server's own metrics; fix it, measure again, and alert before users wait. Uses a small scripted stand-in model.*

**Video:** this lesson's video is linked from chapter P8-V7 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Find the model server's capacity from its own signals, and alert before users wait.

## Before you start

Skim P6-V1 (the four signals), P2-V18 (evaluating AI results), and P7-V2 (load testing with k6). The model server from P8-V5. Time: about 90 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`ai-alerts.yaml`](ai-alerts.yaml)
- [`ai-load.js`](ai-load.js)
- [`ai-signals.sh`](ai-signals.sh)
- [`serve.py`](serve.py)

## Steps

1. Add the per-request log line, with counts and no content, and deploy it through the gate.
2. Run it under capacity, `k6 run -e RATE=1 -e DURATION=4m ai-load.js`, read `./ai-signals.sh`, and estimate the capacity from busy slots.
3. Push past it with `k6 run -e RATE=3 -e DURATION=4m ai-load.js`, and note which signals moved and which stayed flat.
4. Check that the metrics themselves survived the overload: count failed scrapes.
5. Add the queue-wait alert, and watch it fire under overload.
6. Count tokens per team from the logs.
7. If you have a real model, do the same against it.

## You're done when

- [ ] You've estimated capacity from busy slots, and confirmed it under overload.
- [ ] You've checked for failed scrapes, and your metrics stay up under overload.
- [ ] A queue-wait alert fired, and you've counted tokens per team.

## If it doesn't work

- **The server looks idle while users wait.** The metrics may be missing, not low. Check `up` for the model server, and keep metrics off the request workers.

## About this kit

Measure what matters for a model server: answers per second, time to answer, time waiting for a slot, busy slots, tokens, and tokens per team.

**The model is lab-mimic, a small scripted stand-in.** `serve.py` makes it behave like a model server (slots, per-token time, metrics). For a real model: Ollama, LM Studio, or the llama.cpp server with a GGUF model from huggingface.co (llama.cpp's `--metrics` and vLLM expose similar Prometheus metrics), and point clients at it with `MODEL_URL` and `MODEL`.

```bash
k6 run -e RATE=1 -e DURATION=4m ai-load.js     # under capacity
./ai-signals.sh
k6 run -e RATE=3 -e DURATION=4m ai-load.js     # over capacity: the queue grows
./ai-signals.sh
# tokens per team, from the server's log line (counts only, never prompts)
logcli query --since=10m -o raw '{k8s_namespace_name="models"} | json | msg="chat"' | jq -rs 'group_by(.team) | ...'
```

What the video found: with a thread per request, an overloaded server couldn't answer its own `/metrics`, so scrapes failed and the numbers looked calm. Keep `/metrics` and `/health` off the request workers, and alert on `up == 0` for model servers too.
Busy slots are computed from counters (time generating per second), not from a gauge that a scrape every 30 seconds can miss.
Metrics can't tell you whether answers are right: sample answers and evaluate them separately.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
