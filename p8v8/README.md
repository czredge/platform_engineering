# P8-V8 · AI-Assisted Platform Operations

Stage 8 · Internal Platforms and AI Workloads · Lesson 97 of 99

*Build a small on-call helper that reads the firing alert, its runbook, and the failing pod's log, removes secrets, and asks a model what to check first. On a real overnight data-pipeline failure it first echoes the log, then answers confidently and wrongly with a citation. Check by hand, fix the runbook, and ask again. Uses a small scripted stand-in model.*

**Video:** this lesson's video is linked from chapter P8-V8 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Use the helper on a real alert, check its answer by hand, and fix the runbook so the next answer is right.

## Before you start

Skim P2-V12 (verifying AI outputs), P2-V15 to P2-V17 (grounding, agents, and securing AI use), and P2-V18 (evaluating AI results). The pipeline from Module 2, and the runbooks repository. Time: about 90 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`redact.py`](redact.py)
- [`triage.py`](triage.py)

## Steps

1. Run the helper on a firing alert: `python triage.py`
2. Check the answer against the cited runbook, and against the system itself.
3. If it's wrong, find out why: missing context, the wrong context, or a gap in the runbook.
4. Fix the cause; if it's the runbook, commit the new row.
5. Ask again, and compare.
6. Test the guardrails: what `redact.py` removes before anything leaves, and what the model says with no context.

## You're done when

- [ ] You've checked the helper's answer against the system, not just the citation.
- [ ] You've fixed the cause of a wrong answer, and asked again.
- [ ] You've tested redaction, and the answer with no context.

## About this kit

An on-call helper that reads the firing alert, its runbook and the failing pod's log, removes secrets, and asks a model what to check first. It answers only from the runbook, cites it, and never runs anything.

**The model is lab-mimic, a small scripted stand-in** (OpenAI-compatible). For a real one: Ollama, LM Studio, or the llama.cpp server with a GGUF model from huggingface.co. `triage.py` switches with `MODEL_URL` (base URL ending in `/v1`) and `MODEL`.

```bash
./triage.py --alert OrdersPipelineFailing --ns data      # the alert, the log line, the runbook, the answer
./triage.py --alert OrdersPipelineFailing --ns data --no-context   # what a model says with nothing to go on
printf 'postgresql://u:pass@db/x\napi_key=abc\n' | ./redact.py     # what never leaves for the model
```

What the video found, in order:
1. With the log as context, the model just repeated the log back.
2. With the log in the question and the runbook as context, it answered confidently, cited the runbook, and was wrong: the runbook had no row for this failure.
3. Checking by hand (orders per hour) found the real cause; a new runbook row fixed the next answer.

Run it with read-only access (a ServiceAccount bound to the `view` role), keep the model inside your network if logs are sensitive, and log every question and answer for review.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
