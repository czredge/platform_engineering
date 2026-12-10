# P7-V5 · Backup and Disaster Recovery for Clusters

Stage 7 · Reliability Engineering · Lesson 70 of 99

*Set RPO and RTO targets, back up the shop's databases to S3 with an encrypted restic repository and a backup-only key, then delete the whole namespace, restore it, and check the counts and the time against the targets. With the Velero commands that do the same for whole namespaces.*

**Video:** this lesson's video is linked from chapter P7-V5 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Back up the shop, delete its namespace, restore it, and time the restore against your RTO.

## Before you start

Skim P1-V5, which introduced backups, RPO, and RTO. The shop, and the object store from P3-V6. Time: about 90 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`backup.sh`](backup.sh)
- [`counts.sh`](counts.sh)
- [`dr-plan.md`](dr-plan.md)
- [`dr.env.example`](dr.env.example)
- [`restore.sh`](restore.sh)
- [`velero.md`](velero.md)

You create these as you work through the steps: `dr.env`.

## Steps

1. Write the targets in the folder's DR plan, with a reason for each.
2. Create a `shop-backups` bucket and a key that can only reach it. Fill in `dr.env` from the example, keep the restic password outside the cluster, and never commit either. Then `restic init`, and show the key is denied on another bucket.
3. Record the counts, back up, and check the repository:
```
./counts.sh > before.txt
./backup.sh && restic snapshots && restic check
```
4. In the lab only, delete the namespace, and start the clock: `kubectl delete namespace shop; date -u`
5. Restore, count again, and compare: `./restore.sh && ./counts.sh > after.txt && diff before.txt after.txt`
6. Find the orders lost between the backup and the delete in the logs, and write down what was lost and how long the restore took, against your targets.
7. If you can run Velero, do the same drill with the commands in `velero.md`.

## You're done when

- [ ] Your targets are written down, with a reason for each.
- [ ] You've restored a deleted namespace, and timed it against your RTO.
- [ ] You've written what was lost, against your RPO.

## If it doesn't work

- **The backup key works on other buckets.** Its policy is too broad. Limit it to the backup bucket, and test again.
- **The restore runs but data is missing.** Check which snapshot was restored, and compare counts and the newest row with your "before" file.

## About this kit

Back up the shop, delete its namespace, restore it, and time the restore against your targets.

```bash
cp dr.env.example dr.env && chmod 600 dr.env     # a key that can only touch the backup bucket
head -c 32 /dev/urandom | base64 > ~/.config/restic/shop-backups.pass   # keep a copy outside the cluster
. ./dr.env && restic init
./counts.sh && ./backup.sh                       # evidence before, then the backup
kubectl delete namespace shop                    # the disaster (lab only!)
./restore.sh && ./counts.sh                      # restore, timed, then the evidence after
```

- `dr-plan.md`: RPO and RTO targets, what is and isn't backed up, and how it's proven.
- `backup.sh` / `restore.sh`: restic stand-in: `pg_dump` streamed into an encrypted restic repository in S3; configuration comes back from Git.
- `counts.sh`: row counts and the newest order, before and after.
- `velero.md`: the same plan with Velero, for a cluster that can pull its images.

**About the stand-in:** the lab can't pull Velero's images, so this lab uses restic directly. Velero does the same job for whole namespaces, including Kubernetes objects and volumes (its file-system backup uses Kopia). If your cluster can pull images, run `velero.md` instead and do the same drill: delete the namespace, restore, count, time it.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
