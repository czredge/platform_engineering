# Failover plan: <service> across two regions

**Author:** <name> · **Reviewed by:** <name> · **Date:** <date>

## Regions

| | Region | Why this one |
|---|---|---|
| Primary | <e.g. eu-west-1> | <close to users; where everything runs today> |
| Secondary | <e.g. eu-central-1> | <far enough to fail separately; same legal area for the data> |

## How users are moved

| Setting | Value | Why |
|---|---|---|
| Name | `app.<domain>` | |
| Routing | Failover (primary, secondary) | |
| Health check asks | `GET /healthz` on the primary's load balancer | <does it prove the app works, or only that the server is up?> |
| Every | 30 seconds | |
| Fails after | 3 failures in a row | |
| TTL | 60 seconds | |
| Time to move most users | about 90 s (checks) + 60 s (TTL) = **about 2.5 minutes** | |

## How data gets to the secondary

| Data | How it gets there | How far behind it can be |
|---|---|---|
| Database | <cross-region read replica, promoted on failover / backups copied to the second region> | <seconds / up to the last copy> |
| Files (object storage) | <cross-region replication / copied backups> | |
| Secrets and configuration | <in code, applied to both regions / replicated secrets> | |
| Container images | <a registry in each region / replication> | |

## Recovery targets

| | Target | What meets it |
|---|---|---|
| RTO (how long we can be down) | <e.g. 15 minutes> | <DNS failover + promoting the replica> |
| RPO (how much data we can lose) | <e.g. 1 minute> | <replica lag> |

## The steps on failover

1. <What happens automatically: DNS moves users.>
2. <What a person does: promote the replica, check writes work, tell users.>
3. <How you know it worked: the checks to run, and what they show.>

## How we test it

| Test | How | How often | Last done |
|---|---|---|---|
| Health check works | Make the primary's `/healthz` fail on purpose; watch Route 53 switch | <quarterly> | |
| Full failover drill | Game day (P7-V6): fail the primary, time each step | <twice a year> | |

## How we fail back

1. <Rebuild or repair the primary.>
2. <Bring its data up to date from the secondary.>
3. <Move users back: health check passing again, or switch records by hand at a quiet time.>
4. <Re-create the replica, so the secondary is ready again.>

## Cost of the second region

<What runs there all the time, and roughly what it costs per month, from the pricing calculator.>
