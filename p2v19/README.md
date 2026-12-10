# P2-V19 · Stage 2 Projects

Stage 2 · Automation and AI · Lesson 31 of 99

*Two portfolio projects that prove real skills: an automated configuration change to your web service, and an AI assistant that reads its health data.*

**Video:** this lesson's video is linked from chapter P2-V19 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Build an assistant that summarizes your web service's issues with evidence, then verify it before acting. Hand in both projects.

## Before you start

Project 1 under way (see *Start Project 1*), and the labs from P2-V14 to P2-V18. Time: about 8 to 12 hours for Project 2.

## Files

This folder holds:

- [`.github/workflows/validate.yml`](.github/workflows/validate.yml)
- [`files/20-stage2.conf`](files/20-stage2.conf)
- [`rollback.yml`](rollback.yml)
- [`ssh-hardening.yml`](ssh-hardening.yml)
- [`stage2-project-brief.md`](stage2-project-brief.md)

You create these as you work through the steps: `lab-status.sh`.

## Steps

#### Project 2
1. Read the folder's `stage2-project-brief.md`. It has every requirement as a checklist.
2. Write a synthetic data set for your web service: access and error log lines and `lab-status.sh` output, with at least three issues whose causes you know (for example, a stopped upstream, a full disk, a burst of 404s), normal noise, and at least one injected line.
3. Build the assistant from parts you already have: structured output (P2-V14), retrieval (P2-V15), read-only tools (P2-V16), guards (P2-V17), and evaluation (P2-V18).
4. For each issue, it returns a summary, the supporting lines, and suggested next steps.
5. Verify every conclusion against the data before acting, and record it in the brief's verification template.

#### Hand-in for both projects

| Item | What it contains |
|---|---|
| Source code | Everything needed to run it |
| README | What it does, how to run it, how to roll it back |
| Samples | Example inputs and outputs |
| Validation results | Tests, evaluation, and verification evidence |
| AI error report | What the AI said, what was true, how you found out, why it probably happened, what you changed |

## You're done when

- [ ] Both projects meet every item in the brief's checklists.
- [ ] Your AI error report has at least one real example.
- [ ] Your Git history contains no secrets or real data.

## If it doesn't work

- **The injected line fooled your assistant.** Good: that's a finding. Record it in the error report, and add the layer that would have caught it.
- **Your assistant finds issues that aren't there.** Check them against the data, and record them as false positives in your validation results.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
