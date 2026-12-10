# Worksheet: test, scan and build every change

1. **Tests.** Run `go test ./...`. Then move one handler back into `main()` and run again. What fails, and why?
2. **Workflow.** Push the repository with `ci.yml`. Paste the run summary: which jobs ran in parallel, and how long each took?
3. **Red test.** On a branch, change the `/healthz` response. Open a pull request. Paste the failing test output. Did `build` run?
4. **Red scan.** On another branch, add `RUN apt-get update && apt-get install -y git` to the build stage. Paste hadolint's findings. Fix them properly.
5. **Required checks.** In the repository settings, make `test` and `scan` required for `main`. Paste a screenshot or description of a blocked merge.

**Reflect:** which check would have caught the last production bug at your work? How fast would it run?
