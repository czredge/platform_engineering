# Our internal developer platform: goals

**Users:** the product teams (shop, payments, checkout, search, data). **Product owner:** platform lead.
**Promise:** a team can ship a new service to production without opening a ticket, and still meet every policy.

## The golden path for a new service (target)
1. Create it from a template: repository, pipeline, manifests, namespace, quota, RBAC, Argo CD app, dashboard, alerts, runbook stubs.
2. Push code.
3. Open the dashboard: it's live, observed, and backed up.

The path is paved, not walled: a team can leave it, and then owns what it changes.

## How we'll know it works
| measure | today | target |
|---|---|---|
| tickets to ship a new service | 6 | 0 |
| time from "new service" to first production deploy | days (waiting on tickets) | under 1 hour |
| services on the golden path | 0 of 5 | 4 of 5 |
| team satisfaction (quarterly survey, 1 to 5) | not measured | measured, then rising |
