# Incident process (platform and shop)

## Severity
| | what it means | response |
|---|---|---|
| SEV1 | customers can't buy, or data is at risk | page on-call now; incident commander; status every 30 min; customer notice |
| SEV2 | a key function is degraded for many customers | page on-call; incident commander; status every 30 min |
| SEV3 | minor, or one customer | ticket; fix in working hours |
When unsure, pick the higher one. It's cheap to downgrade.

## Roles (one person can hold two in a small team, never all three)
- **Incident commander (IC):** runs the incident, decides, keeps the timeline. Doesn't debug.
- **Ops lead:** investigates and changes things, says what they're doing before they do it.
- **Comms:** status updates to the team and support; customer notice for SEV1.

## Steps
1. **Acknowledge** the page within 5 minutes.
2. **Declare:** severity, IC, ops lead, comms. Start the timeline: `./inc <role> "<what happened>"`.
3. **Mitigate first:** roll back, fail over, turn the feature off. Find the root cause later.
4. **Status update** at least every 30 minutes: what's broken, impact, what we're doing, next update time.
5. **Resolve** when the symptom is gone and has stayed gone for 15 minutes.
6. **Hand off** if your shift ends: state, what's been tried, what's next, who knows what.
7. **Postmortem** for every SEV1 and SEV2, within 5 working days. Blameless.

## Healthy on-call
One week each, a secondary behind the primary, at most 2 pages a night before the alert is reviewed, time off after a bad night, and a handoff note every shift change.
