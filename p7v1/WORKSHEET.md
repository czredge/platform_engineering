# Worksheet: an SLO with a budget

1. Write the SLI for checkouts. Which answers count as good? Why is a declined card good?
2. Pick the objective. What does 99.5% over 30 days allow, in failed checkouts and in minutes of full outage?
3. Add the recording rules. What's the error ratio over 5 minutes and over 1 hour right now? If they differ a lot, why?
4. Write the burn-rate alerts and their unit test, with a case that must not page. Run `promtool test rules`.
5. Set `FAIL_PERCENT=30` on payments. How long until the page? Compare with your test. Then set it back.
6. How much of the 30-day budget is left? What would your team stop doing until it recovers?
