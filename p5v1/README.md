# P5-V1 · Designing a Delivery Pipeline

Stage 5 · Delivery: CI/CD and GitOps · Lesson 51 of 99

*A pipeline is a promise that every change gets the same checks. Write one in GitHub Actions that tests, scans, and builds on every pull request, then watch it stop a broken test and a sloppy Dockerfile before they ship.*

**Video:** this lesson's video is linked from chapter P5-V1 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Build a GitHub Actions pipeline that tests, scans, and builds the lab app on every pull request.

## Before you start

Skim P2-V5, which introduced CI/CD. Your `hello` source code in a GitHub repository. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`.github/workflows/ci.yml`](.github/workflows/ci.yml)
- [`Dockerfile`](Dockerfile)
- [`WORKSHEET.md`](WORKSHEET.md)
- [`go.mod`](go.mod)
- [`main.go`](main.go)
- [`main_test.go`](main_test.go)

## Steps

1. Add tests for two endpoints of `hello`, and run them locally: `go test ./...`
2. Copy the folder's `ci.yml` to `.github/workflows/ci.yml` in your own repository. On GitHub's runners, keep the setup steps for Go, hadolint, and gitleaks that the README lists. Push it.
3. Open a pull request that changes the health response. Show that `test` fails and `build` never runs.
4. Open one that adds an unpinned `apt-get install` to the Dockerfile. Find the hadolint rule in the `scan` log.
5. In **Settings → Branches**, require the `test` and `scan` checks before merging.
6. Optional: run the workflow locally with act, as the README shows.

## You're done when

- [ ] A passing run shows `test` and `scan` in parallel, then `build`.
- [ ] A broken test and a broken Dockerfile each stopped the build.
- [ ] Both checks are required before merging.

## If it doesn't work

- **The tests can't reach your handlers.** Handlers registered inside `main` never run in tests. Move them into a function tests can call.
- **`hadolint` or `gitleaks` isn't found on GitHub's runner.** Add their install steps, or use their published actions.

## About this kit

The `hello` app with tests, and a GitHub Actions workflow that tests, scans and builds it on every pull request.

| File | What it is |
|---|---|
| `main.go`, `main_test.go`, `go.mod` | hello, with handlers in `routes()` so tests can reach them |
| `Dockerfile` | the multi-stage build from the images lesson |
| `.github/workflows/ci.yml` | jobs `test` and `scan` in parallel, then `build` |
| `WORKSHEET.md` | the task, step by step |

Push these files to a new GitHub repository, then open pull requests. To run the workflow on your own machine first, use
[act](https://github.com/nektos/act): `act pull_request` (or `act pull_request -P ubuntu-latest=-self-hosted` to use your machine's tools).
On GitHub, add a `actions/setup-go` step and install hadolint and gitleaks (or use their published actions).
These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
