# CL-V1 · Your Cloud Account and IAM, Done Right

Module 1 · Cloud Platforms · Lesson 74 of 99

*Before you build anything in the cloud, lock the front door. Secure the root user, set a budget alert, and give people and programs only the access they need, on AWS, Azure, Google Cloud, and Alibaba Cloud.*

**Video:** this lesson's video is linked from chapter CL-V1 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Set up one cloud account, safely.

## Before you start

Skim P1-V8 Identity Fundamentals and P1-V10 Cloud Fundamentals. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`cloud-building-blocks.md`](cloud-building-blocks.md)
- [`example-policy.json`](example-policy.json)
- [`try-it.md`](try-it.md)

## Steps

1. Open a free account with one provider.
2. Turn on MFA for the owner.
3. Create a $10 budget alert, sent to your email at 80 and 100 percent.
4. Create an admin group, and your daily user, through single sign-on.
5. Confirm the root user has no access keys.
6. Write down which identity you'll use every day, and where the root credentials are kept.

**Cost:** none, if you only do these steps.

## You're done when

- [ ] The owner has MFA, and no access keys.
- [ ] A budget alert is set.
- [ ] You sign in every day as a single sign-on user in an admin group.

## If it doesn't work

- **The console menus don't match.** Consoles change often. Use the provider's search box, or the current steps in `try-it.md`.

## About this kit

- `try-it.md`: the six steps on AWS, Azure, Google Cloud and Alibaba Cloud, with links to each free offer and pricing calculator.
- `example-policy.json`: the policy from the lesson: read-only access to one bucket.
- `cloud-building-blocks.md`: what each lesson in this module builds, and which parts charge money.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
