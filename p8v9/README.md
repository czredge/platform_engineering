# P8-V9 · Stage 8 Project: A Platform for Two Teams

Stage 8 · Internal Platforms and AI Workloads · Lesson 98 of 99

*Onboard two teams through the golden path, then prove with nine live checks that each is self-served, isolated, owned, and observed. The checks find a real template bug: every service made from it has broken metrics. Fix the template and every copy it already made.*

**Video:** this lesson's video is linked from chapter P8-V9 of the [*Platform Engineering* companion book](https://payhip.com/b/azNZE).

## Goal

Onboard two teams through the golden path, and prove they're self-served, isolated, owned, and observed.

## Before you start

Everything from P8-V1 to P8-V8 in place. The scoring rubric is in P1-V12. Time: about 8 to 12 hours.

## Files

This folder holds:

- [`WORKSHEET.md`](WORKSHEET.md)
- [`fix-scrape.sh`](fix-scrape.sh)
- [`stage8-project-brief.md`](stage8-project-brief.md)
- [`verify-stage8.sh`](verify-stage8.sh)

## Steps

1. Create both services with the golden path.
2. Run the checks before merging, and sort the expected failures from the real ones: `./verify-stage8.sh`
3. Review and merge both pull requests, and run the checks again.
4. Fix every real failure where it starts. If that's the template, fix every copy it already made.
5. Run the checks until they all pass.
6. Show both teams on the cost view from P8-V4.

## You're done when

- [ ] Both services were created with no tickets.
- [ ] Every check passes on the live system.
- [ ] Any template fix reached every service made from it, and both teams appear on the cost view.

## If it doesn't work

- **Scrape targets are down with a parse error.** The app doesn't serve metrics at `/metrics`. Turn scraping off until it does, and measure traffic at the gateway.

## About this kit

```bash
../p8v2/new-service.sh suggest search && ../p8v2/new-service.sh refunds payments    # then review and merge both pull requests
cd .. && ./verify-stage8.sh                                                       # 9 checks against the live system
```

- `stage8-project-brief.md`: the brief, deliverables, and how it's judged.
- `verify-stage8.sh`: live, HTTPS, access both ways, quotas, network isolation, owners, catalog, scrape targets and gateway metrics.
- `fix-scrape.sh`: the fix from the video, applied to the template and to every service already made from it.

What the video found: the template turned on Prometheus scraping, but the starter image doesn't serve /metrics, so every service made from it had broken scrape targets (including one made earlier in the stage). The fix went to the template and to each existing service: templates don't update what they already made.

## Safety

Run this lab only in your own practice lab. The names, addresses, and data are fictional. Some lessons break things on purpose: never do that on systems you don't own. The scripts are examples, not finished tools: read each one before you run it.
