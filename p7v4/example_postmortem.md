# Postmortem: checkout failures after a payments change

**Severity:** SEV2 · **Incident commander:** on-call platform engineer · **Status:** reviewed
**Blameless:** we describe what the system and the process allowed, not who to blame. The person who made the change did a reasonable thing with what they knew.

## Summary
A payments configuration change made about 1 in 4 payment calls fail. For about 5 minutes, 117 of 681 checkouts failed. It was paged in 3 minutes and fixed by rolling the change back.

## Impact (from metrics and logs)
- 21:49:31 to 21:54 UTC: 117 failed checkouts out of 681 (17%); the shop logs show 116 "checkout failed" lines. Browsing was not affected.
- Failed checkouts returned an error to the customer; whether any of them retried successfully is unknown.

## Timeline (UTC)
| time | what |
|---|---|
| 21:49:31 | payments change ("new retry settings") rolled out to all pods at once |
| 21:50 | checkout errors start (first full minute: 10.6% of all requests) |
| 21:52:25 | page: CheckoutErrorBudgetFastBurn |
| 21:52:33 | acknowledged, SEV2 declared |
| 21:52:52 | the 21:49 payments change identified |
| 21:53:15 | change rolled back |
| 21:54 | checkout errors back to 0% |
| 22:12:20 | resolved after 15 minutes stable |

## Contributing factors
1. The change went to every payments pod at once: no canary, so all customers were exposed immediately.
2. Nothing between the change and production checks the checkout error rate; the first signal was the page.
3. The deployment's change-cause annotation is copied from the previous revision, so two revisions in the history carried the same description.

## What went well · what didn't · where we got lucky
- Well: paged in 3 minutes; "what changed?" found the cause in 20 seconds; the rollback took 23 seconds.
- Didn't: the status update promised "not charged" without checking.
- Lucky: the 1-hour burn-rate window still held errors from an earlier exercise, so it paged sooner than it normally would (about 12 minutes for a fresh failure of this size).

## Actions
| action | type | owner | due |
|---|---|---|---|
| Payments deploys go through a canary with automatic abort on checkout errors | prevent | shop team (lead) | 2026-12-11 |
| The pipeline sets change-cause from the pull request title, never copied | detect | platform team | 2026-12-04 |
| Status-update template gets a "verified?" line for every impact claim | process | incident process owner | 2026-12-02 |

## Sharing
Posted in the runbooks repository; reviewed in the weekly reliability meeting.
