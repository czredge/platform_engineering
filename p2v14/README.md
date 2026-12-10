# P2-V14 · AI APIs

Stage 2 · Automation and AI · Lesson 26 of 99

*Thousands of log lines, no time to read them. Use Python and an AI API to classify them automatically.*

**Video:** this lesson's video is linked from chapter P2-V14 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Use Python to classify synthetic log messages through an AI API.

## Before you start

Your lab VM. An API key is optional; everything except the real run works without one. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`classify_logs_api.py`](classify_logs_api.py)
- [`sample_logs.txt`](sample_logs.txt)

## Steps

1. Install the SDK: `python3 -m pip install --user anthropic`. On Ubuntu, use a virtual environment if pip refuses.
2. See the request without sending anything, and read the model, the system prompt, the numbered log lines, and the JSON schema:
```
python3 classify_logs_api.py sample_logs.txt --dry-run
```
3. Run it against the local fake API: `python3 classify_logs_api.py sample_logs.txt --mock`.
4. Force a 429 and a 529 with the mock's error option, and confirm the exit code isn't zero: `echo $?`.
5. With an API key and approval only: `export ANTHROPIC_API_KEY=...`, then run it for real. Record the tokens and the estimated cost. Set the price constants from the provider's current pricing page first.
6. Label the lines yourself, and note every label you disagree with, and why.

## You're done when

- [ ] You've read a dry-run request, and run the mock.
- [ ] Forced errors give a non-zero exit code.
- [ ] If you ran it for real: tokens, cost, and your disagreements are recorded.

## If it doesn't work

- **`401 authentication_error`.** The key is wrong or missing. Check the variable with `echo ${ANTHROPIC_API_KEY:0:7}`, which shows only the start.
- **Labels come back in odd capitals.** The script lowercases them before checking, because the documentation warns this can happen.

## About this kit

### Options

```
python3 classify_logs_api.py LOGFILE [--dry-run] [--mock] [--mock-error {429,529}]
```

| Option | What it does |
| --- | --- |
| `--dry-run` | Print the request (model, system prompt, numbered lines, JSON schema) and send nothing |
| `--mock` | Send it to a local fake API that labels lines with simple rules. No key, no cost |
| `--mock-error 429` or `529` | Make the fake API return that error, to practice error handling. Exits 1 |

Environment variables: `ANTHROPIC_API_KEY` (needed only for a real run), `CLAUDE_MODEL` (default `claude-haiku-5-5`), and `PRICE_IN_PER_MTOK` / `PRICE_OUT_PER_MTOK` for the cost estimate. Set the prices from the provider's current pricing page. The script refuses more than 50 lines per run, as a cost guard.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
