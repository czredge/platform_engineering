# CL-V3 · Who Can Talk to What: Security Groups and Network ACLs

Module 1 · Cloud Platforms · Lesson 76 of 99

*Decide who can talk to what before anything goes in your network. Stateful security groups, stateless network ACLs, and the load balancer to app to database chain every team uses.*

**Video:** this lesson's video is linked from chapter CL-V3 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Build the three-group chain, and prove the database can't be reached from the internet.

## Before you start

Skim P1-V6 (ports) and P1-V7 (firewalls). The network example from CL-V2. Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`access/main.tf`](access/main.tf)
- [`try-it.md`](try-it.md)

## Steps

1. Write the chain as a table: from, to, port, and why.
2. Apply the network example from CL-V2, then the access example on top of it.
3. In the console, read each group's rules, and check they name groups, not addresses.
4. Prove the database can't be reached from the internet, with the provider's reachability tool (on AWS, Reachability Analyzer) or by reading the rules by hand.
5. Destroy both examples.

**Cost:** security groups and ACLs are free. Reachability Analyzer charges per analysis.

## You're done when

- [ ] Your chain is written as a table, with a reason for each rule.
- [ ] You've shown that internet to database is blocked at every step.
- [ ] Both examples are destroyed.

## If it doesn't work

- **Connections through the ACL hang with no error.** The reply rule for ports 1024 to 65535 is missing.

## About this kit

*The example code targets AWS with OpenTofu (or Terraform); run `tofu validate` in each example folder after `tofu init`.*

- `access/main.tf`: three security groups chained by group, not address (load balancer → app on 8080 → database on 5432), each rule with a description; and a network ACL on the public subnets with a deny, an allow, and the rule for replies. It finds the CL-V2 network by its tags.
- `try-it.md`: the steps, the chain table, and how to prove the database is unreachable by hand or with Reachability Analyzer.

Set your tags once for every example in the module: `export TF_VAR_owner=your-name TF_VAR_delete_by=2026-12-31 TF_VAR_region=eu-west-1`.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
