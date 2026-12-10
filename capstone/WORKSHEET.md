# Worksheet: capstone

**Task:** take a new service from nothing to production on your platform, and prove every line of the brief on the live system.

1. Run the platform's readiness checks first. What would you tell the sponsor before you start?
2. Create the service through the golden path. What did you change from the template, and why?
3. Give it its own data with no secret in Git, and only the network path it needs.
4. Build, test, sign, deploy from Git. Then a smoke test through the gateway: what did it catch that unit tests didn't?
5. Observed: scraped, an SLO alert, a runbook that opens. Recoverable: in the backup, and a timed restore drill.
6. Game day before launch: what broke, how fast did it recover, and what did you fix?
7. Paid for: right-size from a measurement you've checked twice. Handed over: catalog, runbook, handover note with risks and owners.
8. `check_capstone.sh`: all passing. Then a five-minute walkthrough for the team taking it over.
