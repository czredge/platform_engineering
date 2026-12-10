# Project brief: a platform for two teams

**Scenario (fictional):** two teams need a new service each this week: the search team's `suggest` and the payments team's `refunds`. Neither should need a ticket, see the other's work, or surprise anyone on cost.

## Requirements
1. **Self-service:** both services come from the golden path: one command and one reviewed pull request each.
2. **Isolation:** each team can deploy only to its own namespace; one tenant can't reach the other's service; each has a quota.
3. **Ownership and cost:** every namespace has an owner label; the catalog owner matches the namespace's team; cost per team includes both.
4. **Observability:** no broken scrape targets, and both services measured at the gateway.
5. **Proof:** `verify-stage8.sh` passes, run against the live system.

## Deliverables
- the two services, live over HTTPS, created from the template
- `verify-stage8.sh` output before and after your fixes
- the fixes, in Git (template and services)
- the cost-per-team line showing both teams

## How it's judged
- no tickets: everything came from the golden path or a reviewed pull request
- every check proven on the live system, not in a document
- a fix to the template also fixes the services already made from it (template drift)
