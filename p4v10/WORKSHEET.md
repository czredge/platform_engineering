# Worksheet: package hello as a chart

1. **Lint and render.** Paste `helm lint` and the `kind:`, `image:` and `GREETING` lines of `helm template` for dev and for prod. What's different, and which file caused it?
2. **Install.** Install `hello-dev` and `hello-prod`. Paste `helm list -A` and both curl answers.
3. **Config change.** Change `greeting` in `values-dev.yaml` and `helm upgrade`. Did the pods restart by themselves? Which line in the template made that happen?
4. **Upgrade and fail.** Upgrade prod to 1.2, then to 1.3 with `--wait --timeout 60s`. Paste the error and `helm history`.
5. **Roll back.** `helm rollback hello-prod <good revision>`. Paste the history and `helm get values`.
6. **Fix the history.** Bump `appVersion` and `version` in `Chart.yaml` and upgrade again. What changed in `helm history`?

**Reflect:** what would you put in `values-prod.yaml` for one of your apps at work, and what should never be in a values file?
