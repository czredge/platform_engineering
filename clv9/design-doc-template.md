# Design: <system name> on <provider>

**Author:** <name> · **Reviewers:** <names> · **Status:** Draft / In review / Approved · **Date:** <date>

## 1. Goal and limits

**Goal:** <one or two sentences: what this design achieves, for whom.>

**Limits:** <budget, recovery targets, team size, deadlines, rules about where data may live.>

**Not in scope:** <what this design doesn't cover.>

## 2. The diagram

<One diagram someone can follow in thirty seconds: the region and two zones, public and private subnets, the load balancer, the cluster's nodes, the database and its standby, object storage, DNS, and the pipeline getting in without keys. Insert it as an image or a Mermaid block.>

## 3. Who can do what (CL-V1)

| Who | How they get in | What they can do |
|---|---|---|
| Engineers | <single sign-on, admin group> | |
| The pipeline | <OIDC token for one repository and branch> | |
| Pods | <pod identity, one role per service account> | |
| The root / owner | <MFA, used only for ...> | |

## 4. The network and its zones (CL-V2)

<Region, address range, subnets per zone, route tables, NAT gateways (how many, and why).>

## 5. Which rules let traffic in (CL-V3)

| From | To | Port | Why |
|---|---|---|---|
| Internet | Load balancer | 443 | |
| | | | |

## 6. How users reach it (CL-V4, CL-V5)

<Load balancer, health check, certificate. Inside one region; and, if you chose it, across two, with the failover plan.>

## 7. Where the cluster runs (CL-V6)

<Managed service, version, node groups, sizes, zones, how people and pipelines get access, how the chart and Argo CD deploy.>

## 8. Where the data lives, and how it's backed up (CL-V7)

| Data | Where | Standby / copies | Backups and retention | Tested restore |
|---|---|---|---|---|
| Orders | | | | <how often, last result> |
| Images | | | | |

## 9. How you'll upgrade it all (CL-V8)

<Upgrade order and cadence: control plane, add-ons, nodes. Replicas and budgets for every service. How you stay out of extended support.>

## 10. Decisions

| Question | Choice | Why | Considered | Revisit when |
|---|---|---|---|---|
| One region or two? | One region, two zones | The recovery targets allow an hour; a second region would double the cost | Two regions with failover | The business needs less than an hour |
| | | | | |
| | | | | |

## 11. Cost

<The monthly total from `cost-estimate-template.md`, and the three biggest lines.>

## 12. How it fails

| Failure | What users see | What recovers it | How long |
|---|---|---|---|
| A node dies | | | |
| A zone goes down | | | |
| A bad release | | | |
| The database's zone fails | | | |
| Someone deletes data | | | |
| A key leaks | | | |

## 13. Risks and open questions

| Risk or question | Owner | By when |
|---|---|---|
| | | |
