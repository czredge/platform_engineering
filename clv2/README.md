# CL-V2 · Regions, Availability Zones and Your Network

Module 1 · Cloud Platforms · Lesson 75 of 99

*Every cloud is built from regions and zones. Plan a private network with public and private subnets in two zones, see what really costs money, and build it as code.*

**Video:** this lesson's video is linked from chapter CL-V2 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Plan a two-zone network on paper, build it as code, and destroy it.

## Before you start

Skim P1-V6 (addresses, ports, and NAT) and P5-V5 (OpenTofu). Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`example.tfvars`](example.tfvars)
- [`main.tf`](main.tf)
- [`try-it.md`](try-it.md)

## Steps

1. Plan it on paper: the region, the address range, and four subnets in two zones.
2. Sign in as your daily user from CL-V1, not the owner, and apply the example:
```
tofu init
tofu apply -var-file=example.tfvars
```
3. Look at the subnets and route tables in the console. Which can reach the internet, and which can't?
4. Destroy it: `tofu destroy -var-file=example.tfvars`
5. Check billing the next day.

**Cost:** nothing, while the NAT gateway stays off.

## You're done when

- [ ] Your plan has a region, an address range, and four subnets in two zones.
- [ ] You can say which subnets reach the internet, and why.
- [ ] Everything is destroyed, and billing shows no charges the next day.

## If it doesn't work

- **The plan wants to create a NAT gateway.** Check that `create_nat_gateway` is `false` in your variables.

## About this kit

*The example code targets AWS with OpenTofu (or Terraform); run `tofu validate` in each example folder after `tofu init`.*

- `main.tf`: the network: a VPC, two public and two private subnets in two zones (ranges from `cidrsubnet()`), route tables, an internet gateway, and a NAT gateway only when `create_nat_gateway = true`. Every resource is tagged with an owner and a delete-by date.
- `example.tfvars`: the values to edit.
- `try-it.md`: the steps, from planning on paper to checking billing.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
