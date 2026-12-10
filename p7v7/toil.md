# Toil inventory: platform on-call (estimates, reviewed monthly)

| task | how often | min each | hours/month | risk if skipped | fix |
|---|---|---|---|---|---|
| run the shop backup by hand | daily (plan says hourly) | 3 | 1.5 | RPO missed: up to a day of orders | automate: CronJob |
| start lab services in order after a host restart | 3 a week | 10 | 2.2 | services down until someone notices | automate: one start script |
| delete Failed pods after evictions | 3 a week | 5 | 1.1 | clutter, hides real failures | eliminate: fix the eviction threshold |
| answer "is the shop up?" in chat | 5 a week | 3 | 1.1 | interruptions | self-service: link the status dashboard |

Rank by hours and by risk. Eliminate before you automate. Automations must fail loudly.
