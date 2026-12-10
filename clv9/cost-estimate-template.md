# Cost estimate: <system name> on <provider>, <region>

**Date:** <date> · **Source:** the provider's pricing calculator (save and link the estimate) · **Currency:** <USD>

Every price comes from the calculator for your region, today. Mark the three biggest lines with ★.

## Normal month

| Line item | What and how much | Unit price | Per month | ★ |
|---|---|---|---|---|
| Cluster control plane | 1 cluster × 730 hours | | | |
| Nodes | <n> × <size> × 730 hours | | | |
| Load balancer | 1 × 730 hours + capacity units | | | |
| NAT gateway | <n> × 730 hours + <GB> processed | | | |
| Database | <size>, single zone | | | |
| Database standby | the same again, if on | | | |
| Database storage and backups | <GB> storage + backup beyond the free amount | | | |
| Object storage | <GB> + requests | | | |
| DNS and health checks | 1 hosted zone + <n> health checks + queries | | | |
| Data transfer | <GB> out to the internet; <GB> between zones | | | |
| Container registry | <GB> stored | | | |
| Logs and metrics | <GB> ingested and kept | | | |
| **Total** | | | | |

## The sale week

<What changes: more nodes, more transfer, a bigger database? The extra cost for the week.>

## Where the savings are

| Line | Saving | Trade-off |
|---|---|---|
| <e.g. NAT gateway> | <VPC endpoints for the registry and storage> | <more to set up> |
| | | |
| | | |

## Is the budget realistic?

<One paragraph: compare the total with the brief's budget, and say what would have to change to meet it.>
