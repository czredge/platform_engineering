# CL-V6 · Managed Kubernetes and Pipelines Without Keys

Module 1 · Cloud Platforms · Lesson 79 of 99

*In the cloud, someone else runs half of Kubernetes. Learn what you still own, give people access through who they already are, and let pipelines and pods reach the cloud with no long-lived keys.*

**Video:** this lesson's video is linked from chapter CL-V6 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Explain a managed cluster's example, and, if your budget allows, build it for one session.

## Before you start

Skim P4-V10 (Helm) and P5-V4 (Argo CD). Time: about 60 minutes, including the video.

## Files

This folder holds:

- [`cluster.tf`](cluster.tf)
- [`github-workflow-example.yml`](github-workflow-example.yml)
- [`identity.tf`](identity.tf)
- [`try-it.md`](try-it.md)

## Steps

1. At minimum, read the example, and write down what it creates, who can get in, and what it costs per hour, from the pricing page.
2. Find the trust policy in `identity.tf`, and the line in the workflow that lets it request a token: `permissions: id-token: write`.
3. If your budget allows, build it for one session: apply the network with `create_nat_gateway = true`, then the cluster.
4. Deploy the shop chart, look around, and destroy it all the same day.
5. Alternatively, use a free managed-Kubernetes trial, where your provider offers one; `try-it.md` lists where to look.

## You're done when

- [ ] You can say what the provider runs, and what you own.
- [ ] You can explain how the pipeline and the uploads pod get access, with no keys.
- [ ] If you built it, everything is destroyed the same day.

## If it doesn't work

- **Nodes can't pull images.** Private nodes need a way out: apply the network with its NAT gateway on, or add VPC endpoints for the registry.

## About this kit

*The example code targets AWS with OpenTofu (or Terraform); run `tofu validate` in each example folder after `tofu init`.*

- `cluster.tf`: an EKS cluster in the private subnets, with access entries for your daily role, a node group of two to three nodes upgraded one at a time, and the pod identity agent.
- `identity.tf`: the pipeline role (trusts GitHub tokens from one repository and branch, pushes to one registry) and the uploads pod role (reads one bucket).
- `github-workflow-example.yml`: the pipeline side, with `permissions: id-token: write`.
- `try-it.md`: what to read, and how to build it for one session.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
