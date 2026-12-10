# P5-V5 · Infrastructure as Code at Team Scale

Stage 5 · Delivery: CI/CD and GitOps · Lesson 55 of 99

*Copy-pasted OpenTofu code, with its state on one laptop, works until the team grows. Refactor it into a module without destroying anything, share the state with a lock, and put every plan in the pull request.*

**Video:** this lesson's video is linked from chapter P5-V5 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Refactor lab infrastructure into a module, with state in an S3-compatible bucket and a plan posted to the pull request.

## Before you start

Skim P2-V7, which introduced plan, apply, and state. OpenTofu, your cluster, and the object store from P3-V6. Time: about 90 minutes, including the video.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`before/main.tf`](before/main.tf)
- [`object-store-s3.json`](object-store-s3.json)
- [`platform-infra/.github/workflows/apply.yml`](platform-infra/.github/workflows/apply.yml)
- [`platform-infra/.github/workflows/plan.yml`](platform-infra/.github/workflows/plan.yml)
- [`platform-infra/.gitignore`](platform-infra/.gitignore)
- [`platform-infra/backend.tf`](platform-infra/backend.tf)
- [`platform-infra/main.tf`](platform-infra/main.tf)
- [`platform-infra/modules/team-namespace/main.tf`](platform-infra/modules/team-namespace/main.tf)
- [`platform-infra/moved.tf`](platform-infra/moved.tf)
- [`platform-infra/versions.tf`](platform-infra/versions.tf)

## Steps

1. Apply the copied version in `before/`, then switch to the module version, and plan. Read the destroys carefully:
```
tofu init && tofu plan
```
2. Add `moved` blocks until the plan shows `0 to add, 0 to change, 0 to destroy`. Apply.
3. Create a `tofu-state` bucket with a key limited to it, add the backend config with `use_lockfile = true`, and migrate: `tofu init -migrate-state`
4. Prove the lock: start an apply in one terminal and leave it at the prompt; run apply in a second terminal, and record the lock error.
5. Add the folder's workflow to your repository, open a pull request that adds a team, and check the plan appears as a comment.
6. Raise a quota by hand with `kubectl`, then catch it: `tofu plan -detailed-exitcode; echo "exit=$?"`

## You're done when

- [ ] The module refactor applied with nothing destroyed.
- [ ] State lives in the bucket, and a second apply was refused by the lock.
- [ ] A pull request shows its plan, and a nightly-style plan catches a hand-made change with exit code 2.

## If it doesn't work

- **`No valid credential sources found`.** OpenTofu can't find the bucket's key. Use an `AWS_PROFILE` with the key, as the README shows.
- **The plan in CI hides failures.** Redirecting to a file and then running `tail` returns `tail`'s exit code. Use a pipe in a shell that fails on errors.

## About this kit

Builds on the Kubernetes labs. OpenTofu manages team namespaces and quotas on the lab cluster; the state lives in an S3-compatible bucket.

| Folder / file | What it is |
|---|---|
| `before/main.tf` | the starting point: one block per team, copied and pasted, state on one laptop |
| `platform-infra/modules/team-namespace/` | the module: one team's namespace and quota, the same shape every time |
| `platform-infra/main.tf` | one line per team (`for_each` over a map) |
| `platform-infra/moved.tf` | tells OpenTofu the resources moved into the module, so nothing is destroyed |
| `platform-infra/backend.tf` | shared state in an S3-compatible bucket, with `use_lockfile` |
| `platform-infra/.github/workflows/plan.yml` | on every pull request: fmt, validate, plan, post the plan as a comment |
| `platform-infra/.github/workflows/apply.yml` | after merge: apply from one place, one at a time |
| `object-store-s3.json` | example access keys for a SeaweedFS S3 gateway: one key limited to the state bucket |
| `WORKSHEET.md` | the task, step by step |

Any S3-compatible store works for the state (MinIO, SeaweedFS, Ceph, or a cloud bucket). Edit the endpoint in `backend.tf`.

```bash
cd platform-infra
export AWS_PROFILE=tofu-state          # a profile in ~/.aws/credentials with the state bucket's key
tofu init                               # or: tofu init -migrate-state, to move existing local state
tofu plan                               # with the moved blocks: 0 to add, 0 to change, 0 to destroy
tofu plan -detailed-exitcode            # exit 2 = the cluster differs from the code (drift)
```

These are examples for your practice lab: read them before you run them.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
