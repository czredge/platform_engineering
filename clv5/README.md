# CL-V5 · Surviving a Region: DNS Health Checks and Failover

Module 1 · Cloud Platforms · Lesson 78 of 99

*A load balancer can't save you from losing a whole region. Use DNS health checks and failover routing, learn why TTLs slow you down, and plan how your data gets to the second region.*

**Video:** this lesson's video is linked from chapter CL-V5 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Write a failover plan for the shop across two regions.

## Before you start

Skim P1-V6 (DNS and TTLs) and P7-V5 (RPO and RTO). Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`dns-failover/main.tf`](dns-failover/main.tf)
- [`failover-plan-template.md`](failover-plan-template.md)
- [`try-it.md`](try-it.md)

## Steps

1. Fill in the plan: the primary and secondary regions, the health check (what it asks, how often, how many failures), and the TTL.
2. Add how data reaches the secondary, and your RTO and RPO.
3. Add how you'll test it, and how you'll fail back.
4. If you have a domain, apply the example with two regions; otherwise, read it, and the provider's tutorial.

## You're done when

- [ ] Your plan names both regions, the health check, and the TTL.
- [ ] It says how data gets to the second region, with recovery targets.
- [ ] It says how you'll test the failover, and how you'll fail back.

## About this kit

*The example code targets AWS with OpenTofu (or Terraform); run `tofu validate` in each example folder after `tofu init`.*

- `failover-plan-template.md`: the plan to fill in.
- `dns-failover/main.tf`: Route 53 failover: a health check on the primary (`/healthz`, every 30 seconds, 3 failures) and two CNAME records with a 60-second TTL. It needs a domain and the service in two regions.
- `try-it.md`: the steps, with and without a domain.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
