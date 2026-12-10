# P4-V1 · Building Better Container Images

Stage 4 · Containers and Kubernetes · Lesson 40 of 99

*A first-try container image is often huge, slow to rebuild, and running as root. Shrink one from 798 MB to 8 MB with a multi-stage build, fix the layer order, drop root, and scan the dependencies.*

**Video:** this lesson's video is linked from chapter P4-V1 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Shrink an image by at least half, take away root, and scan it.

## Before you start

Skim P2-V4 Containers, which introduced images and Dockerfiles. Docker on your lab VM. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`after/Dockerfile`](after/Dockerfile)
- [`after/go.mod`](after/go.mod)
- [`after/main.go`](after/main.go)
- [`before/Dockerfile`](before/Dockerfile)
- [`before/Dockerfile.better`](before/Dockerfile.better)
- [`before/app.py`](before/app.py)
- [`before/requirements.txt`](before/requirements.txt)

## Steps

1. **Build the first-try image** with the folder's first Dockerfile, and record its size, build time, and user:
```
time docker build -t hello:first -f <first Dockerfile> .
docker images hello
docker run --rm --entrypoint id hello:first
```
2. **Fix the layer order:** build the folder's better Python Dockerfile, change one line of `app.py`, and build again. In the second build's output, the `pip install` step should say `CACHED`.
3. **Build the multi-stage Go image**, and compare all three sizes with `docker images`.
4. **Check the user** without a shell: `docker inspect --format '{{.Config.User}}' <image>`
5. **Scan the dependencies,** then raise the Flask version in `requirements.txt` and scan again until the result is clean: `pip-audit -r requirements.txt`

#### Reference results (from the video's run; your sizes will differ)

| Image | Size | User | Note |
|---|---|---|---|
| First try (Python) | 798 MB | root (uid 0) | 41.5 s build |
| Better Python | 463 MB | non-root | Code change skips `pip install` |
| Multi-stage Go | 8.23 MB | 65532 | Built `FROM scratch` |

Scan: Flask 2.2.2, known vulnerabilities · 3.1.2, one · 3.1.3, none.

## You're done when

- [ ] You've recorded the size, build time, and user of all three images.
- [ ] A code-only change rebuilds without running `pip install`.
- [ ] Your final image is at most half the first one's size, and doesn't run as root.
- [ ] `pip-audit` reports no known vulnerabilities.

## If it doesn't work

- **`docker run <image> id` starts the web server.** The image has an `ENTRYPOINT`, so `id` went to the app as an argument. Use `docker inspect`, as in step 4.
- **`pip install` still runs after a code change.** `COPY . .` comes before the install. Copy `requirements.txt` and install first, then copy the code.
- **`pip-audit` isn't found.** Install it in a virtual environment: `python3 -m venv .venv && . .venv/bin/activate && pip install pip-audit`.
- **Your scan finds different vulnerabilities.** That's expected: vulnerability databases change every day. Keep upgrading until the scan is clean.

## About this kit

Needs Docker (or another OCI image builder) and Python for pip-audit (`pip install pip-audit`).

| Folder / file | What it is |
|---|---|
| `before/Dockerfile` | the first-try image: big, slow to rebuild, runs as root |
| `before/Dockerfile.better` | the same app: fewer packages, dependencies cached separately, non-root |
| `before/app.py`, `before/requirements.txt` | a 10-line Flask app; `flask==2.2.2` is old **on purpose** |
| `after/` | `hello` in Go, with a multi-stage `Dockerfile` that ships only the binary |
| `WORKSHEET.md` | the task, step by step |

```bash
cd before && docker build -t hello-py:before . && docker build -f Dockerfile.better -t hello-py:better .
cd ../after && docker build --build-arg VERSION=1.0 -t hello:1.0 .
docker images | grep hello
```

These files are examples for your practice lab. Read them before you run them, and adapt them to your setup.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
