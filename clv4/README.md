# CL-V4 · Load Balancing Across Availability Zones

Module 1 · Cloud Platforms · Lesson 77 of 99

*Two zones only help if users are spread across both. Put a load balancer in front of one server per zone, learn what health checks can't see, and serve HTTPS with a managed certificate.*

**Video:** this lesson's video is linked from chapter CL-V4 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Put a load balancer in front of one server in each zone, and watch it route around a failure.

## Before you start

Skim P4-V6 (Ingress) and P4-V8 (probes). The network and access examples from CL-V2 and CL-V3. Time: about 75 minutes, including the video.

## Files

This folder holds:

- [`load-balancer/main.tf`](load-balancer/main.tf)
- [`try-it.md`](try-it.md)

## Steps

1. Apply the network and access examples, then this one.
2. Open the load balancer's URL, and refresh: both servers answer.
3. Stop one server. Watch its target turn unhealthy, while the site keeps answering.
4. Destroy everything the same day.

**Cost:** load balancers charge by the hour; small instances may be covered by your free offer.

## You're done when

- [ ] Both servers answered through one name.
- [ ] With one server stopped, the site kept answering.
- [ ] Everything is destroyed the same day.

## If it doesn't work

- **Targets stay unhealthy.** Check the app security group allows the health check port from the load balancer's group.

## About this kit

*The example code targets AWS with OpenTofu (or Terraform); run `tofu validate` in each example folder after `tofu init`.*

- `load-balancer/main.tf`: an application load balancer in the public subnets, and one small server per zone in the private subnets, running a Python app with `/healthz` from user data. Plain HTTP for practice; HTTPS with a redirect when you set `certificate_arn`.
- `try-it.md`: the steps, including stopping one server while you watch.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
