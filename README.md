<p align="center"><a href="https://payhip.com/b/azNZE"><img src="assets/cover.jpg" alt="Platform Engineering: the companion book to the video course" width="360"></a></p>

# Platform Engineering: lab files

Lab files for the **Platform Engineering** course and its companion book: one folder per lesson, with the scripts, manifests, sample data, and worksheets for that lesson's lab.

**Videos and book:** each lesson's video is linked from its chapter in the *Platform Engineering* companion book. [Get the book](https://payhip.com/b/azNZE).

## Get the files

Inside your practice lab VM (lesson P1-V4 shows you how to build it):

```
sudo apt install -y git
mkdir -p ~/labs && cd ~/labs
git clone https://github.com/czredge/platform_engineering.git
ls platform_engineering   # p1v1  p1v2  ...  clv1  ...  dv1  ...  capstone
```

Without Git, choose **Code**, then **Download ZIP**, and unzip it into `~/labs/platform_engineering`. Before you start a new stage, run `git pull` in `~/labs/platform_engineering` to get updates. If you've changed files and `git pull` complains, keep your work on a branch of your own (`git switch -c my-work`) first.

## How it's organized

Each lesson has its own folder, named after the lesson: `p4v1` is Stage 4, lesson 1; `clv1` is Module 1 (Cloud Platforms), lesson 1; `dv1` is Module 2 (Data Engineering Essentials), lesson 1. Start with the folder's `README.md`: it has the lab's goal, files, steps, a "You're done when" checklist, and fixes for common problems. Many folders also have a `WORKSHEET.md` with the task, step by step. If a step in the book and a folder's README differ, the README wins: it's updated when tools change.

## Lessons

### Stage 1 · Systems Foundations

| Folder | Lesson |
| --- | --- |
| [`p1v1`](p1v1/) | P1-V1 · How Computers Work |
| [`p1v2`](p1v2/) | P1-V2 · What Happens When You Run a Program |
| [`p1v3`](p1v3/) | P1-V3 · Files, Processes, and Services Explained |
| [`p1v4`](p1v4/) | P1-V4 · Build Your Practice Lab |
| [`p1v5`](p1v5/) | P1-V5 · Storage and Recovery |
| [`p1v6`](p1v6/) | P1-V6 · Addresses, Ports, and DNS |
| [`p1v7`](p1v7/) | P1-V7 · Troubleshooting a Failed Connection |
| [`p1v8`](p1v8/) | P1-V8 · Identity Fundamentals |
| [`p1v9`](p1v9/) | P1-V9 · Applications and Databases |
| [`p1v10`](p1v10/) | P1-V10 · Cloud Fundamentals |
| [`p1v11`](p1v11/) | P1-V11 · AI as a Learning Assistant |
| [`p1v12`](p1v12/) | P1-V12 · Stage 1 Project: Build, Break, Restore |

### Stage 2 · Automation and AI

| Folder | Lesson |
| --- | --- |
| | **Part A: Engineering Automation** |
| [`p2v1`](p2v1/) | P2-V1 · Command-Line Scripting |
| [`p2v2`](p2v2/) | P2-V2 · Python Fundamentals |
| [`p2v3`](p2v3/) | P2-V3 · Git and Collaboration |
| [`p2v4`](p2v4/) | P2-V4 · Containers |
| [`p2v5`](p2v5/) | P2-V5 · CI/CD |
| [`p2v6`](p2v6/) | P2-V6 · Configuration Management |
| [`p2v7`](p2v7/) | P2-V7 · Infrastructure as Code |
| [`p2v8`](p2v8/) | P2-V8 · Technical Communication |
| [`p2v19`](p2v19/) | Start Project 1: an Automated Configuration Change (book page; files in `p2v19`) |
| | **Part B: Artificial Intelligence** |
| | AI Basics (a reading guide in the book: no lab files) |
| [`p2v9`](p2v9/) | P2-V9 · How AI Works |
| [`p2v10`](p2v10/) | P2-V10 · Understanding LLMs |
| [`p2v11`](p2v11/) | P2-V11 · Writing Useful Prompts |
| [`p2v12`](p2v12/) | P2-V12 · Verifying AI Outputs |
| [`p2v13`](p2v13/) | P2-V13 · AI for IT Work |
| [`p2v14`](p2v14/) | P2-V14 · AI APIs |
| [`p2v15`](p2v15/) | P2-V15 · Connecting AI to Information |
| [`p2v16`](p2v16/) | P2-V16 · Workflows and Agents |
| [`p2v17`](p2v17/) | P2-V17 · Securing AI Use |
| [`p2v18`](p2v18/) | P2-V18 · Evaluating AI Results |
| [`p2v19`](p2v19/) | P2-V19 · Stage 2 Projects |

### Stage 3 · Linux and Networking for Production

| Folder | Lesson |
| --- | --- |
| [`p3v1`](p3v1/) | P3-V1 · Managing Services with systemd |
| [`p3v2`](p3v2/) | P3-V2 · Linux Performance Basics |
| [`p3v3`](p3v3/) | P3-V3 · Reverse Proxies and Load Balancing |
| [`p3v4`](p3v4/) | P3-V4 · TLS Certificates Without Tears |
| [`p3v5`](p3v5/) | P3-V5 · DNS for Services |
| [`p3v6`](p3v6/) | P3-V6 · Storage for Platforms |
| [`p3v7`](p3v7/) | P3-V7 · Handling Secrets |
| [`p3v8`](p3v8/) | P3-V8 · Stage 3 Project: Production-Ready Service on a VM |

### Stage 4 · Containers and Kubernetes

| Folder | Lesson |
| --- | --- |
| [`p4v1`](p4v1/) | P4-V1 · Building Better Container Images |
| [`p4v2`](p4v2/) | P4-V2 · Registries and Image Versioning |
| [`p4v3`](p4v3/) | P4-V3 · How Kubernetes Works |
| [`p4v4`](p4v4/) | P4-V4 · Pods, Deployments and Services |
| [`p4v5`](p4v5/) | P4-V5 · Configuration and Secrets in Kubernetes |
| [`p4v6`](p4v6/) | P4-V6 · Ingress and the Gateway API |
| [`p4v7`](p4v7/) | P4-V7 · Persistent Storage in Kubernetes |
| [`p4v8`](p4v8/) | P4-V8 · Health Probes and Rolling Updates |
| [`p4v9`](p4v9/) | P4-V9 · Resources, Limits and Autoscaling |
| [`p4v10`](p4v10/) | P4-V10 · Packaging with Helm |
| [`p4v11`](p4v11/) | P4-V11 · Stage 4 Project: Run an App on Kubernetes |

### Stage 5 · Delivery: CI/CD and GitOps

| Folder | Lesson |
| --- | --- |
| | The Life of a Change (a reading page in the book) |
| [`p5v1`](p5v1/) | P5-V1 · Designing a Delivery Pipeline |
| [`p5v2`](p5v2/) | P5-V2 · Artifacts and Environments |
| [`p5v3`](p5v3/) | P5-V3 · Deployment Strategies |
| [`p5v4`](p5v4/) | P5-V4 · GitOps with Argo CD |
| [`p5v5`](p5v5/) | P5-V5 · Infrastructure as Code at Team Scale |
| [`p5v6`](p5v6/) | P5-V6 · Policy as Code |
| [`p5v7`](p5v7/) | P5-V7 · Securing the Software Supply Chain |
| [`p5v8`](p5v8/) | P5-V8 · Stage 5 Project: Git to Production |

### Stage 6 · Observability

| Folder | Lesson |
| --- | --- |
| [`p6v1`](p6v1/) | P6-V1 · Metrics, Logs and Traces |
| [`p6v2`](p6v2/) | P6-V2 · Metrics with Prometheus |
| [`p6v3`](p6v3/) | P6-V3 · Centralized Logs with Loki |
| [`p6v4`](p6v4/) | P6-V4 · Tracing with OpenTelemetry |
| [`p6v5`](p6v5/) | P6-V5 · Dashboards That Answer Questions |
| [`p6v6`](p6v6/) | P6-V6 · Alerts People Trust |
| [`p6v7`](p6v7/) | P6-V7 · Stage 6 Project: Observe Everything |

### Stage 7 · Reliability Engineering

| Folder | Lesson |
| --- | --- |
| [`p7v1`](p7v1/) | P7-V1 · SLIs, SLOs and Error Budgets |
| [`p7v2`](p7v2/) | P7-V2 · Capacity Planning |
| [`p7v3`](p7v3/) | P7-V3 · Incident Response and On-Call |
| [`p7v4`](p7v4/) | P7-V4 · Blameless Postmortems |
| [`p7v5`](p7v5/) | P7-V5 · Backup and Disaster Recovery for Clusters |
| [`p7v6`](p7v6/) | P7-V6 · Testing Failure on Purpose |
| [`p7v7`](p7v7/) | P7-V7 · Reducing Toil with Automation |
| [`p7v8`](p7v8/) | P7-V8 · Stage 7 Project: Reliability Review |

### Module 1 · Cloud Platforms

| Folder | Lesson |
| --- | --- |
| [`clv1`](clv1/) | CL-V1 · Your Cloud Account and IAM, Done Right |
| [`clv2`](clv2/) | CL-V2 · Regions, Availability Zones and Your Network |
| [`clv3`](clv3/) | CL-V3 · Who Can Talk to What: Security Groups and Network ACLs |
| [`clv4`](clv4/) | CL-V4 · Load Balancing Across Availability Zones |
| [`clv5`](clv5/) | CL-V5 · Surviving a Region: DNS Health Checks and Failover |
| [`clv6`](clv6/) | CL-V6 · Managed Kubernetes and Pipelines Without Keys |
| [`clv7`](clv7/) | CL-V7 · Managed Databases and Object Storage |
| [`clv8`](clv8/) | CL-V8 · Day-2 Cluster Operations |
| [`clv9`](clv9/) | CL-V9 · Module Project: Design a Cloud Platform |

### Module 2 · Data Engineering Essentials

| Folder | Lesson |
| --- | --- |
| [`dv1`](dv1/) | D-V1 · How Data Systems Fit Together |
| [`dv2`](dv2/) | D-V2 · SQL for Engineers |
| [`dv3`](dv3/) | D-V3 · Building a Data Pipeline: Extract, Load, Transform |
| [`dv4`](dv4/) | D-V4 · Storage and File Formats |
| [`dv5`](dv5/) | D-V5 · Data Quality and Contracts |
| [`dv6`](dv6/) | D-V6 · Running Pipelines in Production |
| [`dv7`](dv7/) | D-V7 · Module Project: Source to Report |

### Stage 8 · Internal Platforms and AI Workloads

| Folder | Lesson |
| --- | --- |
| [`p8v1`](p8v1/) | P8-V1 · What an Internal Developer Platform Is |
| [`p8v2`](p8v2/) | P8-V2 · Self-Service Templates |
| [`p8v3`](p8v3/) | P8-V3 · Multi-Tenancy: Namespaces, RBAC and Quotas |
| [`p8v4`](p8v4/) | P8-V4 · Cost Visibility and FinOps Basics |
| [`p8v5`](p8v5/) | P8-V5 · Serving AI Models on Kubernetes |
| [`p8v6`](p8v6/) | P8-V6 · GPU Scheduling Concepts |
| [`p8v7`](p8v7/) | P8-V7 · Observing AI Services |
| [`p8v8`](p8v8/) | P8-V8 · AI-Assisted Platform Operations |
| [`p8v9`](p8v9/) | P8-V9 · Stage 8 Project: A Platform for Two Teams |

### Professional Capstone

| Folder | Lesson |
| --- | --- |
| [`capstone`](capstone/) | Capstone · Capstone: Build and Run a Production Platform |

## Safety

Run the labs only in your own practice lab. Everything here uses fictional data, documentation address ranges, and `.example` domains. Some lessons delete namespaces, kill pods, or fill disks on purpose: never do that on systems you don't own. If you try Module 1 in your own cloud account, set a budget alert first, and delete what you create the same day.

## Versions

Built and tested in 2026 with Ubuntu 24.04 LTS, Python 3.12 to 3.14, Docker 29, k3s (Kubernetes 1.37), Helm 4, Argo CD 3, Gitea, OpenTofu 1.10, cosign 3, Prometheus 3, Loki, Tempo, OpenTelemetry, k6 1.5, PostgreSQL 18, restic 0.16, and SeaweedFS. Tools change: adjust commands, chart values, and versions to match yours.

## License

Copyright © 2026 CZREdge®. All rights reserved. Provided for learners of the Platform Engineering course, for education in an isolated lab, without warranty. The book cover in `assets/` is not licensed for reuse.
