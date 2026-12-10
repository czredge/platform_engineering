# Project brief: reliability review

**Scenario (fictional):** the shop team asks, "can we rely on this platform for the holiday sale?" Answer with evidence, not opinion.

## Requirements
1. **Review** the shop against eight areas: SLOs and error budget, capacity, incidents, postmortems, backup and restore, failure testing, alerts, redundancy.
2. **Prove** each area with a check against the live system (`verify-stage7.sh`), not a document alone.
3. **Decide** every finding: fix now, plan (owner and date), or accept the risk (owner and date, written down).
4. **Fix** what you decided to fix now, and run the checks again.

## Deliverables
- `reliability-review.md`: scorecard, findings with decisions, owners and dates, and the top risk in one sentence
- `verify-stage7.sh` output before and after the fixes
- the fixes themselves, in Git (alert rules, runbooks, job images)

## How it's judged
- every "good" in the scorecard is backed by a check or a dated record (a drill, a postmortem)
- no finding without a decision, an owner and a date
- an accepted risk is stated plainly, with what it means for customers
