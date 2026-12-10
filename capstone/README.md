# Capstone: Build and Run a Production Platform

Professional Capstone · Lesson 99 of 99

*A team needs a new service live before the holiday sale, and leadership asks whether the platform can do it without heroics. Take it from the golden path to production: its own data and network path, a tested and signed build deployed from Git, an SLO, backups with a timed restore drill, a game day, cost, and a handover. Two real mistakes are kept in. Then prove every line on the live system.*

**Video:** this lesson's video is linked from chapter Capstone of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Take a new service from nothing to production on your platform, and prove every line of the brief on the live system.

## Before you start

Everything from Stages 1 to 8 and both modules. The scoring rubric is in P1-V12. Time: about 40 to 60 hours.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`brief.md`](brief.md)
- [`catalog-info.yaml`](catalog-info.yaml)
- [`check_capstone.sh`](check_capstone.sh)
- [`db-setup.sh`](db-setup.sh)
- [`handover.md`](handover.md)
- [`probe.sh`](probe.sh)
- [`restore-drill.sh`](restore-drill.sh)
- [`reviews-app/Dockerfile`](reviews-app/Dockerfile)
- [`reviews-app/reviews.py`](reviews-app/reviews.py)
- [`reviews-app/telemetry.py`](reviews-app/telemetry.py)
- [`reviews-app/test_reviews.py`](reviews-app/test_reviews.py)
- [`reviews-deployment.yaml`](reviews-deployment.yaml)
- [`runbook.md`](runbook.md)
- [`smoke.sh`](smoke.sh)

## Steps

1. Write down what production means, as lines you can check, and run your platform's acceptance checks first.
2. Create the service through the golden path.
3. Give it its own data, with no secret in Git, and a reviewed network exception.
4. Build, test, sign, and deploy it from Git, with a smoke test after every deploy.
5. Add an SLO with a burn-rate alert, and a runbook.
6. Add it to the backups, and run a timed restore drill.
7. Run a game day before launch.
8. Set its requests from a number you've checked two ways, and find its line on the cost view.
9. Hand it over, with the risks said plainly, each with an owner and a date.
10. Run the checks until every line passes: `./check_capstone.sh`

## You're done when

- [ ] Every line of your brief has a check against the live system, and every check passes.
- [ ] Your restore drill and game day are recorded, with times.
- [ ] Your handover note lists the risks, each with an owner and a date.

## If it doesn't work

- **Unit tests pass but the first real request fails.** The tests don't touch the real database. Add a smoke test that writes and reads through the gateway.
- **A memory figure doesn't match `kubectl top`.** Check how the number was computed before acting on it. Averaging per pod and then summing counts replaced pods twice.

## About this kit

From a brief ("can the platform take a new service to production without heroics?") to `reviews` live, observed, recoverable, paid for and handed over. `check_capstone.sh` checks every line of the brief against the live system.

```bash
../p7v8/verify-stage7.sh; ../p8v9/verify-stage8.sh                 # the platform's readiness before you start
../p8v2/new-service.sh reviews shop                      # golden path; review and merge the pull request
./db-setup.sh reviews                            # its own database and role; the connection string only as a Secret
# the shop's network policy (P8-V3, network.yaml): allow the reviews namespace to reach postgres:5432 (a reviewed exception)
cd reviews-app && docker build -t localhost:5000/reviews:2 . && docker push ...   # tests run in the image; sign by digest
# in the reviews repo: image, envFrom the Secret, scrape on; gate; push; then:
./smoke.sh                                     # write a review, read it back through the gateway
./restore-drill.sh reviews                       # newest backup into a scratch database, compared, timed, recorded
./probe.sh 60 read & ./probe.sh 60 write & # game day: delete a reviews pod, then postgres-0
./check_capstone.sh                              # 8 checks: shipped, safe, no secrets, observed, recoverable, works, paid, handed over
```

- `reviews-app/`: the service (Flask on the shop's base image, the shop's telemetry: JSON logs, /metrics, /healthz; /ready checks the database).
- `runbook.md`, `handover.md`, `catalog-info.yaml`: what the shop team takes over, including accepted risks with owners.
- The SLO alert (`ReviewsErrorBudgetFastBurn`, 99.5%, multi-window burn rate) is added to the Prometheus chart values like the other SLO alerts.
- The backup CronJob gets `DATABASES="postgres analytics reviews"` in `p7v7/shop-backup.yaml` (not only with `kubectl set env`, or the next apply removes it).

**Found along the way** (kept in the video): unit tests passed but reading reviews failed (the database is SQL_ASCII, so text came back as bytes) until the app set `client_encoding="utf8"` and a smoke test was added; the first memory right-sizing used a number that counted replaced pods twice, corrected from `kubectl top` and fixed in `cost.py`.

All people and data are fictional. Secrets live outside Git: `p7v5/dr.env`, the restic password file, the cosign password file and the `reviews-db` Secret.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
