# P7-V7 · Reducing Toil with Automation

Stage 7 · Reliability Engineering · Lesson 72 of 99

*Build a toil inventory with hours and risk, pick the worst item (backups run by hand, while the DR plan promises hourly), and turn it into a Kubernetes CronJob with retention, a deadline, and an alert on failure. Then test the failure path, and eliminate another task instead of automating it.*

**Video:** this lesson's video is linked from chapter P7-V7 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Pick one piece of toil, measure it, and remove it.

## Before you start

The backup scripts and `dr.env` from P7-V5, and Alertmanager from Stage 6. Time: about 90 minutes, including the video.

## Files

This folder holds:

- [`Dockerfile`](Dockerfile)
- [`WORKSHEET.md`](WORKSHEET.md)
- [`backup.sh`](backup.sh)
- [`shop-backup.yaml`](shop-backup.yaml)
- [`toil.md`](toil.md)

## Steps

1. List what you do by hand in `toil.md`, with how often, how long, hours a month, and risk.
2. For the top item, ask first whether you can eliminate it.
3. If you automate it, put it in Git and let the platform run it. For the backup, build the Secret from one env file, then show key names only:
```
kubectl -n shop create secret generic shop-backup --from-env-file=<(cat dr.env; echo "RESTIC_PASSWORD=$(cat restic.pass)")
kubectl -n shop get secret shop-backup -o jsonpath='{.data}' | jq 'keys'
```
4. Apply the CronJob, and run it once now: `kubectl -n shop create job --from=cronjob/shop-backup backup-now`
5. Break it on purpose, as the README shows, and check that a ticket arrives.
6. Write down the hours you got back.

## You're done when

- [ ] Your toil inventory has hours and risk for each task.
- [ ] Your top item is eliminated, or automated from Git.
- [ ] A forced failure reached someone as an alert.

## If it doesn't work

- **`error: from-env-file cannot be combined with from-file or from-literal`.** Put everything in one env file, built on the fly, as in step 3.
- **The job reports success, but a dump failed.** The script needs `set -o pipefail`, so a failed `pg_dump` fails the backup.

## About this kit

Pick the worst piece of toil from an inventory and remove it: here, backups run by hand become a CronJob that fails loudly.

```bash
# the image: pg_dump from the shop's Postgres image, plus restic
cp "$(command -v restic)" . && docker build -t localhost:5000/shop-backup:1 . && docker push localhost:5000/shop-backup:1
# credentials from dr.env (never committed); note: --from-env-file can't be combined with --from-file
cd ../dr && kubectl -n shop create secret generic shop-backup-restic \
  --from-env-file=<(sed -n 's/^export \(AWS_[A-Z_]*\|RESTIC_REPOSITORY\)=/\1=/p' dr.env; echo "password=$(cat ~/.config/restic/shop-backups.pass)")
kubectl apply -f shop-backup.yaml                       # set the image digest first
kubectl -n shop create job backup-now --from=cronjob/shop-backup && kubectl -n shop logs -f job/backup-now
```

- `toil.md`: the inventory: how often, minutes each, hours a month, risk, and the fix (eliminate, automate, self-service).
- `Dockerfile`, `backup.sh`: the job: `pipefail` so a failed dump fails the backup; retention; an alert to Alertmanager on any failure.
- `shop-backup.yaml`: the CronJob: hourly at minute 7, no overlaps, a deadline, history limits.

Test the failure path too: run a copy of the job pointed at a bucket it can't reach, and check the ticket arrives.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
