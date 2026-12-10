# P4-V11 · Stage 4 Project: Run an App on Kubernetes

Stage 4 · Containers and Kubernetes · Lesson 50 of 99

*Put the whole stage together: an app and its database on Kubernetes, with HTTPS, probes, limits, and autoscaling. An acceptance script found two real problems, including one failed request in forty during an update.*

**Video:** this lesson's video is linked from chapter P4-V11 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Run a web app and its database on Kubernetes with HTTPS, probes, limits, and autoscaling, and prove it with an acceptance script.

## Before you start

Your labs from P4-V1 to P4-V10. Time: about 10 to 15 hours.

## Files

This folder holds:

- [`stage4-project-brief.md`](stage4-project-brief.md)
- [`verify-stage4.sh`](verify-stage4.sh)

## Steps

1. Build the six requirements, packaged as one chart, with values files in Git.
2. Run the acceptance script, and fix every FAIL, including the ones in your checks.
3. Run it several times: timing problems don't always show on the first try.
4. Run the P4-V9 load test against your release, and keep the HPA readings and k6 summary.
5. Break an upgrade with `--wait`, and roll it back with `helm rollback`.
6. Write the design notes, and a README a teammate can follow to install it in a new namespace.

#### Deliverables

| Deliverable | What it contains |
|---|---|
| Chart in Git | The chart and its values files, no secrets |
| Acceptance output | A full passing run, and the runs that failed, with fixes |
| Scaling evidence | HPA readings over time and the k6 summary |
| Upgrade evidence | The failed upgrade, the rollback, and `helm history` |
| Design notes | Why these limits, why this storage, what's still risky |

## You're done when

- [ ] The acceptance script passes 10 of 10, more than once.
- [ ] Every container has a memory limit backed by a measurement.
- [ ] A teammate installed it into a new namespace from your README alone.

## If it doesn't work

- **One request in forty fails during a restart.** Add a `preStop` pause, and make the app finish in-flight requests on SIGTERM.
- **A check fails but the system looks fine.** Run the check by hand. Exported functions, quoting, and timeouts are common bugs in the checks themselves.

## About this kit

| File | What it is |
|---|---|
| `stage4-project-brief.md` | the scenario, requirements, deliverables and how it is judged |
| `verify-stage4.sh` | acceptance checks (edit `NS`, `APP`, `DB`, `HOST`, `CA` at the top, or set them as environment variables) |

Use this stage's lab kits as building blocks. The script restarts the database pod and the app once, so run it in your lab, not in production.
These files are examples for your practice lab. Read them before you run them, and adapt them to your setup.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
