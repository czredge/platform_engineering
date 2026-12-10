# CL-V7 · Managed Databases and Object Storage

Module 1 · Cloud Platforms · Lesson 80 of 99

*Hand the heavy database work to the cloud, but not all of it. Standbys in a second zone, backups you can restore to any second, private access with no stored password, and buckets that stay private.*

**Video:** this lesson's video is linked from chapter CL-V7 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Restore a managed database to a point just before a delete, and time it.

## Before you start

Skim P3-V6 (object storage) and P7-V5 (backups and recovery targets). Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`database.tf`](database.tf)
- [`storage.tf`](storage.tf)
- [`try-it.md`](try-it.md)

## Steps

1. Apply the data example, or create the smallest PostgreSQL your free offer covers in the console.
2. Add a few rows, and note the time.
3. Wait a few minutes, then delete a row.
4. Restore to a point just before the delete, as a new database.
5. Check the row is back, and time the restore.
6. Compare that with your recovery targets.
7. Delete both databases and the bucket.

**Cost:** check which database size your free offer covers; delete the same day.

## You're done when

- [ ] The deleted row is back in the restored database.
- [ ] You've timed the restore, and compared it with your targets.
- [ ] Both databases and the bucket are deleted.

## If it doesn't work

- **The restore option shows no recent times.** Automated backups may not be on, or the first snapshot hasn't finished. Check the retention setting.

## About this kit

*The example code targets AWS with OpenTofu (or Terraform); run `tofu validate` in each example folder after `tofu init`.*

- `database.tf`: a private, encrypted PostgreSQL with a generated password in Secrets Manager, 7 days of backups, and an optional standby.
- `storage.tf`: a private, encrypted, versioned bucket, with old versions removed after 30 days.
- `try-it.md`: the point-in-time restore, step by step, with timing.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
