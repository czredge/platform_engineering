# P8-V5 · Serving AI Models on Kubernetes

Stage 8 · Internal Platforms and AI Workloads · Lesson 94 of 99

*Run a model server through the golden path. The policy gate refuses its unsigned image, liveness probes kill it while it loads, and six requests at once show its parallel slots. Uses a small scripted stand-in model, with where to get a real one.*

**Video:** this lesson's video is linked from chapter P8-V5 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Serve the model through the golden path, make it survive its own loading time, and measure its queue.

## Before you start

Skim P2-V14 (AI APIs) and P4-V8 (probes). The golden path from P8-V2. Time: about 90 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`model-deployment.yaml`](model-deployment.yaml)
- [`parallel.sh`](parallel.sh)
- [`real-model-llama-cpp.yaml`](real-model-llama-cpp.yaml)
- [`server/Dockerfile`](server/Dockerfile)
- [`server/mimic.py`](server/mimic.py)
- [`server/serve.py`](server/serve.py)

## Steps

1. Create the service through the golden path: `./new-service.sh models ml`
2. Change what a model server needs: image, port, `/health` probes, load time, and memory.
3. Get it through the gate the right way, by signing the image's digest with the pipeline's key.
4. Deploy without a startup probe first, and watch what happens in the events.
5. Add the startup probe, push, and time the load.
6. Send six requests at once with `./parallel.sh 6`, and explain the pattern.
7. If you have a real model, point a client at it with `MODEL_URL` and `MODEL`, and compare.

## You're done when

- [ ] Your model server passed the gate with a signed image.
- [ ] It loads without restarts, behind a startup probe sized to its load time.
- [ ] You've explained the timing of six requests at once.

## If it doesn't work

- **The pod restarts every 30 seconds while loading.** Liveness is killing it mid-load. Add a startup probe longer than the load time.
- **The gate refuses the image.** It isn't signed by the pipeline's key. Sign its digest, not a tag.

## About this kit

Run a model server as just another service on the platform: golden path, signed image, probes that respect loading time, memory sized to the model.

**The model here is lab-mimic, a small scripted stand-in** that speaks the same OpenAI-compatible API as Ollama, the llama.cpp server and LM Studio. It doesn't understand language.
`server/serve.py` wraps it so it behaves like a model server: it takes time to load (`/health` answers 503 until it's ready), has a fixed number of parallel slots, takes longer for longer answers, and exposes Prometheus metrics.

**To use a real model:** run Ollama, LM Studio, or the llama.cpp server with a GGUF model from huggingface.co (`real-model-llama-cpp.yaml` shows it on Kubernetes), then point clients at it with two settings: `MODEL_URL` (the base URL, ending in `/v1`) and `MODEL` (the model's name).

```bash
../p8v2/new-service.sh models ml          # the golden path, then merge the pull request
# in the new repo: image, port 8000, /health probes, memory; the gate wants the image signed
cosign sign --key cosign.key localhost:5000/model-server@sha256:...
bash ci/gate.sh && git commit -am "serve the model" && git push
./parallel.sh 6                               # six requests at once: watch the queue
```

- Liveness without a startup probe kills a model that's still loading. Add `startupProbe` with enough time for the weights to load.
- Each replica holds the whole model in memory. Scale on queue length or latency, not CPU.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
