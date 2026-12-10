# P3-V8 · Stage 3 Project: Production-Ready Service on a VM

Stage 3 · Linux and Networking for Production · Lesson 39 of 99

*Put everything together, systemd, a reverse proxy, DNS, TLS, storage, and secrets, on one VM. Then prove it with an acceptance script, before and after a reboot. The reboot found a real problem.*

**Video:** this lesson's video is linked from chapter P3-V8 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Deploy a two-instance web app behind nginx, with HTTPS, a DNS name, and managed secrets, and prove it survives failure and a reboot.

## Before you start

Your labs from P3-V1 to P3-V7. Time: about 8 to 12 hours.

## Files

This folder holds:

- [`RUNBOOK-template.md`](RUNBOOK-template.md)
- [`stage3-project-brief.md`](stage3-project-brief.md)
- [`verify-stage3.sh`](verify-stage3.sh)

## Steps

1. Build the six requirements using this stage's lesson folders, and keep every config and script in Git.
2. Run the acceptance script until everything passes. When a check fails, read its evidence first: is it the system, or the check?
3. Reboot (`sudo reboot`), run the script again, and fix whatever fails. Expect something to.
4. Write the runbook from the template: what each check means, and what to do when it fails.
5. Ask someone else to fix a failing check using only your runbook. Note every question they ask, and fix the runbook.

#### Deliverables

| Deliverable | What it contains |
|---|---|
| Architecture diagram | Instances, nginx, DNS, TLS, the data volume, object storage, and the timers |
| Git repository | Configs and scripts, no secrets, with a README |
| Acceptance output | A full run after a reboot |
| Failure evidence | Ten HTTPS requests succeeding with one instance stopped |
| Runbook | One section per check: meaning, likely causes, fix, and verification |

## You're done when

- [ ] The acceptance script passes after an instance failure and after a reboot.
- [ ] Your repository is free of secrets, or leaked ones are rotated.
- [ ] A peer fixed a failing check using only your runbook.

## If it doesn't work

- **A check passes but you don't trust it.** Make it fail on purpose. If it can't fail, it isn't checking anything.
- **The data volume is missing after a reboot.** Add an `/etc/fstab` line with `nofail`, as above, and test with another reboot.

## About this kit

| File | What it is |
|---|---|
| `stage3-project-brief.md` | the scenario, requirements, deliverables and how it is judged |
| `verify-stage3.sh` | acceptance checks: PASS/FAIL with evidence (edit the settings at the top for your build) |
| `RUNBOOK-template.md` | a runbook skeleton to fill in |

Use the lab kits from this stage's lessons for the building blocks. Run `./verify-stage3.sh` before and after a reboot.
These files are examples for your practice lab. Read them before you run them, and adapt them to your setup.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
